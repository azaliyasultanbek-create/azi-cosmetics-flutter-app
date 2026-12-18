import 'package:azi_cosmetics/models/product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Product.fromJson', () {
    test('integer price does not crash (num -> double)', () {
      final product = Product.fromJson({'id': 1, 'title': 'Lipstick', 'price': 20});
      expect(product.price, 20.0);
      expect(product.price, isA<double>());
    });

    test('double price is kept', () {
      final product = Product.fromJson({'id': 2, 'title': 'Cream', 'price': 19.99});
      expect(product.price, 19.99);
    });

    test('optional fields fall back to safe defaults', () {
      final product = Product.fromJson({'id': 3, 'price': 5});
      expect(product.title, 'Unknown product');
      expect(product.images, isEmpty);
      expect(product.gallery, isEmpty);
      expect(product.rating, 0.0);
      expect(product.reviewCount, 0);
    });

    test('reviews list is converted to a count', () {
      final product = Product.fromJson({
        'id': 4,
        'price': 5,
        'reviews': [
          {'rating': 5},
          {'rating': 3},
        ],
      });
      expect(product.reviewCount, 2);
    });

    test('toJson -> fromJson keeps the data (disk cache round trip)', () {
      final original = Product.fromJson({
        'id': 5,
        'title': 'Perfume',
        'price': 49,
        'brand': 'AZI',
        'images': ['a.png', 'b.png'],
        'reviews': [
          {'rating': 4},
        ],
      });
      final restored = Product.fromJson(original.toJson());
      expect(restored.id, 5);
      expect(restored.price, 49.0);
      expect(restored.images, ['a.png', 'b.png']);
      expect(restored.reviewCount, 1);
    });

    test('missing price is a TypeError (caught by ApiService)', () {
      expect(() => Product.fromJson({'id': 6}), throwsA(isA<TypeError>()));
    });
  });
}
