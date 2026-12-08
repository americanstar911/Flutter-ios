import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);
}

/// Загрузка каталога по HTTP. Каталог — файл api/products.json
/// в публичном GitHub-репозитории проекта, отдаётся через raw.githubusercontent.
/// http.Client передаётся снаружи, чтобы в тестах подменить сеть.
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
