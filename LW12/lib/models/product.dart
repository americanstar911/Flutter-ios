import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final String id;
  final String name;
  final int price;

  const Product({required this.id, required this.name, required this.price});

  @override
  List<Object?> get props => [id, name, price];
}
