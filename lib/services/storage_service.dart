import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

class StorageService {
  static const String darkModeKey = 'app_dark_mode';
  static const String usernameKey = 'user_display_name';
  static const String cartKey = 'cart_items_v1';
  static const String favoritesKey = 'favorite_products_v1';

  final SharedPreferences prefs;

  StorageService(this.prefs);

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  bool loadDarkMode() {
    return prefs.getBool(darkModeKey) ?? false;
  }

  Future<void> saveDarkMode(bool value) async {
    await prefs.setBool(darkModeKey, value);
  }

  String loadUsername() {
    return prefs.getString(usernameKey) ?? 'Guest';
  }

  Future<void> saveUsername(String value) async {
    await prefs.setString(usernameKey, value);
  }

  List<CartItem> loadCart() {
    final text = prefs.getString(cartKey);
    if (text == null || text.isEmpty) return [];

    try {
      final list = jsonDecode(text) as List;
      return list
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveCart(List<CartItem> items) async {
    final text = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(cartKey, text);
  }

  List<Product> loadFavorites() {
    final text = prefs.getString(favoritesKey);
    if (text == null || text.isEmpty) return [];

    try {
      final list = jsonDecode(text) as List;
      return list
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveFavorites(List<Product> items) async {
    final text = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(favoritesKey, text);
  }
}
