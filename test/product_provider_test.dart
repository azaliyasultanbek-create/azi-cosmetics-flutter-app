import 'package:azi_cosmetics/providers/product_provider.dart';
import 'package:azi_cosmetics/services/api_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  test('Loading -> Success', () async {
    final provider = ProductProvider(
      api: FakeApi(() async => [sampleProduct(1), sampleProduct(2)]),
    );
    expect(provider.status, LoadStatus.loading);

    await provider.fetchProducts();

    expect(provider.status, LoadStatus.success);
    expect(provider.products.length, 2);
  });

  test('Error shows a message and Retry recovers', () async {
    var offline = true;
    final provider = ProductProvider(
      api: FakeApi(() async {
        if (offline) throw const ApiException('No internet connection.');
        return [sampleProduct(1)];
      }),
    );

    await provider.fetchProducts();
    expect(provider.status, LoadStatus.error);
    expect(provider.errorMessage, 'No internet connection.');

    offline = false; // Wi-Fi is back, user taps "Retry"
    await provider.fetchProducts();
    expect(provider.status, LoadStatus.success);
    expect(provider.products.length, 1);
  });

  test('category filter', () async {
    final provider = ProductProvider(
      api: FakeApi(() async => [sampleProduct(1)]),
    );
    await provider.fetchProducts();

    provider.selectCategory('fragrances');
    expect(provider.visibleProducts, isEmpty);

    provider.selectCategory('skin-care');
    expect(provider.visibleProducts.length, 1);
  });

  test('search is debounced', () async {
    final provider = ProductProvider(
      api: FakeApi(
        () async => [
          sampleProduct(1, title: 'Rose Serum'),
          sampleProduct(2, title: 'Mint Cream'),
        ],
      ),
    );
    await provider.fetchProducts();

    provider.onSearchChanged('mint');
    // Nothing changes while the user is still typing...
    expect(provider.visibleProducts.length, 2);

    // ...the filter is applied after the debounce delay.
    await Future<void>.delayed(
      ProductProvider.searchDebounce + const Duration(milliseconds: 100),
    );
    expect(provider.visibleProducts.single.title, 'Mint Cream');
  });
}
