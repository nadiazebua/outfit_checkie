
from flask import Flask, jsonify, request, send_from_directory
from flask_cors import CORS
import mysql.connector
from werkzeug.utils import secure_filename
import os

app = Flask(__name__)
CORS(app)

# Mengizinkan Flutter Web mengakses API Flask
CORS(app)

# Folder untuk menyimpan foto pakaian
UPLOAD_FOLDER = os.path.join(os.path.dirname(__file__), "uploads")
os.makedirs(UPLOAD_FOLDER, exist_ok=True)
app.config["UPLOAD_FOLDER"] = UPLOAD_FOLDER

ALLOWED_EXTENSIONS = {"png", "jpg", "jpeg", "webp"}


def get_connection():
    return mysql.connector.connect(
        host="localhost",
        user="root",
        password="",
        database="outfit_checkie"
    )


def allowed_file(filename):
    return (
        "." in filename
        and filename.rsplit(".", 1)[1].lower() in ALLOWED_EXTENSIONS
    )


# ==================================
# HOME / TEST API
# ==================================
@app.route("/", methods=["GET"])
def home():
    return jsonify({
        "message": "Outfit Checkie API is running!"
    })


# ==================================
# GET ALL CATEGORIES
# ==================================
@app.route("/all-categories", methods=["GET"])
def get_categories():
    db = get_connection()
    cursor = db.cursor(dictionary=True)

    cursor.execute("SELECT * FROM categories ORDER BY name")
    categories = cursor.fetchall()

    cursor.close()
    db.close()

    return jsonify(categories)


# ==================================
# GET ALL CLOTHES
# ==================================
@app.route("/all-clothes", methods=["GET"])
def get_clothes():
    db = get_connection()
    cursor = db.cursor(dictionary=True)

    sql = """
        SELECT clothes.id, clothes.name, clothes.category_id,
               categories.name AS category, clothes.image_path,
               clothes.created_at
        FROM clothes
        JOIN categories ON clothes.category_id = categories.id
        ORDER BY clothes.created_at DESC
    """

    cursor.execute(sql)
    clothes = cursor.fetchall()

    cursor.close()
    db.close()

    return jsonify(clothes)


# ==================================
# GET SINGLE CLOTHES
# ==================================
@app.route("/detail-clothes/<int:clothes_id>", methods=["GET"])
def get_clothes_detail(clothes_id):
    db = get_connection()
    cursor = db.cursor(dictionary=True)

    sql = """
        SELECT clothes.id, clothes.name, clothes.category_id,
               categories.name AS category, clothes.image_path,
               clothes.created_at
        FROM clothes
        JOIN categories ON clothes.category_id = categories.id
        WHERE clothes.id = %s
    """

    cursor.execute(sql, (clothes_id,))
    clothes = cursor.fetchone()

    cursor.close()
    db.close()

    if clothes is None:
        return jsonify({"message": "Clothes not found!"}), 404

    return jsonify(clothes)


# ==================================
# ADD NEW CLOTHES
# ==================================
@app.route("/add-clothes", methods=["POST"])
def add_clothes():
    name = request.form.get("name")
    category_id = request.form.get("category_id")
    image = request.files.get("image")

    if not name or not category_id or image is None:
        return jsonify({
            "message": "Name, category_id, and image are required!"
        }), 400

    if image.filename == "" or not allowed_file(image.filename):
        return jsonify({
            "message": "Please upload a JPG, JPEG, PNG, or WEBP image!"
        }), 400

    filename = secure_filename(image.filename)
    safe_name = os.urandom(8).hex() + "_" + filename

    image_path = os.path.join(
        app.config["UPLOAD_FOLDER"],
        safe_name
    )

    image.save(image_path)

    db = get_connection()
    cursor = db.cursor()

    sql = """
        INSERT INTO clothes (name, category_id, image_path)
        VALUES (%s, %s, %s)
    """

    values = (name, category_id, safe_name)

    cursor.execute(sql, values)
    db.commit()

    new_id = cursor.lastrowid

    cursor.close()
    db.close()

    return jsonify({
        "message": "Clothes added successfully!",
        "id": new_id,
        "image_path": safe_name
    }), 201


# ==================================
# DELETE CLOTHES
# ==================================
@app.route("/delete-clothes/<int:clothes_id>", methods=["DELETE"])
def delete_clothes(clothes_id):
    db = get_connection()
    cursor = db.cursor(dictionary=True)

    cursor.execute(
        "SELECT image_path FROM clothes WHERE id = %s",
        (clothes_id,)
    )

    clothes = cursor.fetchone()

    if clothes is None:
        cursor.close()
        db.close()

        return jsonify({
            "message": "Clothes not found!"
        }), 404

    cursor.execute(
        "DELETE FROM clothes WHERE id = %s",
        (clothes_id,)
    )

    db.commit()

    cursor.close()
    db.close()

    image_path = os.path.join(
        app.config["UPLOAD_FOLDER"],
        clothes["image_path"]
    )

    if os.path.exists(image_path):
        os.remove(image_path)

    return jsonify({
        "message": "Clothes deleted successfully!"
    })


# ==================================
# GET IMAGE
# ==================================
@app.route("/uploads/<filename>", methods=["GET"])
def get_image(filename):
    return send_from_directory(
        app.config["UPLOAD_FOLDER"],
        filename
    )


# ==================================
# GET ALL FAVORITE OUTFITS
# ==================================
@app.route("/all-favorites", methods=["GET"])
def get_favorites():
    db = get_connection()
    cursor = db.cursor(dictionary=True)

    sql = """
        SELECT fo.id, fo.name, fo.created_at,
               c.id AS clothes_id, c.name AS clothes_name,
               c.image_path, cat.name AS category
        FROM favorite_outfits fo
        LEFT JOIN favorite_outfit_items foi
            ON fo.id = foi.favorite_outfit_id
        LEFT JOIN clothes c ON foi.clothes_id = c.id
        LEFT JOIN categories cat ON c.category_id = cat.id
        ORDER BY fo.created_at DESC, fo.id
    """

    cursor.execute(sql)
    rows = cursor.fetchall()

    favorites = {}

    for row in rows:
        favorite_id = row["id"]

        if favorite_id not in favorites:
            favorites[favorite_id] = {
                "id": favorite_id,
                "name": row["name"],
                "created_at": str(row["created_at"]),
                "items": []
            }

        if row["clothes_id"] is not None:
            favorites[favorite_id]["items"].append({
                "clothes_id": row["clothes_id"],
                "clothes_name": row["clothes_name"],
                "image_path": row["image_path"],
                "category": row["category"]
            })

    cursor.close()
    db.close()

    return jsonify(list(favorites.values()))


# ==================================
# ADD FAVORITE OUTFIT
# ==================================
@app.route("/add-favorites", methods=["POST"])
def add_favorite():
    data = request.get_json()

    if not data or not isinstance(data.get("clothes_ids"), list):
        return jsonify({
            "message": "Send JSON with name and clothes_ids!"
        }), 400

    clothes_ids = data["clothes_ids"]

    if len(clothes_ids) == 0:
        return jsonify({
            "message": "clothes_ids cannot be empty!"
        }), 400

    name = data.get("name", "My Favorite Outfit")

    db = get_connection()
    cursor = db.cursor()

    cursor.execute(
        "INSERT INTO favorite_outfits (name) VALUES (%s)",
        (name,)
    )

    favorite_id = cursor.lastrowid

    sql = """
        INSERT INTO favorite_outfit_items
        (favorite_outfit_id, clothes_id)
        VALUES (%s, %s)
    """

    for clothes_id in clothes_ids:
        cursor.execute(sql, (favorite_id, clothes_id))

    db.commit()

    cursor.close()
    db.close()

    return jsonify({
        "message": "Favorite outfit saved successfully!",
        "id": favorite_id
    }), 201


# ==================================
# DELETE FAVORITE OUTFIT
# ==================================
@app.route("/delete-favorites/<int:favorite_id>", methods=["DELETE"])
def delete_favorite(favorite_id):
    db = get_connection()
    cursor = db.cursor()

    cursor.execute(
        "DELETE FROM favorite_outfits WHERE id = %s",
        (favorite_id,)
    )

    db.commit()
    deleted = cursor.rowcount

    cursor.close()
    db.close()

    if deleted == 0:
        return jsonify({
            "message": "Favorite outfit not found!"
        }), 404

    return jsonify({
        "message": "Favorite outfit deleted successfully!"
    })


# ==================================
# RUN FLASK SERVER
# ==================================
if __name__ == "__main__":
    app.run(
        host="0.0.0.0",
        port=5002,
        debug=True
    )
