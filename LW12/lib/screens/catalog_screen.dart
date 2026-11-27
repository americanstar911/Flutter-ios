import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/cart_bloc.dart';
import '../bloc/cart_event.dart';
import '../bloc/cart_state.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../data/products.dart';
import 'cart_screen.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Take the username from the AuthSuccess state.
    final authState = context.read<AuthCubit>().state;
    String username = 'guest';
    if (authState is AuthSuccess) {
      username = authState.username;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Hello, $username'),
        actions: [
          // BlocBuilder rebuilds only the cart icon when the cart changes.
          BlocBuilder<CartBloc, CartState>(
            builder: (context, state) {
              return IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CartScreen()),
                  );
                },
                icon: Badge(
                  label: Text('${state.count}'),
                  isLabelVisible: state.count > 0,
                  child: const Icon(Icons.shopping_cart),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView.builder(
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text(product.name),
              subtitle: Text('${product.price} KZT'),
              trailing: ElevatedButton(
                onPressed: () {
                  context.read<CartBloc>().add(AddProductEvent(product));
                },
                child: const Text('Add'),
              ),
            ),
          );
        },
      ),
    );
  }
}
