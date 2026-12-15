import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/product.dart';

/// Any loading problem, with a message that can be shown to the user.
class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => 'ApiException: $message';
}

/// Loads the catalog from the mockapi.io REST API. The client can be replaced in tests.
class ProductService {
  static const url = 'https://6b214efb8adfc6ddf4fca451.mockapi.io/products';

  final http.Client _client;
  final Duration timeout;

  ProductService({
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  Future<List<Product>> fetchProducts() async {
    final http.Response response;
    try {
      response = await _client.get(Uri.parse(url)).timeout(timeout);
    } on TimeoutException {
      throw const ApiException('Connection timed out. Please try again.');
    } on SocketException {
      throw const ApiException('No internet connection. Check your network.');
    } on http.ClientException {
      // The http package wraps network errors (no internet, DNS) in ClientException.
      throw const ApiException('No internet connection. Check your network.');
    }

    if (response.statusCode == 404) {
      throw const ApiException('Error 404: catalog not found.');
    }
    if (response.statusCode != 200) {
      throw ApiException(
        'Error ${response.statusCode}: server problem. Try again later.',
      );
    }

    try {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    } on FormatException {
      // The body is not valid JSON.
      throw const ApiException('Invalid server response.');
    } on TypeError {
      // Valid JSON, but not the expected shape (wrong field types).
      throw const ApiException('Invalid server response.');
    }
  }
}
