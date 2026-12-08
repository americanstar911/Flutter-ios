import 'package:flutter/material.dart';

import '../models/product.dart';

/// Фото товара из assets. Если файла нет — серая заглушка с иконкой.
class ProductImage extends StatelessWidget {
  final Product product;
  final double? width;
  final double? height;

  const ProductImage({
    super.key,
    required this.product,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      product.imagePath,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        width: width,
        height: height,
        color: Theme.of(context).colorScheme.outlineVariant,
        alignment: Alignment.center,
        child: const Icon(Icons.image_not_supported_outlined),
      ),
    );
  }
}
