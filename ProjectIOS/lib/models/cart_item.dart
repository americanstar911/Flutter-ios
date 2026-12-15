import 'product.dart';

class CartItem {
  final Product product;
  final String size;
  final int quantity;

  CartItem({required this.product, required this.size, this.quantity = 1});

  double get total => product.price * quantity;

  /// Returns a new item instead of changing this one.
  CartItem copyWith({int? quantity}) => CartItem(
    product: product,
    size: size,
    quantity: quantity ?? this.quantity,
  );

  /// Same product and size, so it is the same cart line.
  bool sameLine(CartItem other) =>
      product.id == other.product.id && size == other.size;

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
