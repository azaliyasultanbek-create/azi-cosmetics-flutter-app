/// Product model for the AZI Cosmetics catalog (DummyJSON REST API).
///
/// The class is immutable (all fields are `final`) so that providers can safely
/// share instances between screens.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.brand,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.reviewCount,
    required this.thumbnail,
    required this.images,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final String brand;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final int reviewCount;
  final String thumbnail;
  final List<String> images;

  /// Images shown in the PageView carousel (falls back to the thumbnail).
  List<String> get gallery {
    if (images.isNotEmpty) return images;
    return thumbnail.isEmpty ? const <String>[] : <String>[thumbnail];
  }

  /// Builds a [Product] from the server JSON.
  ///
  /// `price` is read as `num` first: a REST API may send `19` (int) for one
  /// product and `19.99` (double) for another. A direct `as double` cast would
  /// throw a `TypeError` for the integer, `(x as num).toDouble()` never does.
  factory Product.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];
    final reviews = json['reviews'];

    return Product(
      id: (json['id'] as num).toInt(),
      title: (json['title'] as String?) ?? 'Unknown product',
      description: (json['description'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'beauty',
      brand: (json['brand'] as String?) ?? 'AZI',
      price: (json['price'] as num).toDouble(),
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      // The API sends a `reviews` list; our own disk cache stores `reviewCount`.
      reviewCount: reviews is List
          ? reviews.length
          : (json['reviewCount'] as num?)?.toInt() ?? 0,
      thumbnail: (json['thumbnail'] as String?) ?? '',
      images: rawImages is List
          ? rawImages.map((e) => e.toString()).toList()
          : const <String>[],
    );
  }

  /// Used by the local cache (cart / favorites). Keys match [Product.fromJson].
  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'brand': brand,
        'price': price,
        'discountPercentage': discountPercentage,
        'rating': rating,
        'stock': stock,
        'reviewCount': reviewCount,
        'thumbnail': thumbnail,
        'images': images,
      };

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
