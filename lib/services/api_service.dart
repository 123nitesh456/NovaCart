import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';
import '../models/product_category.dart';
import '../utils/constants.dart';

/// An API failure with a message that is safe to show to the user.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => 'ApiException: $message';
}

/// Reads product data from the DummyJSON REST API.
class ApiService {
  ApiService({http.Client? client, this.timeout = AppConstants.apiTimeout})
      : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  static const ApiException _badFormat =
      ApiException('The server sent data in an unexpected format.');

  /// `limit=0` asks DummyJSON for the whole catalogue.
  Future<List<Product>> fetchProducts() async {
    final data = await _getJson('/products?limit=0');
    try {
      final list = (data as Map<String, dynamic>)['products'] as List<dynamic>;
      return list
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw _badFormat;
    }
  }

  Future<List<ProductCategory>> fetchCategories() async {
    final data = await _getJson('/products/categories');
    try {
      return (data as List<dynamic>)
          .map((item) => ProductCategory.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw _badFormat;
    }
  }

  Future<Object?> _getJson(String path) async {
    final uri = Uri.parse('${AppConstants.apiBaseUrl}$path');
    try {
      final response = await _client.get(uri).timeout(timeout);
      if (response.statusCode != 200) {
        throw ApiException(
          'The server returned an error (${response.statusCode}). '
          'Please try again.',
        );
      }
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'The request took too long. Check your connection and try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Could not connect. Check your internet connection and try again.',
      );
    } on FormatException {
      throw _badFormat;
    } catch (_) {
      throw const ApiException('Something went wrong. Please try again.');
    }
  }
}
