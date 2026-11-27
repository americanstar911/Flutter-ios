import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/product.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartState()) {
    on<AddProductEvent>(_onAdd);
    on<RemoveProductEvent>(_onRemove);
    on<ClearCartEvent>(_onClear);
  }

  // We never change the old list, we make a new one and emit it.
  void _onAdd(AddProductEvent event, Emitter<CartState> emit) {
    final newItems = List<Product>.from(state.items);
    newItems.add(event.product);
    emit(CartState(items: newItems));
  }

  // Removes only one product with this id.
  void _onRemove(RemoveProductEvent event, Emitter<CartState> emit) {
    final newItems = List<Product>.from(state.items);
    final index = newItems.indexWhere((item) => item.id == event.productId);

    if (index != -1) {
      newItems.removeAt(index);
    }

    emit(CartState(items: newItems));
  }

  void _onClear(ClearCartEvent event, Emitter<CartState> emit) {
    emit(const CartState());
  }
}
