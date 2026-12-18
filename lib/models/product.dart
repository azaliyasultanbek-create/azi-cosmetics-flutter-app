class Product {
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

  Product({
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

  static const int minGalleryPhotos = 3;

  List<String> get gallery {
    final result = <String>[...images];
    if (thumbnail.isNotEmpty && !result.contains(thumbnail)) {
      result.add(thumbnail);
    }
    if (result.isEmpty) return result;
    final original = List<String>.of(result);
    var i = 0;
    while (result.length < minGalleryPhotos) {
      result.add(original[i % original.length]);
      i++;
    }
    return result;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];
    final reviews = json['reviews'];

    int reviewCount = 0;
    if (reviews is List) {
      reviewCount = reviews.length;
    } else if (json['reviewCount'] != null) {
      reviewCount = (json['reviewCount'] as num).toInt();
    }

    List<String> images = [];
    if (rawImages is List) {
      images = rawImages.map((e) => e.toString()).toList();
    }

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
      reviewCount: reviewCount,
      thumbnail: (json['thumbnail'] as String?) ?? '',
      images: images,
    );
  }

  Map<String, dynamic> toJson() {
    return {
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
  }
}
