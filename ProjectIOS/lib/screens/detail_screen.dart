import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/format.dart';
import '../widgets/product_image.dart';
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

  final pageController = PageController();
  int page = 0;
  String? size;

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  void addToCart() {
    final product = widget.product;
    context.read<CartProvider>().add(product, size!);
    if (!context.read<SettingsProvider>().notifications) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          persist: false,
          content: Text('${product.title} (size $size) added'),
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
    final isFavorite = context.watch<FavoritesProvider>().isFavorite(product);
    final muted = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Details'),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Remove bookmark' : 'Bookmark',
            onPressed: () => context.read<FavoritesProvider>().toggle(product),
            icon: Icon(isFavorite ? Icons.bookmark : Icons.bookmark_border),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            children: [
              _carousel(product),
              const SizedBox(height: 12),
              _dots(product.gallery.length),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${product.categoryLabel}  ·  ${product.brand}',
                      style: muted.copyWith(fontSize: 12, letterSpacing: 2),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      product.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 18),
                        const SizedBox(width: 4),
                        Text(product.rating.toStringAsFixed(1)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      formatPrice(product.price),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tag in product.tags) Chip(label: Text(tag)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'ABOUT THIS PRODUCT',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.description,
                      style: const TextStyle(height: 1.6),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'SELECT SIZE',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            onPressed: size == null ? null : addToCart,
            icon: const Icon(Icons.shopping_bag_outlined),
            label: Text(size == null ? 'Select a size' : 'Add to Cart'),
          ),
        ),
      ),
    );
  }

  /// Карусель фото (PageView). Первая картинка — Hero с карточки ленты.
  Widget _carousel(Product product) {
    final images = product.gallery;

    return SizedBox(
      height: 320,
      child: Stack(
        children: [
          PageView.builder(
            controller: pageController,
            itemCount: images.length,
            onPageChanged: (i) => setState(() => page = i),
            itemBuilder: (context, i) {
              final image = ProductImage(url: images[i]);
              return i == 0 ? Hero(tag: widget.heroTag, child: image) : image;
            },
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              color: Colors.black54,
              child: Text(
                '${page + 1} / ${images.length}',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dots(int count) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == page ? 20 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == page ? colors.onSurface : colors.outline,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
