import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

/// Favorite products, stored in full so they work offline.
/// Every change builds a new list, the old one is never mutated.
class FavoritesProvider extends ChangeNotifier {
  static const _key = 'favorites_json';

  final SharedPreferences _prefs;
  List<Product> _items = const [];

  FavoritesProvider(this._prefs) {
    try {
      final raw = _prefs.getString(_key);
      if (raw != null) {
        final list = jsonDecode(raw) as List<dynamic>;
        _items = List.unmodifiable(
          list.map((e) => Product.fromJson(e as Map<String, dynamic>)),
        );
      }
    } catch (_) {
      // Ignore corrupted saved data.
    }
  }

  List<Product> get items => _items;

  bool isFavorite(Product p) => _items.any((i) => i.id == p.id);

  void toggle(Product p) {
    if (isFavorite(p)) {
      _set(_items.where((i) => i.id != p.id).toList());
    } else {
      _set([..._items, p]);
    }
  }

  void clear() => _set(const []);

  void _set(List<Product> items) {
    _items = List.unmodifiable(items);
    notifyListeners();
    _prefs.setString(_key, jsonEncode(_items.map((p) => p.toJson()).toList()));
  }
}
