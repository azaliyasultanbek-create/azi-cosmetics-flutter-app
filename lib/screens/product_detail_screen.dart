import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../utils/formatters.dart';
import '../widgets/badge_buttons.dart';
import '../widgets/image_carousel.dart';
import '../widgets/product_image.dart';

/// Screen B - product details: Hero + PageView carousel, add to cart, favorite.
/// Anything changed here is instantly visible on the Home badges.
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    // select in build -> rebuild only when THIS product's values change.
    final quantity = context.select<CartProvider, int>(
      (cart) => cart.quantityOf(product.id),
    );
    final isFavorite = context.select<FavoritesProvider, bool>(
      (favorites) => favorites.isFavorite(product.id),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Details'),
        actions: const [CartBadgeButton()],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 720;
          final gallery = ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ImageCarousel(
              images: product.gallery,
              heroTag: productHeroTag(product.id),
            ),
          );
          final info = _ProductInfo(product: product);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Center(child: gallery)),
                      const SizedBox(width: 24),
                      Expanded(child: info),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(child: gallery),
                      const SizedBox(height: 16),
                      info,
                    ],
                  ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              IconButton.outlined(
                tooltip: 'Favorite',
                // click handler -> context.read (no subscription needed)
                onPressed: () =>
                    context.read<FavoritesProvider>().toggle(product),
                icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    context.read<CartProvider>().add(product);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text('Added to cart'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                  },
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text(
                    quantity == 0 ? 'Add to cart' : 'Add more ($quantity)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductInfo extends StatelessWidget {
  const _ProductInfo({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            prettyCategory(product.category).toUpperCase(),
            style: TextStyle(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          product.brand,
          style: theme.textTheme.titleSmall?.copyWith(color: scheme.outline),
        ),
        Text(
          product.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              formatPrice(product.price),
              style: theme.textTheme.headlineSmall?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (product.discountPercentage > 0)
              Text(
                '-${product.discountPercentage.toStringAsFixed(0)}% off',
                style: TextStyle(
                  color: scheme.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star, color: Colors.amber),
                const SizedBox(width: 4),
                Text('${product.rating.toStringAsFixed(1)} '
                    '(${product.reviewCount} reviews)'),
              ],
            ),
            Text(
              product.stock > 0 ? 'In stock: ${product.stock}' : 'Out of stock',
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Description',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(product.description, style: const TextStyle(height: 1.5)),
      ],
    );
  }
}
