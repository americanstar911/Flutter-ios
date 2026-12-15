import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/order.dart';

/// Loyalty level: reached after [points] lifetime points.
class Level {
  final String name;
  final int points;

  const Level(this.name, this.points);
}

/// Order history and loyalty points, saved as JSON.
class OrdersProvider extends ChangeNotifier {
  static const levels = [
    Level('Bronze', 0),
    Level('Silver', 100),
    Level('Gold', 300),
  ];

  final SharedPreferences _prefs;
  List<Order> _orders = const [];
  int _points = 0;
  int _lifetime = 0;

  OrdersProvider(this._prefs) {
    _points = _prefs.getInt('loyalty_points') ?? 0;
    _lifetime = _prefs.getInt('loyalty_lifetime') ?? 0;
    try {
      final raw = _prefs.getString('orders_json');
      if (raw != null) {
        final list = jsonDecode(raw) as List<dynamic>;
        _orders = List.unmodifiable(
          list.map((e) => Order.fromJson(e as Map<String, dynamic>)),
        );
      }
    } catch (_) {
      // Ignore corrupted saved data.
    }
  }

  List<Order> get orders => _orders;
  int get points => _points;

  int get _levelIndex {
    var index = 0;
    for (var i = 0; i < levels.length; i++) {
      if (_lifetime >= levels[i].points) index = i;
    }
    return index;
  }

  String get levelName => levels[_levelIndex].name;
  bool get isMaxLevel => _levelIndex == levels.length - 1;
  String get nextLevelName => levels[_levelIndex + 1].name;
  int get pointsToNext => levels[_levelIndex + 1].points - _lifetime;

  double get progress {
    if (isMaxLevel) return 1;
    final start = levels[_levelIndex].points;
    final end = levels[_levelIndex + 1].points;
    return (_lifetime - start) / (end - start);
  }

  Future<Order> place({
    required List<OrderLine> lines,
    required String delivery,
    required int deliveryPrice,
    required int pointsUsed,
    required double subtotal,
    required String address,
    required String contact,
    required bool isPickup,
    required DateTime eta,
  }) async {
    final total = subtotal + deliveryPrice - pointsUsed;
    final earned = (total * 0.05).floor();

    final order = Order(
      id: '#${1000 + _orders.length + 1}',
      date: DateTime.now(),
      lines: lines,
      delivery: delivery,
      deliveryPrice: deliveryPrice,
      discount: pointsUsed,
      total: total,
      pointsEarned: earned,
      address: address,
      contact: contact,
      isPickup: isPickup,
      eta: eta,
    );

    // New list with the new order first; the old list is not mutated.
    _orders = List.unmodifiable([order, ..._orders]);
    _points = _points - pointsUsed + earned;
    _lifetime += earned;
    notifyListeners();

    await _prefs.setInt('loyalty_points', _points);
    await _prefs.setInt('loyalty_lifetime', _lifetime);
    await _prefs.setString(
      'orders_json',
      jsonEncode(_orders.map((o) => o.toJson()).toList()),
    );

    return order;
  }
}
