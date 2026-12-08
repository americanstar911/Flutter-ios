import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/favorites_provider.dart';
import '../screens/detail_screen.dart';
import 'product_cover.dart';

/// Товары в ряд: 2 колонки на узком экране, 3 на широком.
class ProductGrid extends StatelessWidget {
  final List<Product> items;

  const ProductGrid({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    const spacing = 16.0;
    final favorites = context.watch<FavoritesProvider>();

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
                child: ProductCard(
                  product: p,
                  isBookmarked: favorites.isFavorite(p),
                  onTap: () => openDetail(context, p),
                  onBookmarkPressed: () =>
                      context.read<FavoritesProvider>().toggle(p),
                ),
              ),
          ],
        );
      },
    );
  }
}
