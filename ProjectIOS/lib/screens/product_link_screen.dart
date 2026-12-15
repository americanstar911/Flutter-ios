import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/products_provider.dart';
import 'detail_screen.dart';

/// Opened by a deep link: `narxoz://store/product/ID`
/// Finds the product in the catalog and shows the normal Detail screen.
class ProductLinkScreen extends StatelessWidget {
  final String productId;

  const ProductLinkScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductsProvider>();

    // The catalog may still be loading when the app is opened by a link.
    if (products.status == LoadStatus.loading) {
      return _message(context, const CircularProgressIndicator());
    }
    if (products.status == LoadStatus.error) {
      return _message(
        context,
        Text(products.error, textAlign: TextAlign.center),
      );
    }

    Product? found;
    for (final p in products.items) {
      if (p.id == productId) found = p;
    }

    if (found == null) {
      return _message(context, const Text('Product not found.'));
    }
    return DetailScreen(product: found, heroTag: 'link-${found.id}');
  }

  Widget _message(BuildContext context, Widget child) {
    return Scaffold(
      appBar: AppBar(title: const Text('Details')),
      body: Center(
        child: Padding(padding: const EdgeInsets.all(24), child: child),
      ),
    );
  }
}
