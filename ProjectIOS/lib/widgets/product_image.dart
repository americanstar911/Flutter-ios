import 'package:flutter/material.dart';

/// Картинка из сети с заглушками на время загрузки и при ошибке.
class ProductImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;

  const ProductImage({super.key, required this.url, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: Theme.of(context).colorScheme.outlineVariant,
      child: SizedBox(width: width, height: height),
    );

    return Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.contain,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : placeholder,
      errorBuilder: (context, error, stackTrace) => Stack(
        alignment: Alignment.center,
        children: [placeholder, const Icon(Icons.image_not_supported_outlined)],
      ),
    );
  }
}
