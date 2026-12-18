import 'package:azi_cosmetics/providers/cart_provider.dart';
import 'package:azi_cosmetics/providers/favorites_provider.dart';
import 'package:azi_cosmetics/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

void main() {
  late StorageService storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    storage = await StorageService.create();
  });

  group('CartProvider', () {
    test('add / decrease / remove update itemCount and total', () {
      final cart = CartProvider(storage: storage);
      final serum = sampleProduct(1, price: 10);
      final cream = sampleProduct(2, title: 'Cream', price: 5.5);

      cart.add(serum);
      cart.add(serum);
      cart.add(cream);
      expect(cart.itemCount, 3);
      expect(cart.totalPrice, 25.5);
      expect(cart.quantityOf(1), 2);

      cart.decrease(serum);
      expect(cart.quantityOf(1), 1);

      cart.decrease(serum); // quantity 1 -> removed
      expect(cart.quantityOf(1), 0);

      cart.remove(cream);
      expect(cart.isEmpty, isTrue);
    });

    test('notifies listeners on every change', () {
      final cart = CartProvider(storage: storage);
      var calls = 0;
      cart.addListener(() => calls++);

      cart.add(sampleProduct(1));
      cart.add(sampleProduct(1));
      cart.clear();
      expect(calls, 3);
    });

    test('cart survives an app restart (saved with jsonEncode)', () async {
      final cart = CartProvider(storage: storage);
      cart.add(sampleProduct(1, price: 10));
      cart.add(sampleProduct(1, price: 10));
      cart.add(sampleProduct(2, title: 'Cream', price: 5));
      await Future<void>.delayed(Duration.zero);

      // "Kill & restart": a brand-new provider reads the same disk data.
      final restarted = CartProvider(
        storage: storage,
        initialItems: storage.loadCart(),
      );
      expect(restarted.itemCount, 3);
      expect(restarted.quantityOf(1), 2);
      expect(restarted.totalPrice, 25.0);
    });

    test('corrupted cache does not crash, cart is just empty', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        StorageService.cartKey: '{this is not json',
      });
      final broken = await StorageService.create();
      expect(broken.loadCart(), isEmpty);
    });
  });

  group('FavoritesProvider', () {
    test('toggle adds, removes and persists', () async {
      final favorites = FavoritesProvider(storage: storage);
      final serum = sampleProduct(1);

      favorites.toggle(serum);
      expect(favorites.isFavorite(1), isTrue);
      expect(favorites.count, 1);
      await Future<void>.delayed(Duration.zero);
      expect(storage.loadFavorites().single.id, 1);

      favorites.toggle(serum);
      expect(favorites.isFavorite(1), isFalse);
      await Future<void>.delayed(Duration.zero);
      expect(storage.loadFavorites(), isEmpty);
    });
  });
}
