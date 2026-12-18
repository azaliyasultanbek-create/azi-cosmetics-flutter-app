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

class AppRouter {
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final name = settings.name ?? AppRoutes.home;

    final productId = DeepLinkParser.productId(name);
    if (productId != null) {
      final args = settings.arguments;
      return MaterialPageRoute(
        settings: settings,
        builder: (context) {
          if (args is Product) {
            return ProductDetailScreen(product: args);
          }
          return DeepLinkProductScreen(productId: productId);
        },
      );
    }

    if (name == AppRoutes.home) return page(settings, const HomeScreen());
    if (name == AppRoutes.cart) return page(settings, const CartScreen());
    if (name == AppRoutes.favorites) {
      return page(settings, const FavoritesScreen());
    }
    if (name == AppRoutes.settings) {
      return page(settings, const SettingsScreen());
    }
    return null;
  }

  static List<Route<dynamic>> onGenerateInitialRoutes(String initialRoute) {
    final home = page(
      const RouteSettings(name: AppRoutes.home),
      const HomeScreen(),
    );

    if (DeepLinkParser.productId(initialRoute) != null) {
      final product = onGenerateRoute(RouteSettings(name: initialRoute));
      if (product != null) return [home, product];
    }
    return [home];
  }

  static Route<dynamic> page(RouteSettings settings, Widget screen) {
    return MaterialPageRoute(
      settings: settings,
      builder: (context) => screen,
    );
  }
}
