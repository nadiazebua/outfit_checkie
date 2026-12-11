
import 'package:flutter/material.dart';
import '../models/clothing.dart';
import '../services/api_service.dart';
import 'add_clothes_page.dart';

class WardrobePage extends StatefulWidget {
  const WardrobePage({super.key});

  @override
  State<WardrobePage> createState() => _WardrobePageState();
}

class _WardrobePageState extends State<WardrobePage> {
  List<Clothing> clothes = [];

  String selectedCategory = 'All';
  bool isLoading = true;

  final List<String> categories = [
    'All',
    'Tops',
    'Bottoms',
    'Dresses',
    'Jackets',
    'Shoes',
    'Bags',
  ];

  @override
  void initState() {
    super.initState();
    loadClothes();
  }

  // AMBIL DATA DARI DATABASE
  Future<void> loadClothes() async {
    setState(() {
      isLoading = true;
    });

    try {
      final result = await ApiService.getClothes();

      if (!mounted) return;

      setState(() {
        clothes = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load clothes: $e'),
        ),
      );
    }
  }

  // BUKA HALAMAN ADD CLOTHES
  Future<void> addClothes() async {
    await Navigator.push<Clothing>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddClothesPage(),
      ),
    );

    if (!mounted) return;

    await loadClothes();
  }

  // HAPUS PAKAIAN DARI DATABASE
  Future<void> deleteClothes(Clothing clothing) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Clothes'),
        content: Text(
          'Are you sure you want to delete ${clothing.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final clothesId = int.tryParse(clothing.id);

    if (clothesId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid clothes ID'),
        ),
      );
      return;
    }

    try {
      await ApiService.deleteClothes(clothesId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Clothes deleted successfully!'),
        ),
      );

      await loadClothes();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete clothes: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const brown = Color(0xFF8B654B);
    const cream = Color(0xFFF8F1E9);

    final filteredClothes = selectedCategory == 'All'
        ? clothes
        : clothes
            .where(
              (item) => item.category == selectedCategory,
            )
            .toList();

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        title: const Text(
          'My Wardrobe',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: loadClothes,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              height: 45,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = categories[index];

                  return ChoiceChip(
                    label: Text(category),
                    selected: selectedCategory == category,
                    selectedColor: brown,
                    backgroundColor:
                        const Color(0xFFEBDDD0),
                    labelStyle: TextStyle(
                      color: selectedCategory == category
                          ? Colors.white
                          : brown,
                    ),
                    showCheckmark: false,
                    onSelected: (_) {
                      setState(() {
                        selectedCategory = category;
                      });
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : filteredClothes.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.checkroom,
                                size: 80,
                                color: brown,
                              ),
                              SizedBox(height: 12),
                              Text('No clothes yet'),
                              Text(
                                'Add clothes to your wardrobe',
                              ),
                            ],
                          ),
                        )
                      : GridView.builder(
                          itemCount: filteredClothes.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.8,
                          ),
                          itemBuilder: (context, index) {
                            final item = filteredClothes[index];

                            return Card(
                              color:
                                  const Color(0xFFEBDDD0),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Image.network(
                                          item.imagePath,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (_, _, _) =>
                                                  const Icon(
                                            Icons.checkroom,
                                            size: 60,
                                            color: brown,
                                          ),
                                        ),
                                        Positioned(
                                          top: 4,
                                          right: 4,
                                          child: IconButton(
                                            style:
                                                IconButton.styleFrom(
                                              backgroundColor:
                                                  Colors.white,
                                            ),
                                            onPressed: () =>
                                                deleteClothes(item),
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding:
                                        const EdgeInsets.all(8),
                                    child: Column(
                                      children: [
                                        Text(
                                          item.name,
                                          style:
                                              const TextStyle(
                                            fontWeight:
                                                FontWeight.bold,
                                          ),
                                        ),
                                        Text(item.category),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: brown,
                  foregroundColor: Colors.white,
                ),
                onPressed: addClothes,
                icon: const Icon(Icons.add),
                label: const Text('Add Clothes'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
