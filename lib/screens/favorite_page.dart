
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  static const Color cream = Color(0xFFFFF8EF);
  static const Color brown = Color(0xFF795548);
  static const Color darkBrown = Color(0xFF4E342E);

  List<Map<String, dynamic>> favorites = [];
  bool isLoading = true;
  String? errorMessage;
  final Set<int> deletingIds = {};

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  // GET FAVORITES FROM DATABASE
  Future<void> loadFavorites() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await ApiService.getFavorites();

      if (!mounted) return;

      setState(() {
        favorites = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  // DELETE FAVORITE FROM DATABASE
  Future<void> deleteFavorite(int favoriteId) async {
    if (deletingIds.contains(favoriteId)) return;

    setState(() {
      deletingIds.add(favoriteId);
    });

    try {
      await ApiService.deleteFavorite(favoriteId);

      if (!mounted) return;

      setState(() {
        favorites.removeWhere(
          (outfit) => int.tryParse(
            outfit['id'].toString(),
          ) == favoriteId,
        );
        deletingIds.remove(favoriteId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Outfit removed from favorites'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        deletingIds.remove(favoriteId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete favorite: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text(
          'My Favorite Outfits',
          style: TextStyle(
            color: darkBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: cream,
        elevation: 0,
        iconTheme: const IconThemeData(color: darkBrown),
        actions: [
          IconButton(
            tooltip: 'Refresh favorites',
            icon: const Icon(Icons.refresh),
            onPressed: loadFavorites,
          ),
        ],
      ),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: brown,
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.cloud_off,
                size: 65,
                color: brown,
              ),
              const SizedBox(height: 16),
              const Text(
                'Could not load favorites',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: darkBrown,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: brown),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: loadFavorites,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (favorites.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border,
              size: 85,
              color: brown,
            ),
            SizedBox(height: 16),
            Text(
              'No Favorite Outfits Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkBrown,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Save your favorite outfits here!',
              style: TextStyle(color: brown),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadFavorites,
      color: brown,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: favorites.length,
        itemBuilder: (context, index) {
          final outfit = favorites[index];

          final int? favoriteId =
              int.tryParse(outfit['id'].toString());

          final List items =
              outfit['items'] is List ? outfit['items'] : [];

          return Card(
            color: Colors.white,
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.checkroom,
                        color: brown,
                        size: 30,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          outfit['name']?.toString() ??
                              'My Favorite Outfit',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: darkBrown,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove favorite',
                        icon: deletingIds.contains(favoriteId)
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.favorite,
                                color: Colors.red,
                              ),
                        onPressed: favoriteId == null ||
                                deletingIds.contains(favoriteId)
                            ? null
                            : () => deleteFavorite(favoriteId),
                      ),
                    ],
                  ),
                  const Divider(),
                  if (items.isEmpty)
                    const Text(
                      'No clothing items found.',
                      style: TextStyle(color: brown),
                    ),
                  ...items.map((item) {
                    final clothes = Map<String, dynamic>.from(item);

                    final imagePath =
                        clothes['image_path']?.toString() ?? '';

                    final imageUrl =
                        imagePath.isEmpty
                            ? ''
                            : ApiService.getImageUrl(imagePath);

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: imageUrl.isEmpty
                                ? Container(
                                    width: 65,
                                    height: 65,
                                    color: cream,
                                    child: const Icon(
                                      Icons.checkroom,
                                      color: brown,
                                    ),
                                  )
                                : Image.network(
                                    imageUrl,
                                    width: 65,
                                    height: 65,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) {
                                      return Container(
                                        width: 65,
                                        height: 65,
                                        color: cream,
                                        child: const Icon(
                                          Icons.broken_image,
                                          color: brown,
                                        ),
                                      );
                                    },
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  clothes['clothes_name']?.toString() ??
                                      'Unknown item',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: darkBrown,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  clothes['category']?.toString() ?? '',
                                  style: const TextStyle(
                                    color: brown,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
