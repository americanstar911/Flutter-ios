import 'package:flutter/material.dart';

import '../models/product.dart';
import 'product_card.dart';

/// Товары в ряд: 2 колонки на узком экране, 3 на широком.
class ProductGrid extends StatelessWidget {
  final List<Product> items;

  /// Префикс для тегов Hero: 'feed' или 'favorites'.
  final String heroPrefix;

  const ProductGrid({super.key, required this.items, required this.heroPrefix});

  @override
  Widget build(BuildContext context) {
    const spacing = 16.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width < 600 ? 2 : 3;
        final cardWidth = (width - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final p in items)
              SizedBox(
                width: cardWidth,
                child: ProductCard(product: p, heroTag: '$heroPrefix-${p.id}'),
              ),
          ],
        );
      },
    );
  }
}
