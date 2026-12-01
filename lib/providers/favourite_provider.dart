import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';

/// Shared favourites state, saved to local storage after every change.
class FavouriteProvider extends ChangeNotifier {
  FavouriteProvider(KeyValueStore store)
      : _storage = JsonListStorage(store, AppConstants.favouritesStorageKey);

  final JsonListStorage _storage;
  final List<Product> _products = [];

  List<Product> get products => List.unmodifiable(_products);

  int get count => _products.length;

  /// Completes when the latest change has been written to storage.
  Future<void> get saved => _storage.pending;

  bool isFavourite(int productId) => _indexOf(productId) != -1;

  Future<void> load() async {
    final stored = await _storage.load(Product.fromJson);
    _products.clear();
    for (final product in stored) {
      if (!isFavourite(product.id)) _products.add(product);
    }
    notifyListeners();
  }

  void add(Product product) => insert(_products.length, product);

  void insert(int index, Product product) {
    if (isFavourite(product.id)) return;
    _products.insert(math.min(index, _products.length), product);
    _commit();
  }

  /// Removes a favourite and returns its old position, or `null` if absent.
  int? remove(int productId) {
    final index = _indexOf(productId);
    if (index == -1) return null;
    _products.removeAt(index);
    _commit();
    return index;
  }

  int _indexOf(int productId) =>
      _products.indexWhere((product) => product.id == productId);

  void _commit() {
    notifyListeners();
    _storage.save(_products.map((product) => product.toJson()).toList());
  }
}
