// API Service for Outfit Checkie
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/clothing.dart';

class ApiService {
  // Gunakan 10.0.2.2 untuk Android Emulator, dan 127.0.0.1 untuk Windows/Web
    static String get baseUrl {
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.windows) {
      return 'http://127.0.0.1:5002';
    }
    return 'http://10.0.2.2:5002';
  }


  // Helper untuk membuat URL lengkap gambar dari backend
  static String getImageUrl(String imagePath) {
    if (imagePath.isEmpty) return '';
    if (imagePath.startsWith('http')) return imagePath;
    return '$baseUrl/uploads/$imagePath';
  }

  // 1. Mengambil seluruh pakaian dari database (/all-clothes)
  static Future<List<Clothing>> getAllClothes() async {
    final response = await http.get(Uri.parse('$baseUrl/all-clothes'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => Clothing.fromJson(item)).toList();
    } else {
      throw Exception('Gagal mengambil data pakaian: ${response.statusCode}');
    }
  }

  // 2. Menyimpan hasil outfit ke Favorite (/add-favorites)
  static Future<bool> addFavoriteOutfit({
    required String name,
    required List<int> clothesIds,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/add-favorites'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'clothes_ids': clothesIds,
      }),
    );

    return response.statusCode == 201;
  }
}
