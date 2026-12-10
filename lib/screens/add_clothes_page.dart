// Clothes page Outfit Checkie

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import '../models/clothing.dart';

class AddClothesPage extends StatefulWidget {
  const AddClothesPage({super.key});

  @override
  State<AddClothesPage> createState() => _AddClothesPageState();
}

class _AddClothesPageState extends State<AddClothesPage> {
  final TextEditingController nameController =
  TextEditingController();

  final ImagePicker picker = ImagePicker();

  XFile? selectedImage;
  Uint8List? imageBytes;
  String selectedCategory = 'Tops';

  final List<String> categories = [
    'Tops',
    'Bottoms',
    'Dresses',
    'Jackets',
    'Shoes',
    'Bags',
  ];

  final Map<String, int> categoryIds = {
    'Tops': 1,
    'Bottoms': 2,
    'Dresses': 3,
    'Jackets': 4,
    'Shoes': 5,
    'Bags': 6,
  };

  Future<void> pickImage(ImageSource source) async {
    final image = await picker.pickImage(source: source);

    if (image != null) {
      final bytes = await image.readAsBytes();
      if (!mounted) return;

      setState(() {
        selectedImage = image;
        imageBytes = bytes;
      });
    }
  }

  void saveClothes() {
    if (nameController.text.trim().isEmpty ||
        selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all fields'),
        ),
      );
      return;
    }

    final clothing = Clothing(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: nameController.text.trim(),
      category: selectedCategory,
      imagePath: selectedImage!.path,
      categoryId: categoryIds[selectedCategory],
    );

    Navigator.pop(context, clothing);
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const brown = Color(0xFF8B654B);
    const cream = Color(0xFFF8F1E9);

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        title: const Text('Add Clothes'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 260,
              decoration: BoxDecoration(
                color: const Color(0xFFE9DCD0),
                borderRadius: BorderRadius.circular(20),
              ),
              child: imageBytes != null
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.memory(
                  imageBytes!,
                  fit: BoxFit.cover,
                ),
              )
                  : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.checkroom,
                    size: 70,
                    color: brown,
                  ),
                  Text('Add Clothing Photo'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed: () => pickImage(ImageSource.camera),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Take Photo'),
            ),

            ElevatedButton.icon(
              onPressed: () => pickImage(ImageSource.gallery),
              icon: const Icon(Icons.photo_library),
              label: const Text('Choose from Gallery'),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Clothing Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 20),
            const Text(
              'Select Category',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              initialValue: selectedCategory,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCategory = value!;
                });
              },
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: brown,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: saveClothes,
              child: const Text('Add to Wardrobe'),
            ),
          ],
        ),
      ),
    );
  }
}
