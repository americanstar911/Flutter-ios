import 'dart:async';

import 'package:flutter/material.dart';

import 'product.dart';
import 'product_detail_screen.dart';
import 'product_image.dart';
import 'product_service.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ProductService service = ProductService();

  bool isLoading = true;
  String? errorMessage;
  List<Product> products = [];

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final result = await service.fetchProducts();

      if (!mounted) return;
      setState(() {
        products = result;
        errorMessage = null;
        isLoading = false;
      });
    } on ApiException catch (e) {
      showError(e.message);
    } on TimeoutException {
      showError('Connection timed out. Please try again.');
    } catch (_) {
      showError('No connection. Please check your internet and try again.');
    }
  }

  void showError(String message) {
    if (!mounted) return;
    setState(() {
      errorMessage = message;
      isLoading = false;
    });
  }

  Widget buildLoading() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 64),
            const SizedBox(height: 16),
            Text(errorMessage ?? 'Error', textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => loadProducts(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry Connection'),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildList() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: RefreshIndicator(
          onRefresh: () => loadProducts(showSpinner: false),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: products.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final product = products[index];

              return ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: Hero(
                  tag: 'product_image_${product.id}',
                  child: ProductImage(
                    url: product.imageUrl,
                    width: 56,
                    height: 56,
                  ),
                ),
                title: Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Row(
                  children: [
                    const Icon(Icons.star, size: 14),
                    const SizedBox(width: 4),
                    Text('${product.rating}'),
                    const SizedBox(width: 12),
                    Text('\$${product.price.toStringAsFixed(2)}'),
                  ],
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => ProductDetailScreen(product: product),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget body;

    if (isLoading) {
      body = buildLoading();
    } else if (errorMessage != null) {
      body = buildError();
    } else {
      body = buildList();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Product Explorer')),
      body: body,
    );
  }
}
