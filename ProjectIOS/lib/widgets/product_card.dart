import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/favorites_provider.dart';
import '../screens/detail_screen.dart';
import '../utils/format.dart';
import 'product_image.dart';

/// 2:3 product photo with a bookmark button.
class ProductCover extends StatelessWidget {
  final Product product;
  final String heroTag;

  const ProductCover({super.key, required this.product, required this.heroTag});

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.watch<FavoritesProvider>().isFavorite(product);

    return AspectRatio(
      aspectRatio: 2 / 3,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // The same tag on the detail screen animates the photo.
          Hero(
            tag: heroTag,
            child: ProductImage(product: product),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: IconButton(
              tooltip: isFavorite ? 'Remove bookmark' : 'Bookmark product',
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
              ),
              onPressed: () =>
                  context.read<FavoritesProvider>().toggle(product),
              icon: Icon(isFavorite ? Icons.bookmark : Icons.bookmark_border),
            ),
          ),
        ],
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;

  /// Must be unique: the same product can be in Feed and Favorites.
  final String heroTag;

  const ProductCard({super.key, required this.product, required this.heroTag});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => openDetail(context, product, heroTag),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProductCover(product: product, heroTag: heroTag),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name.toUpperCase(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          formatPrice(product.price),
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      const Icon(Icons.arrow_forward, size: 16),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
