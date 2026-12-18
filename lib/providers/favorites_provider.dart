import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/storage_service.dart';

/// Bookmarked products. Heart on any screen -> badge on the Home screen.
class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider({
    required StorageService storage,
    List<Product> initialItems = const <Product>[],
  })  : _storage = storage,
        _items = List<Product>.of(initialItems);

  final StorageService _storage;
  final List<Product> _items;

  List<Product> get items => List<Product>.unmodifiable(_items);

  int get count => _items.length;

  bool isFavorite(int productId) => _items.any((p) => p.id == productId);

  void toggle(Product product) {
    final index = _items.indexWhere((p) => p.id == product.id);
    if (index == -1) {
      _items.add(product);
    } else {
      _items.removeAt(index);
    }
    notifyListeners();
    _storage.saveFavorites(_items);
  }
}
