import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);
}

/// Loads api/products.json from GitHub. The client can be replaced in tests.
class ProductService {
  static const url =
      'https://raw.githubusercontent.com/americanstar911/Flutter-ios/main/'
      'ProjectIOS/api/products.json';

  final http.Client _client;

  ProductService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Product>> fetchProducts() async {
    final response = await _client
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 404) {
      throw const ApiException('Error 404: catalog not found.');
    }
    if (response.statusCode != 200) {
      throw ApiException(
        'Error ${response.statusCode}: server problem. Try again later.',
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final list = json['products'] as List<dynamic>;
    return list
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
