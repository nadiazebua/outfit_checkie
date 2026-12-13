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

  Future<void> fetchWardrobe() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final List<Clothing> allClothes = await ApiService.getClothes();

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
      generateOutfit();
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = "Gagal memuat data pakaian: $e";
      });
    }
  }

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

  // Mengganti 1 kategori item saja saat kartunya diklik
  void changeSingleItem(String category) {
    final list = wardrobe[category]!;
    if (list.length <= 1) return;

    setState(() {
      if (category == "Top" && selectedTop != null) {
        int nextIndex = (list.indexOf(selectedTop!) + 1) % list.length;
        selectedTop = list[nextIndex];
      } else if (category == "Bottom" && selectedBottom != null) {
        int nextIndex = (list.indexOf(selectedBottom!) + 1) % list.length;
        selectedBottom = list[nextIndex];
      } else if (category == "Shoes" && selectedShoe != null) {
        int nextIndex = (list.indexOf(selectedShoe!) + 1) % list.length;
        selectedShoe = list[nextIndex];
      }
    });
  }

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

      await ApiService.addFavorite(
        name: outfitName,
        clothesIds: clothesIds,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Outfit berhasil disimpan ke Favorite! ❤️"),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal menyimpan outfit ke Favorite: $e"),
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

  Widget buildOutfitCard({
    required String categoryLabel,
    required String fallbackEmoji,
    required Clothing? item,
  }) {
    final imageUrl =
        item != null ? ApiService.getImageUrl(item.imagePath) : '';

    return GestureDetector(
      onTap: item != null ? () => changeSingleItem(categoryLabel) : null,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFEDE4DB),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1.05,
              child: Container(
                color: const Color(0xFFE5E5E5),
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Center(
                            child: Text(
                              fallbackEmoji,
                              style: const TextStyle(fontSize: 48),
                            ),
                          );
                        },
                      )
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              fallbackEmoji,
                              style: const TextStyle(fontSize: 44),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "Belum dipilih",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.brown.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
              child: Column(
                children: [
                  Text(
                    item != null ? item.name : "Pilih $categoryLabel",
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D241E),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    "$categoryLabel • Tap to swap",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6E5D52),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
        backgroundColor: const Color(0xFFF5F0EB),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Random Outfit Generator",
          style: TextStyle(
            color: Color(0xFF2D241E),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            onPressed: fetchWardrobe,
            icon: const Icon(Icons.refresh, color: Color(0xFF2D241E)),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth > 600) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: buildOutfitCard(
                                    categoryLabel: "Top",
                                    fallbackEmoji: "👕",
                                    item: selectedTop,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: buildOutfitCard(
                                    categoryLabel: "Bottom",
                                    fallbackEmoji: "👖",
                                    item: selectedBottom,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: buildOutfitCard(
                                    categoryLabel: "Shoes",
                                    fallbackEmoji: "👟",
                                    item: selectedShoe,
                                  ),
                                ),
                              ],
                            );
                          } else {
                            return Column(
                              children: [
                                buildOutfitCard(
                                  categoryLabel: "Top",
                                  fallbackEmoji: "👕",
                                  item: selectedTop,
                                ),
                                const SizedBox(height: 14),
                                buildOutfitCard(
                                  categoryLabel: "Bottom",
                                  fallbackEmoji: "👖",
                                  item: selectedBottom,
                                ),
                                const SizedBox(height: 14),
                                buildOutfitCard(
                                  categoryLabel: "Shoes",
                                  fallbackEmoji: "👟",
                                  item: selectedShoe,
                                ),
                              ],
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: generateOutfit,
                          icon: Icon(
                            hasGenerated ? Icons.refresh : Icons.auto_awesome,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF8B6F5A),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                            elevation: 0,
                          ),
                          label: Text(
                            hasGenerated
                                ? "Regenerate Outfit"
                                : "Generate Outfit",
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: isSaving ? null : saveToFavorite,
                          icon: isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF8B6F5A),
                                  ),
                                )
                              : const Icon(Icons.favorite_border),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF8B6F5A),
                            side: const BorderSide(
                              color: Color(0xFF8B6F5A),
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          label: Text(
                            isSaving ? "Saving..." : "Save to Favorite",
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
