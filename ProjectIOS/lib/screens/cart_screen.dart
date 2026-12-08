import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../models/delivery.dart';
import '../providers/cart_provider.dart';
import '../utils/format.dart';
import '../widgets/product_image.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: Builder(
        builder: (context) {
          final cart = context.watch<CartProvider>();
          if (cart.isEmpty) {
            return const Center(child: Text('Your cart is empty.'));
          }

          final remaining = freeDeliveryFrom - cart.subtotal;

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.items.length,
                  separatorBuilder: (_, _) => const Divider(height: 24),
                  itemBuilder: (context, i) => _CartRow(item: cart.items[i]),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        remaining > 0
                            ? 'Add ${formatPrice(remaining)} more for free courier delivery'
                            : 'Free courier delivery unlocked',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: math.min(1.0, cart.subtotal / freeDeliveryFrom),
                        minHeight: 4,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Subtotal'),
                          Text(
                            formatPrice(cart.subtotal),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const CheckoutScreen(),
                            ),
                          ),
                          icon: const Icon(Icons.local_shipping_outlined),
                          label: const Text('Continue to delivery'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CartRow extends StatelessWidget {
  final CartItem item;

  const _CartRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProductImage(url: item.product.thumbnail, width: 64, height: 64),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.product.title.toUpperCase(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text('Size ${item.size}', style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 4),
              Text(formatPrice(item.total)),
              const SizedBox(height: 4),
              Row(
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Decrease',
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () => cart.decrement(item),
                  ),
                  Text('${item.quantity}'),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Increase',
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => cart.increment(item),
                  ),
                ],
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Remove',
          icon: const Icon(Icons.close),
          onPressed: () => cart.remove(item),
        ),
      ],
    );
  }
}
