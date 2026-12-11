class Clothing {
  final String id;
  final String name;
  final String category;
  final String imagePath;
  final int? categoryId;

  Clothing({
    required this.id,
    required this.name,
    required this.category,
    required this.imagePath,
    this.categoryId,
  });

  factory Clothing.fromJson(Map<String, dynamic> json) {
    return Clothing(
      id: json['id'].toString(),
      name: json['name'] as String,
      category: json['category'] as String,
      imagePath: json['image_path'] as String,
      categoryId: int.tryParse(
        json['category_id'].toString(),
      ),
    );
  }
}