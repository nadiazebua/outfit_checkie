
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/clothing.dart';
import '../services/api_service.dart';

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

  List<Map<String, dynamic>> categories = [];
  int? selectedCategoryId;
  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  // GET CATEGORY DARI DATABASE
  Future<void> loadCategories() async {
    try {
      final result = await ApiService.getCategories();

      if (!mounted) return;

      setState(() {
        categories = result;
        if (categories.isNotEmpty) {
          selectedCategoryId =
              int.parse(categories.first['id'].toString());
        }
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load categories: $e')),
      );
    }
  }

  // PILIH FOTO
  Future<void> pickImage(ImageSource source) async {
    try {
      final image = await picker.pickImage(source: source);

      if (image != null) {
        final bytes = await image.readAsBytes();

        if (!mounted) return;

        setState(() {
          selectedImage = image;
          imageBytes = bytes;
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to select image: $e')),
      );
    }
  }

  // SIMPAN PAKAIAN KE DATABASE
  Future<void> saveClothes() async {
    if (nameController.text.trim().isEmpty ||
        selectedImage == null ||
        imageBytes == null ||
        selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all fields'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final selectedCategory = categories.firstWhere(
        (item) =>
            int.parse(item['id'].toString()) ==
            selectedCategoryId,
      );

      final clothing = await ApiService.addClothes(
        name: nameController.text.trim(),
        categoryId: selectedCategoryId!,
        categoryName: selectedCategory['name'].toString(),
        imageBytes: imageBytes!.toList(),
        fileName: selectedImage!.name,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Clothes added successfully!'),
        ),
      );

      Navigator.pop(context, clothing);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add clothes: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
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
              onPressed: isSaving
                  ? null
                  : () => pickImage(ImageSource.camera),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Take Photo'),
            ),

            ElevatedButton.icon(
              onPressed: isSaving
                  ? null
                  : () => pickImage(ImageSource.gallery),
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

            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else if (categories.isEmpty)
              const Text('No categories available')
            else
              DropdownButtonFormField<int>(
                initialValue: selectedCategoryId,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: categories.map((category) {
                  return DropdownMenuItem<int>(
                    value: int.parse(category['id'].toString()),
                    child: Text(category['name'].toString()),
                  );
                }).toList(),
                onChanged: isSaving
                    ? null
                    : (value) {
                        setState(() {
                          selectedCategoryId = value;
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
              onPressed:
                  isSaving || isLoading || categories.isEmpty
                      ? null
                      : saveClothes,
              child: isSaving
                  ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                  : const Text('Add to Wardrobe'),
            ),
          ],
        ),
      ),
    );
  }
}
