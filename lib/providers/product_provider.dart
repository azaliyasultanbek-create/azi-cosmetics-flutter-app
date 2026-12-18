import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/api_service.dart';

enum LoadStatus { loading, success, error }

/// Catalog state: the REST feed (Loading -> Success -> Error), category
/// filter and a debounced real-time search.
class ProductProvider extends ChangeNotifier {
  ProductProvider({required ApiService api}) : _api = api;

  static const Duration searchDebounce = Duration(milliseconds: 400);

  final ApiService _api;
  Timer? _debounce;

  LoadStatus _status = LoadStatus.loading;
  String _errorMessage = '';
  List<Product> _products = const <Product>[];
  String _category = 'all';
  String _query = '';

  LoadStatus get status => _status;
  String get errorMessage => _errorMessage;
  String get category => _category;
  String get query => _query;
  List<Product> get products => _products;

  /// Products after applying the category chip and the search text.
  List<Product> get visibleProducts {
    return _products.where((p) {
      final matchesCategory = _category == 'all' || p.category == _category;
      if (!matchesCategory) return false;
      if (_query.isEmpty) return true;
      return p.title.toLowerCase().contains(_query) ||
          p.brand.toLowerCase().contains(_query) ||
          p.category.toLowerCase().contains(_query);
    }).toList();
  }

  /// First load and the "Retry" button: shows the spinner again.
  Future<void> fetchProducts() async {
    _status = LoadStatus.loading;
    _errorMessage = '';
    notifyListeners();
    await _load();
  }

  /// Pull-to-refresh: keeps the current list on screen while loading.
  /// Returns an error message (or null) so the UI can show a SnackBar.
  Future<String?> refresh() async {
    if (_status != LoadStatus.success) {
      await fetchProducts();
      return null;
    }
    try {
      _products = await _api.fetchProducts();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<void> _load() async {
    try {
      _products = await _api.fetchProducts();
      _status = LoadStatus.success;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = LoadStatus.error;
    } catch (_) {
      _errorMessage = 'Something went wrong.';
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  void selectCategory(String category) {
    if (category == _category) return;
    _category = category;
    notifyListeners();
  }

  /// Called on every keystroke; the filter is applied only after the user
  /// stops typing for [searchDebounce] (saves rebuilds of the whole grid).
  void onSearchChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(searchDebounce, () {
      _query = text.trim().toLowerCase();
      notifyListeners();
    });
  }

  /// Finds a product in memory or asks the API (deep link case).
  Future<Product> getProductById(int id) async {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return _api.fetchProductById(id);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
