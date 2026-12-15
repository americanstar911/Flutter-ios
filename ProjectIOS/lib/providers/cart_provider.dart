import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

/// Shopping cart, saved to disk after every change.
/// Every change builds a new list, the old one is never mutated.
class CartProvider extends ChangeNotifier {
  static const _key = 'cart_json';

  final SharedPreferences _prefs;
  List<CartItem> _items = const [];

  CartProvider(this._prefs) {
    try {
      final raw = _prefs.getString(_key);
      if (raw != null) {
        final list = jsonDecode(raw) as List<dynamic>;
        _items = List.unmodifiable(
          list.map((e) => CartItem.fromJson(e as Map<String, dynamic>)),
        );
      }
    } catch (_) {
      // Ignore corrupted saved data.
    }
  }

  void _set(List<CartItem> items) {
    _items = List.unmodifiable(items);
    notifyListeners();
    _prefs.setString(_key, jsonEncode(_items.map((i) => i.toJson()).toList()));
  }

  List<CartItem> get items => _items;
  bool get isEmpty => _items.isEmpty;
  int get count => _items.fold(0, (sum, i) => sum + i.quantity);
  double get subtotal => _items.fold(0, (sum, i) => sum + i.total);

  void add(Product product, String size) {
    final newItem = CartItem(product: product, size: size);

    // Already in the cart: just increase the quantity.
    for (final item in _items) {
      if (item.sameLine(newItem)) {
        increment(item);
        return;
      }
    }
    _set([..._items, newItem]);
  }

  void increment(CartItem item) => _setQuantity(item, item.quantity + 1);

  void decrement(CartItem item) {
    if (item.quantity > 1) {
      _setQuantity(item, item.quantity - 1);
    } else {
      remove(item);
    }
  }

  void _setQuantity(CartItem item, int quantity) {
    final updated = _items.map((i) {
      if (i.sameLine(item)) return i.copyWith(quantity: quantity);
      return i;
    }).toList();
    _set(updated);
  }

  void remove(CartItem item) =>
      _set(_items.where((i) => !i.sameLine(item)).toList());

  void clear() => _set(const []);
}
