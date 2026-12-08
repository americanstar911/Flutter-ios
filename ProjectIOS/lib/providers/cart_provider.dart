import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

/// Корзина. После каждого изменения сохраняется на диск в JSON,
/// поэтому переживает закрытие приложения.
class CartProvider extends ChangeNotifier {
  static const _key = 'cart_json';

  final SharedPreferences _prefs;
  final List<CartItem> _items = [];

  CartProvider(this._prefs) {
    try {
      final raw = _prefs.getString(_key);
      if (raw != null) {
        final list = jsonDecode(raw) as List<dynamic>;
        _items.addAll(
          list.map((e) => CartItem.fromJson(e as Map<String, dynamic>)),
        );
      }
    } catch (_) {
      // повреждённые данные игнорируем
    }
  }

  void _changed() {
    notifyListeners();
    _prefs.setString(_key, jsonEncode(_items.map((i) => i.toJson()).toList()));
  }

  List<CartItem> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;
  int get count => _items.fold(0, (sum, i) => sum + i.quantity);
  double get subtotal => _items.fold(0, (sum, i) => sum + i.total);

  void add(Product product, String size) {
    final index = _items.indexWhere(
      (i) => i.product.id == product.id && i.size == size,
    );
    if (index == -1) {
      _items.add(CartItem(product: product, size: size));
    } else {
      _items[index].quantity++;
    }
    _changed();
  }

  void increment(CartItem item) {
    item.quantity++;
    _changed();
  }

  void decrement(CartItem item) {
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _items.remove(item);
    }
    _changed();
  }

  void remove(CartItem item) {
    _items.remove(item);
    _changed();
  }

  void clear() {
    _items.clear();
    _changed();
  }
}
