import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/products_provider.dart';
import '../widgets/product_grid.dart';

class FeedTab extends StatefulWidget {
  const FeedTab({super.key});

  @override
  State<FeedTab> createState() => _FeedTabState();
}

class _FeedTabState extends State<FeedTab> {
  static const categories = ['ALL', 'MEN', 'WOMEN'];
  String selected = 'ALL';

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductsProvider>();

    // 3 состояния: Loading -> Success / Error с кнопкой Retry
    return switch (products.status) {
      LoadStatus.loading => const Center(child: CircularProgressIndicator()),
      LoadStatus.error => _ErrorView(
        message: products.error,
        onRetry: () => context.read<ProductsProvider>().load(),
      ),
      LoadStatus.success => _buildFeed(context, products),
    };
  }

  Widget _buildFeed(BuildContext context, ProductsProvider products) {
    final items = products.items
        .where((p) => selected == 'ALL' || p.categoryLabel == selected)
        .toList();

    return RefreshIndicator(
      onRefresh: () =>
          context.read<ProductsProvider>().load(showSpinner: false),
      child: ListView(
        // список тянется даже если товаров мало — иначе refresh не сработает
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final c in categories)
                        ChoiceChip(
                          label: Text(c),
                          selected: selected == c,
                          onSelected: (_) => setState(() => selected = c),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ProductGrid(items: items, heroPrefix: 'feed'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 64),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
