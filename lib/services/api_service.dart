import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/product.dart';

/// Error with a message that is safe to show to the user.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Categories of the DummyJSON catalog that fit a cosmetics store.
const List<String> kCategories = <String>['beauty', 'skin-care', 'fragrances'];

/// All network calls live here, so screens/providers never touch `http`.
class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  static const String _baseUrl = 'https://dummyjson.com';
  static const Duration _timeout = Duration(seconds: 12);

  final http.Client _client;

  /// Loads every product of [kCategories] (3 requests in parallel).
  Future<List<Product>> fetchProducts() async {
    final lists = await Future.wait(kCategories.map(_fetchCategory));
    return lists.expand((list) => list).toList();
  }

  Future<List<Product>> _fetchCategory(String category) async {
    final json = await _getJson('/products/category/$category?limit=100');
    final items = json['products'];
    if (items is! List) {
      throw const ApiException('Unexpected server response.');
    }
    return items
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Used by the deep link `narxoz://store/product/<id>`.
  Future<Product> fetchProductById(int id) async {
    final json = await _getJson('/products/$id');
    return Product.fromJson(json);
  }

  Future<Map<String, dynamic>> _getJson(String path) async {
    try {
      final response =
          await _client.get(Uri.parse('$_baseUrl$path')).timeout(_timeout);

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      if (response.statusCode == 404) {
        throw const ApiException('Not found on the server (404).');
      }
      if (response.statusCode >= 500) {
        throw ApiException('Server error (${response.statusCode}). Try later.');
      }
      throw ApiException('Request failed (${response.statusCode}).');
    } on ApiException {
      rethrow;
    } on SocketException {
      // Wi-Fi / mobile data is off -> this is what the Retry screen shows.
      throw const ApiException('No internet connection.');
    } on http.ClientException {
      throw const ApiException('No internet connection.');
    } on TimeoutException {
      throw const ApiException('The server took too long to respond.');
    } on FormatException {
      throw const ApiException('Server returned invalid data.');
    } on TypeError {
      throw const ApiException('Server returned unexpected data.');
    }
  }

  void dispose() => _client.close();
}
