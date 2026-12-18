import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

/// Disk persistence for non-secret data (theme, name, cart, favorites).
///
/// Lists are saved as one JSON string via `jsonEncode` and restored with
/// `jsonDecode`. Every loader is wrapped in try/catch: a corrupted value must
/// never crash the app on cold start.
class StorageService {
  StorageService._(this._prefs);

  static const String darkModeKey = 'app_dark_mode';
  static const String usernameKey = 'user_display_name';
  static const String cartKey = 'cart_items_v1';
  static const String favoritesKey = 'favorite_products_v1';

  final SharedPreferences _prefs;

  /// Called in `main()` BEFORE `runApp`.
  static Future<StorageService> create() async =>
      StorageService._(await SharedPreferences.getInstance());

  // ---- theme -------------------------------------------------------------
  bool loadDarkMode() => _prefs.getBool(darkModeKey) ?? false;

  Future<void> saveDarkMode(bool value) => _prefs.setBool(darkModeKey, value);

  // ---- username ----------------------------------------------------------
  String loadUsername() => _prefs.getString(usernameKey) ?? 'Guest';

  Future<void> saveUsername(String value) =>
      _prefs.setString(usernameKey, value);

  // ---- cart --------------------------------------------------------------
  List<CartItem> loadCart() => _decodeList(
        cartKey,
        (map) => CartItem.fromJson(map),
      );

  Future<void> saveCart(List<CartItem> items) => _prefs.setString(
        cartKey,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );

  // ---- favorites (bookmarks) ----------------------------------------------
  List<Product> loadFavorites() => _decodeList(
        favoritesKey,
        (map) => Product.fromJson(map),
      );

  Future<void> saveFavorites(List<Product> items) => _prefs.setString(
        favoritesKey,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );

  List<T> _decodeList<T>(
    String key,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return <T>[];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return <T>[]; // corrupted cache -> start with an empty list
    }
  }
}
