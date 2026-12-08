import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/product_service.dart';

/// Три состояния экрана: загрузка, данные, ошибка.
enum LoadStatus { loading, success, error }

class ProductsProvider extends ChangeNotifier {
  final ProductService service;

  ProductsProvider(this.service);

  LoadStatus _status = LoadStatus.loading;
  List<Product> _items = [];
  String _error = '';

  LoadStatus get status => _status;
  List<Product> get items => _items;
  String get error => _error;

  /// showSpinner: false — для pull-to-refresh, там свой индикатор.
  Future<void> load({bool showSpinner = true}) async {
    if (showSpinner) {
      _status = LoadStatus.loading;
      notifyListeners();
    }

    try {
      _items = await service.fetchProducts();
      _status = LoadStatus.success;
    } on ApiException catch (e) {
      _fail(e.message);
    } on TimeoutException {
      _fail('Connection timed out. Please try again.');
    } catch (_) {
      _fail('No connection. Check your internet and try again.');
    }
    notifyListeners();
  }

  void _fail(String message) {
    _error = message;
    _status = LoadStatus.error;
  }
}
