import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/format.dart';
import '../widgets/product_card.dart';
import 'cart_screen.dart';

void openDetail(BuildContext context, Product product, String heroTag) {
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => DetailScreen(product: product, heroTag: heroTag),
    ),
  );
}

class DetailScreen extends StatefulWidget {
  final Product product;
  final String heroTag;

  const DetailScreen({super.key, required this.product, required this.heroTag});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  static const sizes = ['36', '37', '38', '39', '40', '41', '42', '43', '44'];
  String? size;

  void addToCart() {
    final product = widget.product;
    context.read<CartProvider>().add(product, size!);
    if (!context.read<SettingsProvider>().notifications) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        persist: false,
        content: Text('${product.name} (size $size) added'),
        action: SnackBarAction(
          label: 'CART',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const CartScreen()),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    const sectionTitle = TextStyle(fontSize: 14, fontWeight: FontWeight.w700);

    return Scaffold(
      appBar: AppBar(title: const Text('Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProductCover(product: product, heroTag: widget.heroTag),
                const SizedBox(height: 20),
                Text(
                  product.category,
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 2,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.star, size: 18),
                    const SizedBox(width: 4),
                    Text(product.rating.toStringAsFixed(1)),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  formatPrice(product.price),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final tag in product.tags) Chip(label: Text(tag)),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('ABOUT THIS PRODUCT', style: sectionTitle),
                const SizedBox(height: 12),
                Text(
                  product.description,
                  style: const TextStyle(fontSize: 14, height: 1.7),
                ),
                const SizedBox(height: 24),
                const Text('SELECT SIZE', style: sectionTitle),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in sizes)
                      ChoiceChip(
                        label: Text(s),
                        selected: size == s,
                        onSelected: (_) => setState(() => size = s),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back to list'),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: FilledButton.icon(
            onPressed: size == null ? null : addToCart,
            icon: const Icon(Icons.shopping_bag_outlined),
            label: Text(size == null ? 'Select a size' : 'Add to Cart'),
          ),
        ),
      ),
    );
  }
}
