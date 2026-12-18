import 'package:flutter/material.dart';

/// Tag shared by the list card and the detail carousel (Hero animation).
String productHeroTag(int productId) => 'product_image_$productId';

/// Network image with a neutral placeholder for loading / broken URLs.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.url,
    this.fit = BoxFit.contain,
  });

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.spa_outlined,
          color: Theme.of(context).colorScheme.outline,
        ),
      ),
    );

    if (url.isEmpty) return placeholder;

    return Image.network(
      url,
      fit: fit,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : placeholder,
      errorBuilder: (context, error, stackTrace) => placeholder,
    );
  }
}
