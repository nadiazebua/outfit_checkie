
import 'package:flutter/foundation.dart';
import '../models/favorite_outfit.dart';

class FavoriteStore {
  static final ValueNotifier<List<FavoriteOutfit>> favorites =
      ValueNotifier<List<FavoriteOutfit>>([]);

  static void add(FavoriteOutfit outfit) {
    final alreadyExists = favorites.value.any(
      (item) => item.id == outfit.id,
    );

    if (alreadyExists) return;

    favorites.value = [
      ...favorites.value,
      outfit,
    ];
  }

  static void remove(String id) {
    favorites.value = favorites.value
        .where((item) => item.id != id)
        .toList();
  }
}
