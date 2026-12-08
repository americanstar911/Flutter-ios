import 'product.dart';

class CartItem {
  final Product product;
  final String size;
  int quantity;

  CartItem({required this.product, required this.size, this.quantity = 1});

  double get total => product.price * quantity;

  Map<String, dynamic> toJson() => {
    'product': product.toJson(),
    'size': size,
    'quantity': quantity,
  };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    product: Product.fromJson(json['product'] as Map<String, dynamic>),
    size: json['size'] as String,
    quantity: (json['quantity'] as num).toInt(),
  );
}
