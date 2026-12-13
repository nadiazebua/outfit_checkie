
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/clothing.dart';
import '../services/api_service.dart';

class HomePage extends StatefulWidget {
  final VoidCallback onWardrobe;
  final VoidCallback onGenerate;
  final VoidCallback onFavorites;

  const HomePage({
    super.key,
    required this.onWardrobe,
    required this.onGenerate,
    required this.onFavorites,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color brown = Color(0xFF8B654B);
  static const Color cream = Color(0xFFF8F1E9);
  static const Color beige = Color(0xFFEBDDD0);

  List<Clothing> clothes = [];
  Clothing? featuredClothing;

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadClothes();
  }

  // LOAD CLOTHES AND PICK RANDOM OUTFIT
  Future<void> loadClothes() async {
    try {
      final result = await ApiService.getClothes();

      print('JUMLAH BAJU DI HOME: ${result.length}');

      // Exclude bags from Today's Outfit
      final outfitItems = result.where((item) {
        final category = item.category.toLowerCase();
        final name = item.name.toLowerCase();

        return !category.contains('bag') &&
            !category.contains('tas') &&
            !name.contains('bag') &&
            !name.contains('tas');
      }).toList();

      // Random selection
      Clothing? randomClothing;

      if (outfitItems.isNotEmpty) {
        final random = Random();
        randomClothing =
        outfitItems[random.nextInt(outfitItems.length)];
      }

      if (!mounted) return;

      setState(() {
        clothes = result;
        featuredClothing = randomClothing;
        isLoading = false;
        errorMessage = null;
      });

      print('RANDOM OUTFIT: ${featuredClothing?.name}');
      print('RANDOM IMAGE: ${featuredClothing?.imagePath}');
    } catch (e) {
      print('HOME LOAD ERROR: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: RefreshIndicator(
          color: brown,
          onRefresh: loadClothes,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'OUTFIT',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: brown,
                          ),
                        ),
                        Text(
                          'CHECKIE',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: brown,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: loadClothes,
                      icon: const Icon(
                        Icons.refresh,
                        color: brown,
                        size: 28,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // GREETING
                const Text(
                  'Hello, Fashion Lover! ✨',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: brown,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'What are you wearing today?',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 25),

                // TODAY'S OUTFIT
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: beige,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Today's Outfit",
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: brown,
                        ),
                      ),

                      const SizedBox(height: 15),

                      if (isLoading)
                        _loadingBox(220)
                      else if (errorMessage != null)
                        _emptyBox(
                          'Unable to load clothes',
                          Icons.error_outline,
                          height: 220,
                        )
                      else if (featuredClothing == null)
                          _emptyBox(
                            'No clothing available. Add clothes first!',
                            Icons.checkroom,
                            height: 220,
                          )
                        else
                          ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.network(
                              featuredClothing!.imagePath,
                              width: double.infinity,
                              height: 220,
                              fit: BoxFit.cover,
                              loadingBuilder: (
                                  context,
                                  child,
                                  loadingProgress,
                                  ) {
                                if (loadingProgress == null) {
                                  return child;
                                }

                                return _loadingBox(220);
                              },
                              errorBuilder: (
                                  context,
                                  error,
                                  stackTrace,
                                  ) {
                                print('HOME IMAGE ERROR: $error');

                                return _emptyBox(
                                  'Image could not be loaded',
                                  Icons.broken_image_outlined,
                                  height: 220,
                                );
                              },
                            ),
                          ),

                      const SizedBox(height: 10),

                      if (!isLoading && featuredClothing != null)
                        Center(
                          child: Text(
                            featuredClothing!.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: brown,
                              fontSize: 15,
                            ),
                          ),
                        ),

                      const SizedBox(height: 15),

                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: widget.onGenerate,
                          icon: const Icon(Icons.shuffle),
                          label: const Text('Generate Outfit'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: brown,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // QUICK ACCESS
                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        icon: Icons.checkroom,
                        title: 'My Wardrobe',
                        subtitle: 'Manage clothes',
                        onTap: widget.onWardrobe,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _summaryCard(
                        icon: Icons.favorite,
                        title: 'Favorites',
                        subtitle: 'Saved outfits',
                        onTap: widget.onFavorites,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // OUTFIT INSPIRATION
                const Text(
                  'Outfit Inspiration',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: brown,
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _inspirationCard(
                        icon: Icons.wb_sunny_outlined,
                        title: 'Casual Look',
                        subtitle: 'Simple & comfortable',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _inspirationCard(
                        icon: Icons.auto_awesome,
                        title: 'Daily Style',
                        subtitle: 'Your everyday fashion',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // RECENTLY ADDED
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recently Added',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: brown,
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onWardrobe,
                      child: const Text(
                        'See all ›',
                        style: TextStyle(color: brown),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                if (isLoading)
                  _loadingBox(150)
                else if (errorMessage != null)
                  _emptyBox(
                    'Could not load your clothes',
                    Icons.error_outline,
                  )
                else if (clothes.isEmpty)
                    _emptyBox(
                      'Your clothes will appear here',
                      Icons.checkroom_outlined,
                    )
                  else
                    SizedBox(
                      height: 180,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: clothes.length > 5 ? 5 : clothes.length,
                        itemBuilder: (context, index) {
                          final item = clothes[index];

                          return Container(
                            width: 130,
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              color: beige,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius:
                                    const BorderRadius.vertical(
                                      top: Radius.circular(15),
                                    ),
                                    child: Image.network(
                                      item.imagePath,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (
                                          context,
                                          error,
                                          stackTrace,
                                          ) {
                                        print('RECENT IMAGE ERROR: $error');

                                        return const Center(
                                          child: Icon(
                                            Icons.broken_image_outlined,
                                            size: 40,
                                            color: brown,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),

                                Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: brown,
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        item.category,
                                        style: const TextStyle(
                                          color: brown,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // SUMMARY CARD
  Widget _summaryCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: beige,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(icon, color: brown, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: brown,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // INSPIRATION CARD
  Widget _inspirationCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: beige,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 35, color: brown),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: brown,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  // EMPTY BOX
  Widget _emptyBox(
      String message,
      IconData icon, {
        double height = 120,
      }) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 45, color: brown),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: brown),
          ),
        ],
      ),
    );
  }

  // LOADING BOX
  Widget _loadingBox(double height) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: brown),
      ),
    );
  }
}
