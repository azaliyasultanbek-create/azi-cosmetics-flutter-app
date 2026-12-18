import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/storage_service.dart';

/// Global shopping cart. Every mutation = new immutable [CartItem] list state
/// -> `notifyListeners()` -> save to disk.
class CartProvider extends ChangeNotifier {
  CartProvider({
    required StorageService storage,
    List<CartItem> initialItems = const <CartItem>[],
  })  : _storage = storage,
        _items = List<CartItem>.of(initialItems);

  final StorageService _storage;
  final List<CartItem> _items;

  List<CartItem> get items => List<CartItem>.unmodifiable(_items);

  /// Total number of units - shown in the AppBar badge.
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice => _items.fold(0.0, (sum, item) => sum + item.subtotal);

  bool get isEmpty => _items.isEmpty;

  int quantityOf(int productId) {
    for (final item in _items) {
      if (item.product.id == productId) return item.quantity;
    }
    return 0;
  }

  void add(Product product) {
    final index = _items.indexWhere((i) => i.product.id == product.id);
    if (index == -1) {
      _items.add(CartItem(product: product, quantity: 1));
    } else {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity + 1,
      );
    }
    _changed();
  }

  void decrease(Product product) {
    final index = _items.indexWhere((i) => i.product.id == product.id);
    if (index == -1) return;
    if (_items[index].quantity > 1) {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity - 1,
      );
    } else {
      _items.removeAt(index);
    }
    _changed();
  }

  void remove(Product product) {
    _items.removeWhere((i) => i.product.id == product.id);
    _changed();
  }

  void clear() {
    _items.clear();
    _changed();
  }

  void _changed() {
    notifyListeners();
    _storage.saveCart(_items); // persisted for the "Kill App & Restart" test
  }
}
