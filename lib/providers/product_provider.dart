import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/api_service.dart';

enum LoadStatus { loading, success, error }

class ProductProvider extends ChangeNotifier {
  static const Duration searchDebounce = Duration(milliseconds: 400);

  final ApiService api;
  Timer? debounceTimer;

  LoadStatus status = LoadStatus.loading;
  String errorMessage = '';
  List<Product> products = [];
  String category = 'all';
  String query = '';

  ProductProvider({required this.api});

  List<Product> get visibleProducts {
    return products.where((p) {
      if (category != 'all' && p.category != category) return false;
      if (query.isEmpty) return true;
      return p.title.toLowerCase().contains(query) ||
          p.brand.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> fetchProducts() async {
    status = LoadStatus.loading;
    errorMessage = '';
    notifyListeners();

    try {
      products = await api.fetchProducts();
      status = LoadStatus.success;
    } on ApiException catch (e) {
      errorMessage = e.message;
      status = LoadStatus.error;
    } catch (e) {
      errorMessage = 'Something went wrong.';
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<String?> refresh() async {
    if (status != LoadStatus.success) {
      await fetchProducts();
      return null;
    }

    try {
      products = await api.fetchProducts();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  void selectCategory(String value) {
    category = value;
    notifyListeners();
  }

  void onSearchChanged(String text) {
    debounceTimer?.cancel();
    debounceTimer = Timer(searchDebounce, () {
      query = text.trim().toLowerCase();
      notifyListeners();
    });
  }

  Future<Product> getProductById(int id) async {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return api.fetchProductById(id);
  }

  @override
  void dispose() {
    debounceTimer?.cancel();
    super.dispose();
  }
}
