from pathlib import Path
import shutil
import mysql.connector

BASE_DIR = Path(__file__).resolve().parent
SEED_DIR = BASE_DIR / "seed_images"
UPLOAD_DIR = BASE_DIR / "uploads"

UPLOAD_DIR.mkdir(exist_ok=True)

db = mysql.connector.connect(
    host="localhost",
    user="root",
    password="",
    database="outfit_checkie"
)

cursor = db.cursor()

categories = {
    "tops": "Tops",
    "bottoms": "Bottoms",
    "dresses": "Dresses",
    "jackets": "Jackets",
    "shoes": "Shoes",
    "bags": "Bags"
}

allowed_extensions = {".jpg", ".jpeg", ".png", ".webp"}

added = 0
skipped = 0

for folder, category in categories.items():
    cursor.execute(
        "SELECT id FROM categories WHERE name = %s",
        (category,)
    )
    result = cursor.fetchone()

    if not result:
        print(f"Category not found: {category}")
        continue

    category_id = result[0]
    folder_path = SEED_DIR / folder

    if not folder_path.exists():
        continue

    for image in sorted(folder_path.iterdir()):
        if not image.is_file():
            continue

        if image.suffix.lower() not in allowed_extensions:
            continue

        name = image.stem.replace("_", " ").title()
        filename = f"seed_{folder}_{image.name}"
        image_path = filename

        cursor.execute(
            "SELECT id FROM clothes WHERE image_path = %s",
            (image_path,)
        )

        existing = cursor.fetchone()

        shutil.copy2(image, UPLOAD_DIR / filename)

        if existing:
            print(f"Skipped: {name}")
            skipped += 1
            continue

        cursor.execute(
            """
            INSERT INTO clothes (name, category_id, image_path)
            VALUES (%s, %s, %s)
            """,
            (name, category_id, image_path)
        )

        added += 1
        print(f"Added: {name}")

db.commit()
cursor.close()
db.close()

print("\n===== SEEDING COMPLETED =====")
print(f"Added: {added}")
print(f"Skipped: {skipped}")
