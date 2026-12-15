import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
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

  // Search with debounce: filter only after the user stops typing.
  static const searchDelay = Duration(milliseconds: 400);
  final searchController = TextEditingController();
  Timer? searchTimer;
  String query = '';

  void onSearchChanged(String text) {
    // Every new letter cancels the old timer and starts a new one.
    searchTimer?.cancel();
    searchTimer = Timer(searchDelay, () {
      setState(() => query = text.trim().toLowerCase());
    });
  }

  void clearSearch() {
    searchTimer?.cancel();
    searchController.clear();
    setState(() => query = '');
  }

  @override
  void dispose() {
    searchTimer?.cancel();
    searchController.dispose();
    super.dispose();
  }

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
    // With a search query: search all collections by name.
    // Without one: show the selected collection.
    final List<Product> items;
    if (query.isEmpty) {
      items = products.items.where((p) => p.category == selected).toList();
    } else {
      items = products.items
          .where((p) => p.name.toLowerCase().contains(query))
          .toList();
    }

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
                  TextField(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Search shoes',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close),
                        onPressed: clearSearch,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Collections are hidden while searching.
                  if (query.isEmpty)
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
                  if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 32),
                      child: Center(child: Text('No shoes found.')),
                    ),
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
