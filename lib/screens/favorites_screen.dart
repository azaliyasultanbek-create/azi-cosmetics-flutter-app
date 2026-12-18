import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/favorite_tile.dart';
import '../widgets/state_views.dart';

/// Screen D - bookmarked products (restored from disk after a restart).
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>().items;

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: favorites.isEmpty
          ? const EmptyView(
              icon: Icons.favorite_border,
              message: 'No favorites yet.\nTap the heart on any product.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final product = favorites[index];
                return FavoriteTile(
                  product: product,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.product(product.id),
                    arguments: product,
                  ),
                );
              },
            ),
    );
  }
}
