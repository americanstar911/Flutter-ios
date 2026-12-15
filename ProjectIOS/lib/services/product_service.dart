import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);
}

/// Loads the catalog from the mockapi.io REST API. The client can be replaced in tests.
class ProductService {
  static const url = 'https://6b214efb8adfc6ddf4fca451.mockapi.io/products';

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

    final list = jsonDecode(response.body) as List<dynamic>;
    return list
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
