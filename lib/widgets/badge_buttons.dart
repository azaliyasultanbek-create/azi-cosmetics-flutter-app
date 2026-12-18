import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../routes/app_routes.dart';

/// AppBar icon with a numeric badge.
class _BadgeIconButton extends StatelessWidget {
  const _BadgeIconButton({
    required this.icon,
    required this.count,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final int count;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: Icon(icon),
      ),
    );
  }
}

/// Cart badge. `select` rebuilds ONLY this button when the item count changes,
/// so adding a product on the Detail screen updates the Home badge instantly.
class CartBadgeButton extends StatelessWidget {
  const CartBadgeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select<CartProvider, int>((cart) => cart.itemCount);
    return _BadgeIconButton(
      icon: Icons.shopping_bag_outlined,
      count: count,
      tooltip: 'Cart',
      onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
    );
  }
}

class FavoritesBadgeButton extends StatelessWidget {
  const FavoritesBadgeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select<FavoritesProvider, int>((f) => f.count);
    return _BadgeIconButton(
      icon: Icons.favorite_border,
      count: count,
      tooltip: 'Favorites',
      onPressed: () => Navigator.pushNamed(context, AppRoutes.favorites),
    );
  }
}
