import 'package:azi_cosmetics/utils/deep_link_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DeepLinkParser.productId', () {
    test('full custom-scheme URL (iOS)', () {
      expect(DeepLinkParser.productId('narxoz://store/product/5'), 5);
    });

    test('path only (Android)', () {
      expect(DeepLinkParser.productId('/product/12'), 12);
    });

    test('ignores query string', () {
      expect(DeepLinkParser.productId('narxoz://store/product/7?ref=qr'), 7);
    });

    test('returns null for other routes', () {
      expect(DeepLinkParser.productId('/'), isNull);
      expect(DeepLinkParser.productId('/cart'), isNull);
      expect(DeepLinkParser.productId('narxoz://store'), isNull);
      expect(DeepLinkParser.productId('/product/abc'), isNull);
      expect(DeepLinkParser.productId(null), isNull);
    });
  });
}
