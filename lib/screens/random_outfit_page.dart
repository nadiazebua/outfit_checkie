// Random Outfit Page Outfit Checkie
// Random Outfit Page Outfit Checkie
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/clothing.dart';
import '../services/api_service.dart';

class RandomOutfitPage extends StatefulWidget {
  const RandomOutfitPage({super.key});

  @override
  State<RandomOutfitPage> createState() => _RandomOutfitPageState();
}

class _RandomOutfitPageState extends State<RandomOutfitPage> {
  Map<String, List<Clothing>> wardrobe = {
    "Top": [],
    "Bottom": [],
    "Shoes": [],
  };

  Clothing? selectedTop;
  Clothing? selectedBottom;
  Clothing? selectedShoe;

  bool isLoading = true;
  bool isSaving = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchWardrobe();
  }

  // 1. Mengambil data asli dari API dan mengelompokkan berdasarkan kategori
  Future<void> fetchWardrobe() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final List<Clothing> allClothes = await ApiService.getAllClothes();

      final List<Clothing> tops = [];
      final List<Clothing> bottoms = [];
      final List<Clothing> shoes = [];

      for (var item in allClothes) {
        final cat = item.category.trim().toLowerCase();
        if (cat == 'top' || cat == 'tops' || cat == 'atasan') {
          tops.add(item);
        } else if (cat == 'bottom' || cat == 'bottoms' || cat == 'bawahan') {
          bottoms.add(item);
        } else if (cat == 'shoes' || cat == 'shoe' || cat == 'sepatu') {
          shoes.add(item);
        }
      }

      setState(() {
        wardrobe = {
          "Top": tops,
          "Bottom": bottoms,
          "Shoes": shoes,
        };
        isLoading = false;
      });
        } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = "Detail error: $e";
      });
    }

  }

  // 2. Mengacak outfit & menangani kategori kosong
  void generateOutfit() {
    List<String> missingCategories = [];
    if (wardrobe["Top"]!.isEmpty) missingCategories.add("Top");
    if (wardrobe["Bottom"]!.isEmpty) missingCategories.add("Bottom");
    if (wardrobe["Shoes"]!.isEmpty) missingCategories.add("Shoes");

    if (missingCategories.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Kategori ${missingCategories.join(', ')} masih kosong. Tambahkan pakaian terlebih dahulu!",
          ),
        ),
      );
      return;
    }

    final random = Random();

    setState(() {
      selectedTop = wardrobe["Top"]![random.nextInt(wardrobe["Top"]!.length)];
      selectedBottom =
          wardrobe["Bottom"]![random.nextInt(wardrobe["Bottom"]!.length)];
      selectedShoe =
          wardrobe["Shoes"]![random.nextInt(wardrobe["Shoes"]!.length)];
    });
  }

  // 3. Menghubungkan Save to Favorite ke backend API
  Future<void> saveToFavorite() async {
    if (selectedTop == null ||
        selectedBottom == null ||
        selectedShoe == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Tekan Generate Outfit terlebih dahulu!"),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final List<int> clothesIds = [
        int.parse(selectedTop!.id),
        int.parse(selectedBottom!.id),
        int.parse(selectedShoe!.id),
      ];

      final outfitName = "${selectedTop!.name} + ${selectedBottom!.name}";

      final success = await ApiService.addFavoriteOutfit(
        name: outfitName,
        clothesIds: clothesIds,
      );

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Outfit berhasil disimpan ke Favorite! ❤️"),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Gagal menyimpan outfit ke Favorite."),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Terjadi kesalahan saat menyimpan: $e"),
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

  // Widget kartu item pakaian dengan foto asli + fallback emoji
  Widget buildOutfitCard({
    required String categoryLabel,
    required String fallbackEmoji,
    required Clothing? item,
  }) {
    final imageUrl =
        item != null ? ApiService.getImageUrl(item.imagePath) : '';

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 52,
                        height: 52,
                        color: const Color(0xFFF5F0EB),
                        alignment: Alignment.center,
                        child: Text(
                          fallbackEmoji,
                          style: const TextStyle(fontSize: 24),
                        ),
                      );
                    },
                  )
                : Container(
                    width: 52,
                    height: 52,
                    color: const Color(0xFFF5F0EB),
                    alignment: Alignment.center,
                    child: Text(
                      fallbackEmoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
          ),
          title: Text(
            categoryLabel,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF5D4037),
            ),
          ),
          subtitle: Text(
            item != null ? item.name : "-",
            style: const TextStyle(fontSize: 15),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasGenerated = selectedTop != null &&
        selectedBottom != null &&
        selectedShoe != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F0EB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF8B6F5A),
        title: const Text(
          "Random Outfit Generator",
          style: TextStyle(
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            onPressed: fetchWardrobe,
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: "Refresh Data Pakaian",
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF8B6F5A),
              ),
            )
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: fetchWardrobe,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF8B6F5A),
                            foregroundColor: Colors.white,
                          ),
                          child: const Text("Coba Lagi"),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      buildOutfitCard(
                        categoryLabel: "Top",
                        fallbackEmoji: "👕",
                        item: selectedTop,
                      ),
                      const SizedBox(height: 10),
                      buildOutfitCard(
                        categoryLabel: "Bottom",
                        fallbackEmoji: "👖",
                        item: selectedBottom,
                      ),
                      const SizedBox(height: 10),
                      buildOutfitCard(
                        categoryLabel: "Shoes",
                        fallbackEmoji: "👟",
                        item: selectedShoe,
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: generateOutfit,
                          icon: Icon(
                            hasGenerated ? Icons.refresh : Icons.auto_awesome,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF8B6F5A),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          label: Text(
                            hasGenerated
                                ? "Regenerate Outfit"
                                : "Generate Outfit",
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: isSaving ? null : saveToFavorite,
                          icon: const Icon(Icons.favorite_border),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFA1887F),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          label: Text(
                            isSaving ? "Menyimpan..." : "Save to Favorite",
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
