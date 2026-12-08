import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/favorites_provider.dart';
import '../screens/detail_screen.dart';
import '../utils/format.dart';
import 'product_image.dart';

class ProductCard extends StatelessWidget {
  final Product product;

  /// Уникальный тег Hero. Один товар может быть сразу в ленте и в избранном,
  /// а два Hero с одинаковым тегом на одном экране роняют приложение.
  final String heroTag;

  const ProductCard({super.key, required this.product, required this.heroTag});

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.watch<FavoritesProvider>().isFavorite(product);

    return Card(
      child: InkWell(
        onTap: () => openDetail(context, product, heroTag),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Тот же tag на экране деталей: картинка "перелетает"
                  Hero(
                    tag: heroTag,
                    child: ProductImage(url: product.thumbnail),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: IconButton(
                      tooltip: isFavorite ? 'Remove bookmark' : 'Bookmark',
                      onPressed: () =>
                          context.read<FavoritesProvider>().toggle(product),
                      icon: Icon(
                        isFavorite ? Icons.bookmark : Icons.bookmark_border,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title.toUpperCase(),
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
                      const Icon(Icons.star, size: 14),
                      const SizedBox(width: 2),
                      Text(
                        product.rating.toStringAsFixed(1),
                        style: const TextStyle(fontSize: 12),
                      ),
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
