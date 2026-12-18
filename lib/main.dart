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

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: cartProvider),
        ChangeNotifierProvider.value(value: favoritesProvider),
        ChangeNotifierProvider.value(value: profileProvider),
        ChangeNotifierProvider(
          lazy: false,
          create: (context) {
            final provider = ProductProvider(api: ApiService());
            provider.fetchProducts();
            return provider;
          },
        ),
      ],
      child: const AziCosmeticsApp(),
    ),
  );
}
