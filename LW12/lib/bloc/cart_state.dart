import 'package:equatable/equatable.dart';

import '../models/product.dart';

class CartState extends Equatable {
  final List<Product> items;

  const CartState({this.items = const []});

  // Number of products in the cart (used for the badge).
  int get count => items.length;

  int get totalPrice {
    int total = 0;
    for (final item in items) {
      total += item.price;
    }
    return total;
  }

  @override
  List<Object?> get props => [items];
}
