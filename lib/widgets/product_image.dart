import 'package:flutter/material.dart';

String productHeroTag(int productId) {
  return 'product_image_$productId';
}

class ProductImage extends StatelessWidget {
  final String url;

  const ProductImage({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final placeholder = Container(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(Icons.spa_outlined, color: colors.outline),
      ),
    );

    if (url.isEmpty) return placeholder;

    return Image.network(
      url,
      fit: BoxFit.contain,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return placeholder;
      },
      errorBuilder: (context, error, stackTrace) => placeholder,
    );
  }
}
