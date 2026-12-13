class Clothing {
  final String id;
  final String name;
  final String category;
  final String imagePath;

  Clothing({
    required this.id,
    required this.name,
    required this.category,
    required this.imagePath,
  });

  factory Clothing.fromJson(Map<String, dynamic> json) {
    return Clothing(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      imagePath: json['image_path'] ?? '',
    );
  }
}
