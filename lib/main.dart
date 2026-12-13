
import 'package:flutter/material.dart';

import 'screens/home_page.dart';
import 'screens/wardrobe_page.dart';
import 'screens/random_outfit_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Outfit Checkie',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF8F1E9),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B654B),
        ),
        useMaterial3: true,
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;

  static const Color brown = Color(0xFF8B654B);
  static const Color cream = Color(0xFFF8F1E9);

  late final List<Widget> pages = [
    HomePage(
      onWardrobe: () => changePage(1),
      onGenerate: () => changePage(2),
      onFavorites: () => changePage(3),
    ),
    const WardrobePage(),
    const RandomOutfitPage(),
    const SimplePage(
      title: 'Favorites',
      icon: Icons.favorite_border,
      message: 'Your favorite outfits will appear here.',
    ),
    const SimplePage(
      title: 'Profile',
      icon: Icons.person_outline,
      message: 'Your profile will appear here.',
    ),
  ];

  void changePage(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: changePage,
        type: BottomNavigationBarType.fixed,
        backgroundColor: cream,
        selectedItemColor: brown,
        unselectedItemColor: Colors.black54,
        selectedFontSize: 11,
        unselectedFontSize: 10,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.checkroom_outlined),
            label: 'Wardrobe',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shuffle),
            label: 'Generate',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// Temporary page for Favorites and Profile
class SimplePage extends StatelessWidget {
  final String title;
  final IconData icon;
  final String message;

  const SimplePage({
    super.key,
    required this.title,
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F1E9),
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFFF8F1E9),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 75,
              color: const Color(0xFF8B654B),
            ),
            const SizedBox(height: 15),
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(message),
          ],
        ),
      ),
    );
  }
}
