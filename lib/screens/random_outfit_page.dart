
import 'dart:math';
import 'package:flutter/material.dart';

import '../models/favorite_outfit.dart';
import '../services/favorite_store.dart';

class RandomOutfitPage extends StatefulWidget {
  const RandomOutfitPage({super.key});

  @override
  State<RandomOutfitPage> createState() =>
      _RandomOutfitPageState();
}

class _RandomOutfitPageState extends State<RandomOutfitPage> {
  List<String> tops = [
    "Kaos Hitam",
    "Kemeja Putih",
    "Hoodie Abu"
  ];

  List<String> bottoms = [
    "Jeans Biru",
    "Cargo Pants"
  ];

  List<String> shoes = [
    "Sneakers Putih",
    "Running Shoes"
  ];

  String selectedTop = "-";
  String selectedBottom = "-";
  String selectedShoe = "-";

  void generateOutfit() {
    if (tops.isEmpty || bottoms.isEmpty || shoes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Data pakaian belum lengkap. Silakan tambahkan pakaian terlebih dahulu.",
          ),
        ),
      );
      return;
    }

    Random random = Random();

    setState(() {
      selectedTop = tops[random.nextInt(tops.length)];
      selectedBottom = bottoms[random.nextInt(bottoms.length)];
      selectedShoe = shoes[random.nextInt(shoes.length)];
    });
  }

  void saveToFavorite() {
    if (selectedTop == "-" ||
        selectedBottom == "-" ||
        selectedShoe == "-") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Generate outfit terlebih dahulu sebelum menyimpan!",
          ),
        ),
      );
      return;
    }

    final outfit = FavoriteOutfit(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: "My Favorite Outfit",
      clothes: [
        selectedTop,
        selectedBottom,
        selectedShoe,
      ],
    );

    FavoriteStore.add(outfit);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Outfit berhasil disimpan ke Favorite!"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F0EB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF8B6F5A),
        title: const Text(
          "Random Outfit Generator",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            Card(
              elevation: 4,
              child: ListTile(
                leading: const Text(
                  "👕",
                  style: TextStyle(fontSize: 24),
                ),
                title: const Text("Top"),
                subtitle: Text(selectedTop),
              ),
            ),

            const SizedBox(height: 10),

            Card(
              elevation: 4,
              child: ListTile(
                leading: const Text(
                  "👖",
                  style: TextStyle(fontSize: 24),
                ),
                title: const Text("Bottom"),
                subtitle: Text(selectedBottom),
              ),
            ),

            const SizedBox(height: 10),

            Card(
              elevation: 4,
              child: ListTile(
                leading: const Text(
                  "👟",
                  style: TextStyle(fontSize: 24),
                ),
                title: const Text("Shoes"),
                subtitle: Text(selectedShoe),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: generateOutfit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B6F5A),
                  foregroundColor: Colors.white,
                ),
                child: const Text("Generate Outfit"),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveToFavorite,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA1887F),
                  foregroundColor: Colors.white,
                ),
                child: const Text("Save to Favorite"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
