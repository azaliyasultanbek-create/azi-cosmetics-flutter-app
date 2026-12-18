import 'dart:async';

import 'package:azi_cosmetics/app.dart';
import 'package:azi_cosmetics/models/product.dart';
import 'package:azi_cosmetics/providers/cart_provider.dart';
import 'package:azi_cosmetics/providers/favorites_provider.dart';
import 'package:azi_cosmetics/providers/product_provider.dart';
import 'package:azi_cosmetics/providers/profile_provider.dart';
import 'package:azi_cosmetics/providers/theme_provider.dart';
import 'package:azi_cosmetics/services/api_service.dart';
import 'package:azi_cosmetics/services/secure_storage_service.dart';
import 'package:azi_cosmetics/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

/// Builds the same provider tree as `main()`, but with a fake API.
Future<void> pumpApp(
  WidgetTester tester, {
  required ApiService api,
  Size size = const Size(390, 844),
  Map<String, Object> savedPrefs = const <String, Object>{},
}) async {
  SharedPreferences.setMockInitialValues(savedPrefs);
  final storage = (await tester.runAsync(StorageService.create))!;

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>.value(
          value: ThemeProvider(storage: storage, isDark: storage.loadDarkMode()),
        ),
        ChangeNotifierProvider<CartProvider>.value(
          value: CartProvider(storage: storage, initialItems: storage.loadCart()),
        ),
        ChangeNotifierProvider<FavoritesProvider>.value(
          value: FavoritesProvider(
            storage: storage,
            initialItems: storage.loadFavorites(),
          ),
        ),
        ChangeNotifierProvider<ProfileProvider>.value(
          value: ProfileProvider(
            storage: storage,
            secureStorage: SecureStorageService(),
            displayName: storage.loadUsername(),
            memberId: null,
          ),
        ),
        ChangeNotifierProvider<ProductProvider>(
          create: (_) => ProductProvider(api: api)..fetchProducts(),
        ),
      ],
      child: const AziCosmeticsApp(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  final products = <Product>[
    sampleProduct(1, title: 'Rose Serum'),
    sampleProduct(2, title: 'Mint Cream'),
    sampleProduct(3, title: 'A very long product name that must be cut'),
  ];

  testWidgets('Loading spinner -> Success feed', (tester) async {
    final completer = Completer<List<Product>>();
    await pumpApp(tester, api: FakeApi(() => completer.future));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(products);
    await tester.pump();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Rose Serum'), findsOneWidget);
  });

  testWidgets('Error state shows Retry and recovers', (tester) async {
    var offline = true;
    await pumpApp(
      tester,
      api: FakeApi(() async {
        if (offline) throw const ApiException('No internet connection.');
        return products;
      }),
    );

    expect(find.text('No internet connection.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    offline = false;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Retry'), findsNothing);
    expect(find.text('Rose Serum'), findsOneWidget);
  });

  testWidgets('Adding to cart updates the badge on the Home screen',
      (tester) async {
    await pumpApp(tester, api: FakeApi(() async => products));

    expect(find.text('1'), findsNothing);
    await tester.tap(find.byTooltip('Add to cart').first);
    await tester.pump();

    expect(find.text('1'), findsOneWidget); // AppBar cart badge
  });

  testWidgets('Saved dark theme is applied on the first frame', (tester) async {
    await pumpApp(
      tester,
      api: FakeApi(() async => products),
      savedPrefs: <String, Object>{StorageService.darkModeKey: true},
    );

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  for (final size in const [Size(320, 568), Size(768, 1024), Size(1280, 800)]) {
    testWidgets('No RenderFlex overflow at ${size.width.toInt()}x'
        '${size.height.toInt()}', (tester) async {
      await pumpApp(tester, api: FakeApi(() async => products), size: size);
      expect(tester.takeException(), isNull);

      // Home -> Detail
      await tester.tap(find.text('Rose Serum'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Details'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
