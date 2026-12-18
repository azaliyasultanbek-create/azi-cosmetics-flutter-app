import 'package:azi_cosmetics/models/product.dart';
import 'package:azi_cosmetics/services/api_service.dart';

/// Small product without images (so tests never touch the network).
Product sampleProduct(int id, {String title = 'Rose Serum', double? price}) {
  return Product(
    id: id,
    title: title,
    description: 'A very nice $title',
    category: 'skin-care',
    brand: 'AZI',
    price: price ?? 10.0 * id,
    discountPercentage: 5,
    rating: 4.5,
    stock: 12,
    reviewCount: 3,
    thumbnail: '',
    images: const <String>[],
  );
}

/// ApiService whose answer is decided by the test.
class FakeApi extends ApiService {
  FakeApi(this.handler);

  final Future<List<Product>> Function() handler;

  @override
  Future<List<Product>> fetchProducts() => handler();

  @override
  Future<Product> fetchProductById(int id) async => sampleProduct(id);
}
