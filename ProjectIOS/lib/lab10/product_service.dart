import 'dart:convert';

import 'package:http/http.dart' as http;

import 'product.dart';

class ApiException implements Exception {
  final String message;

  ApiException(this.message);
}

class ProductService {
  static const String url = 'https://fakestoreapi.com/products';

  Future<List<Product>> fetchProducts() async {
    final response = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;

      return data
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    if (response.statusCode == 404) {
      throw ApiException('Error 404: products were not found.');
    }

    if (response.statusCode >= 500) {
      throw ApiException(
        'Error ${response.statusCode}: server problem. Try again later.',
      );
    }

    throw ApiException('Unexpected error: ${response.statusCode}');
  }
}
