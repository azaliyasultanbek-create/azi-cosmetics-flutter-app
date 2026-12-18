import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/storage_service.dart';

class CartProvider extends ChangeNotifier {
  final StorageService storage;
  List<CartItem> items = [];

  CartProvider({
    required this.storage,
    List<CartItem> initialItems = const [],
  }) {
    items = List.of(initialItems);
  }

  bool get isEmpty => items.isEmpty;

  int get itemCount {
    int count = 0;
    for (final item in items) {
      count += item.quantity;
    }
    return count;
  }

  double get totalPrice {
    double total = 0;
    for (final item in items) {
      total += item.subtotal;
    }
    return total;
  }

  int quantityOf(int productId) {
    for (final item in items) {
      if (item.product.id == productId) return item.quantity;
    }
    return 0;
  }

  void add(Product product) {
    final index = items.indexWhere((i) => i.product.id == product.id);
    if (index == -1) {
      items.add(CartItem(product: product, quantity: 1));
    } else {
      items[index].quantity++;
    }
    save();
  }

  void decrease(Product product) {
    final index = items.indexWhere((i) => i.product.id == product.id);
    if (index == -1) return;

    if (items[index].quantity > 1) {
      items[index].quantity--;
    } else {
      items.removeAt(index);
    }
    save();
  }

  void remove(Product product) {
    items.removeWhere((i) => i.product.id == product.id);
    save();
  }

  void clear() {
    items.clear();
    save();
  }

  void save() {
    notifyListeners();
    storage.saveCart(items);
  }
}
