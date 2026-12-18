import 'package:flutter/material.dart';

import '../models/product.dart';
import '../screens/cart_screen.dart';
import '../screens/deep_link_product_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/home_screen.dart';
import '../screens/product_detail_screen.dart';
import '../screens/settings_screen.dart';
import '../utils/deep_link_parser.dart';
import 'app_routes.dart';

/// Navigator 1.0 named-route table.
class AppRouter {
  const AppRouter._();

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final name = settings.name ?? AppRoutes.home;

    // `/product/<id>` from the app, or `narxoz://store/product/<id>` link.
    final productId = DeepLinkParser.productId(name);
    if (productId != null) {
      final args = settings.arguments;
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => args is Product
            ? ProductDetailScreen(product: args)
            : DeepLinkProductScreen(productId: productId),
      );
    }

    switch (name) {
      case AppRoutes.home:
        return _page(settings, const HomeScreen());
      case AppRoutes.cart:
        return _page(settings, const CartScreen());
      case AppRoutes.favorites:
        return _page(settings, const FavoritesScreen());
      case AppRoutes.settings:
        return _page(settings, const SettingsScreen());
    }
    return null;
  }

  /// Cold start from a deep link: build Home first, then the product on top,
  /// so the Back button always leads to the catalog (Android and iOS alike).
  static List<Route<dynamic>> onGenerateInitialRoutes(String initialRoute) {
    final home = _page(const RouteSettings(name: AppRoutes.home), const HomeScreen());
    if (DeepLinkParser.productId(initialRoute) == null) return [home];

    final product = onGenerateRoute(RouteSettings(name: initialRoute));
    return [home, if (product != null) product];
  }

  static Route<void> _page(RouteSettings settings, Widget page) =>
      MaterialPageRoute<void>(settings: settings, builder: (_) => page);
}
