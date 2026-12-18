import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/storage_service.dart';

class FavoritesProvider extends ChangeNotifier {
  final StorageService storage;
  List<Product> items = [];

  FavoritesProvider({
    required this.storage,
    List<Product> initialItems = const [],
  }) {
    items = List.of(initialItems);
  }

  int get count => items.length;

  bool isFavorite(int productId) {
    return items.any((p) => p.id == productId);
  }

  void toggle(Product product) {
    final index = items.indexWhere((p) => p.id == product.id);
    if (index == -1) {
      items.add(product);
    } else {
      items.removeAt(index);
    }
    notifyListeners();
    storage.saveFavorites(items);
  }
}
