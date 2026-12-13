
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  final VoidCallback onWardrobe;
  final VoidCallback onGenerate;
  final VoidCallback onFavorites;

  const HomePage({
    super.key,
    required this.onWardrobe,
    required this.onGenerate,
    required this.onFavorites,
  });

  static const Color brown = Color(0xFF8B654B);
  static const Color cream = Color(0xFFF8F1E9);
  static const Color beige = Color(0xFFEBDDD0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'OUTFIT',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: brown,
                        ),
                      ),
                      Text(
                        'CHECKIE',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: brown,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.settings_outlined,
                      color: brown,
                      size: 28,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Greeting
              const Text(
                'Hello, Fashion Lover!',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: brown,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'What are you wearing today? ✨',
                style: TextStyle(fontSize: 15),
              ),

              const SizedBox(height: 24),

              // Today's Outfit Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: beige,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Today's Outfit",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: brown,
                          ),
                        ),
                        Icon(Icons.favorite_border, color: brown),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      height: 155,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: cream,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.checkroom,
                            size: 75,
                            color: brown,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Your outfit inspiration',
                            style: TextStyle(color: brown),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: onGenerate,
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

              const SizedBox(height: 18),

              // Wardrobe and Favorite Summary
              Row(
                children: [
                  Expanded(
                    child: _summaryCard(
                      icon: Icons.checkroom,
                      title: 'My Wardrobe',
                      subtitle: 'Manage clothes',
                      onTap: onWardrobe,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _summaryCard(
                      icon: Icons.favorite,
                      title: 'Favorites',
                      subtitle: 'Saved looks',
                      onTap: onFavorites,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Recently Added
              Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recently Added',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: brown,
                    ),
                  ),
                  TextButton(
                    onPressed: onWardrobe,
                    child: const Text(
                      'See all ›',
                      style: TextStyle(color: brown),
                    ),
                  ),
                ],
              ),

              Container(
                height: 110,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: beige,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.checkroom_outlined,
                      size: 38,
                      color: brown,
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Your new clothes will appear here',
                      style: TextStyle(color: brown),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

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
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: beige,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(icon, color: brown, size: 30),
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
}

