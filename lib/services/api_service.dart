import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiException implements Exception {
  final String message;

  ApiException(this.message);

  @override
  String toString() => message;
}

const List<String> kCategories = ['beauty', 'skin-care', 'fragrances'];

class ApiService {
  static const String baseUrl = 'https://dummyjson.com';

  Future<List<Product>> fetchProducts() async {
    final List<Product> all = [];
    for (final category in kCategories) {
      final json = await getJson('/products/category/$category?limit=100');
      final items = json['products'] as List;
      for (final item in items) {
        all.add(Product.fromJson(item as Map<String, dynamic>));
      }
    }
    return all;
  }

  Future<Product> fetchProductById(int id) async {
    final json = await getJson('/products/$id');
    return Product.fromJson(json);
  }

  Future<Map<String, dynamic>> getJson(String path) async {
    http.Response response;

    try {
      response = await http
          .get(Uri.parse('$baseUrl$path'))
          .timeout(const Duration(seconds: 12));
    } on SocketException {
      throw ApiException('No internet connection.');
    } on http.ClientException {
      throw ApiException('No internet connection.');
    } on TimeoutException {
      throw ApiException('The server took too long to respond.');
    }

    if (response.statusCode == 404) {
      throw ApiException('Not found (404).');
    }
    if (response.statusCode != 200) {
      throw ApiException('Server error (${response.statusCode}).');
    }

    try {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      throw ApiException('Server returned invalid data.');
    }
  }
}
