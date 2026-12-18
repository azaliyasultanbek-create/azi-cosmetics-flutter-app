import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/product_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/theme_provider.dart';
import 'services/api_service.dart';
import 'services/secure_storage_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1) Read everything saved on disk BEFORE the first frame, so after
  //    "Kill App & Restart" the theme, cart and favorites are already there
  //    (no white flash, no empty cart for a moment).
  final storage = await StorageService.create();
  final secureStorage = SecureStorageService();
  final memberId = await secureStorage.readMemberId();

  final themeProvider = ThemeProvider(
    storage: storage,
    isDark: storage.loadDarkMode(),
  );
  final cartProvider = CartProvider(
    storage: storage,
    initialItems: storage.loadCart(),
  );
  final favoritesProvider = FavoritesProvider(
    storage: storage,
    initialItems: storage.loadFavorites(),
  );
  final profileProvider = ProfileProvider(
    storage: storage,
    secureStorage: secureStorage,
    displayName: storage.loadUsername(),
    memberId: memberId,
  );

  // 2) Start the app with the already-restored state.
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider<CartProvider>.value(value: cartProvider),
        ChangeNotifierProvider<FavoritesProvider>.value(
          value: favoritesProvider,
        ),
        ChangeNotifierProvider<ProfileProvider>.value(value: profileProvider),
        ChangeNotifierProvider<ProductProvider>(
          lazy: false,
          create: (_) =>
              ProductProvider(api: ApiService())..fetchProducts(),
        ),
      ],
      child: const AziCosmeticsApp(),
    ),
  );
}
