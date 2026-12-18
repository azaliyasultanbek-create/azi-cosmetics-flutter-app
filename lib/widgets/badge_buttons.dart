import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../routes/app_routes.dart';

class CartBadgeButton extends StatelessWidget {
  const CartBadgeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CartProvider>().itemCount;

    return IconButton(
      tooltip: 'Cart',
      onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.shopping_bag_outlined),
      ),
    );
  }
}

class FavoritesBadgeButton extends StatelessWidget {
  const FavoritesBadgeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<FavoritesProvider>().count;

    return IconButton(
      tooltip: 'Favorites',
      onPressed: () => Navigator.pushNamed(context, AppRoutes.favorites),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.favorite_border),
      ),
    );
  }
}
