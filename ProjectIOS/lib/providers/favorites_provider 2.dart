import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

/// Избранное. Хранит товары целиком, чтобы показывать их даже без сети.
class FavoritesProvider extends ChangeNotifier {
  static const _key = 'favorites_json';

  final SharedPreferences _prefs;
  final List<Product> _items = [];

  FavoritesProvider(this._prefs) {
    try {
      final raw = _prefs.getString(_key);
      if (raw != null) {
        final list = jsonDecode(raw) as List<dynamic>;
        _items.addAll(
          list.map((e) => Product.fromJson(e as Map<String, dynamic>)),
        );
      }
    } catch (_) {
      // повреждённые данные игнорируем
    }
  }

  List<Product> get items => List.unmodifiable(_items);

  bool isFavorite(Product p) => _items.any((i) => i.id == p.id);

  void toggle(Product p) {
    if (isFavorite(p)) {
      _items.removeWhere((i) => i.id == p.id);
    } else {
      _items.add(p);
    }
    _changed();
  }

  void clear() {
    _items.clear();
    _changed();
  }

  void _changed() {
    notifyListeners();
    _prefs.setString(_key, jsonEncode(_items.map((p) => p.toJson()).toList()));
  }
}
