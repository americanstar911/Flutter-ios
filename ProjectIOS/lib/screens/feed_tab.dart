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
  static const categories = ['TABI', 'REPLICA', 'FUTURE'];
  String selected = 'TABI';

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductsProvider>();

    // 3 states: loading -> success, or error with Retry.
    if (products.status == LoadStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (products.status == LoadStatus.error) {
      return _ErrorView(
        message: products.error,
        onRetry: () => context.read<ProductsProvider>().load(),
      );
    }
    return _buildFeed(context, products);
  }

  Widget _buildFeed(BuildContext context, ProductsProvider products) {
    final items = products.items.where((p) => p.category == selected).toList();

    return RefreshIndicator(
      onRefresh: () =>
          context.read<ProductsProvider>().load(showSpinner: false),
      child: ListView(
        // Lets pull-to-refresh work even with few items.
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
