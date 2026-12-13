
import 'package:flutter/material.dart';
import '../models/favorite_outfit.dart';
import '../services/favorite_store.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  static const Color cream = Color(0xFFFFF8EF);
  static const Color brown = Color(0xFF795548);
  static const Color darkBrown = Color(0xFF4E342E);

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
      ),
      body: ValueListenableBuilder<List<FavoriteOutfit>>(
        valueListenable: FavoriteStore.favorites,
        builder: (context, favorites, child) {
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

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final outfit = favorites[index];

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
                              outfit.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: darkBrown,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove favorite',
                            icon: const Icon(
                              Icons.favorite,
                              color: Colors.red,
                            ),
                            onPressed: () {
                              FavoriteStore.remove(outfit.id);

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Outfit removed from favorites',
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const Divider(),
                      ...outfit.clothes.map(
                        (item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.checkroom_outlined,
                                size: 18,
                                color: brown,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item,
                                  style: const TextStyle(
                                    color: darkBrown,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
