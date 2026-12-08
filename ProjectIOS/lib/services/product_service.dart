import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);
}

/// Загрузка обуви с https://dummyjson.com.
/// http.Client передаётся снаружи, чтобы в тестах подменить сеть.
class ProductService {
  static const _baseUrl = 'https://dummyjson.com/products';
  static const categories = ['mens-shoes', 'womens-shoes'];

  final http.Client _client;

  ProductService({http.Client? client}) : _client = client ?? http.Client();

  /// Мужская и женская обувь, два запроса параллельно.
  Future<List<Product>> fetchShoes() async {
    final lists = await Future.wait(
      categories.map((c) => _getList('$_baseUrl/category/$c')),
    );
    return [for (final list in lists) ...list];
  }

  /// Один товар по id (для deep link).
  Future<Product> fetchProduct(int id) async {
    final json = await _get('$_baseUrl/$id');
    return Product.fromJson(json);
  }

  Future<List<Product>> _getList(String url) async {
    final json = await _get(url);
    final list = json['products'] as List<dynamic>;
    return list
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> _get(String url) async {
    final response = await _client
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 404) {
      throw const ApiException('Error 404: product not found.');
    }
    if (response.statusCode != 200) {
      throw ApiException(
        'Error ${response.statusCode}: server problem. Try again later.',
      );
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
