import 'package:flutter/foundation.dart';

import '../models/product.dart';

class FavoritesProvider extends ChangeNotifier {
  final List<Product> _items = [];

  List<Product> get items => List.unmodifiable(_items);

  bool isFavorite(Product p) => _items.any((i) => i.id == p.id);

  void toggle(Product p) {
    if (isFavorite(p)) {
      _items.removeWhere((i) => i.id == p.id);
    } else {
      _items.add(p);
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
