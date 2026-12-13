// API Service for Outfit Check
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/clothing.dart';
import 'package:flutter/foundation.dart';
class ApiService {
  // Alamat backend Flask
  static const String baseUrl = kIsWeb
      ? 'http://127.0.0.1:5002'
      : 'http://10.0.2.2:5002';

  // =====================================
  // GET ALL CATEGORIES
  // =====================================
  static Future<List<Map<String, dynamic>>> getCategories() async {
    final response = await http
        .get(Uri.parse('$baseUrl/all-categories'))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);

      return data.map((item) {
        return Map<String, dynamic>.from(item);
      }).toList();
    }

    throw Exception('Failed to load categories: ${response.body}');
  }

  // =====================================
  // GET ALL CLOTHES
  // =====================================
  static Future<List<Clothing>> getClothes() async {
    final response = await http
        .get(Uri.parse('$baseUrl/all-clothes'))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);

      return data.map((item) {
        final clothes = Map<String, dynamic>.from(item);

        return Clothing(
          id: clothes['id'].toString(),
          name: clothes['name'] ?? '',
          category: clothes['category'] ?? '',
          imagePath: getImageUrl(clothes['image_path'] ?? ''),
        );
      }).toList();
    }

    throw Exception('Failed to load clothes: ${response.body}');
  }

  // =====================================
  // GET CLOTHES DETAIL
  // =====================================
  static Future<Map<String, dynamic>> getClothesDetail(
    int clothesId,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/detail-clothes/$clothesId'),
    );

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(
        jsonDecode(response.body),
      );
    }

    throw Exception('Failed to load clothes detail');
  }

  // =====================================
  // ADD NEW CLOTHES
  // =====================================
  static Future<Clothing> addClothes({
    required String name,
    required int categoryId,
    required String categoryName,
    required List<int> imageBytes,
    required String fileName,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/add-clothes'),
    );

    request.fields['name'] = name;
    request.fields['category_id'] = categoryId.toString();

    request.files.add(
      http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: fileName,
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(
      streamedResponse,
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);

      return Clothing(
        id: data['id'].toString(),
        name: name,
        category: categoryName,
        imagePath: getImageUrl(data['image_path']),
      );
    }

    throw Exception('Failed to add clothes: ${response.body}');
  }

  // =====================================
  // DELETE CLOTHES
  // =====================================
  static Future<bool> deleteClothes(int clothesId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/delete-clothes/$clothesId'),
    );

    if (response.statusCode == 200) {
      return true;
    }

    throw Exception('Failed to delete clothes: ${response.body}');
  }

  // =====================================
  // GET IMAGE URL
  // =====================================
  static String getImageUrl(String imagePath) {
    if (imagePath.isEmpty) {
      return '';
    }

    if (imagePath.startsWith('http')) {
      return imagePath;
    }

    return '$baseUrl/uploads/$imagePath';
  }

  // =====================================
  // GET ALL FAVORITE OUTFITS
  // =====================================
  static Future<List<Map<String, dynamic>>> getFavorites() async {
    final response = await http.get(
      Uri.parse('$baseUrl/all-favorites'),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);

      return data.map((item) {
        return Map<String, dynamic>.from(item);
      }).toList();
    }

    throw Exception('Failed to load favorites');
  }

  // =====================================
  // ADD FAVORITE OUTFIT
  // =====================================
  static Future<int> addFavorite({
    required String name,
    required List<int> clothesIds,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/add-favorites'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'clothes_ids': clothesIds,
      }),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return data['id'];
    }

    throw Exception('Failed to save favorite: ${response.body}');
  }

  // =====================================
  // DELETE FAVORITE OUTFIT
  // =====================================
  static Future<bool> deleteFavorite(int favoriteId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/delete-favorites/$favoriteId'),
    );

    if (response.statusCode == 200) {
      return true;
    }

    throw Exception('Failed to delete favorite');
  }
}

