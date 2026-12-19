import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => 'ApiException: $message';
}

class ProductService {
  static const url = 'https://6b214efb8adfc6ddf4fca451.mockapi.io/products';

  final http.Client _client;
  final Duration timeout;

  ProductService({
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  Future<List<Product>> fetchProducts() async {
    try {
      final response = await _client.get(Uri.parse(url)).timeout(timeout);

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
    } on TimeoutException {
      throw const ApiException('Connection timed out. Please try again.');
    } on SocketException {
      throw const ApiException('No internet connection. Check your network.');
    } on http.ClientException {
      throw const ApiException('No internet connection. Check your network.');
    } on FormatException {
      throw const ApiException('Invalid server response.');
    } on TypeError {
      throw const ApiException('Invalid server response.');
    }
  }
}
