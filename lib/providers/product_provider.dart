import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../models/product_category.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

enum LoadStatus { initial, loading, success, error }

enum SortOption {
  featured('Featured'),
  priceLowToHigh('Price: Low to High'),
  priceHighToLow('Price: High to Low'),
  topRated('Top Rated');

  const SortOption(this.label);

  final String label;
}

/// Holds the product catalogue and the search, filter and sort choices.
class ProductProvider extends ChangeNotifier {
  ProductProvider(this._api);

  final ApiService _api;

  LoadStatus _status = LoadStatus.initial;
  List<Product> _products = [];
  List<ProductCategory> _categories = [];
  String? _errorMessage;
  Future<bool>? _inFlight;

  String _query = '';
  String? _selectedCategory;
  SortOption _sort = SortOption.featured;

  LoadStatus get status => _status;
  List<Product> get products => List.unmodifiable(_products);
  List<ProductCategory> get categories => List.unmodifiable(_categories);
  String? get errorMessage => _errorMessage;
  String get query => _query;
  String? get selectedCategory => _selectedCategory;
  SortOption get sort => _sort;

  bool get hasActiveFilters =>
      _query.trim().isNotEmpty ||
      _selectedCategory != null ||
      _sort != SortOption.featured;

  /// The best-rated products that are in stock.
  List<Product> get featuredProducts {
    final available = _products.where((product) => product.inStock).toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return available.take(AppConstants.featuredProductCount).toList();
  }

  /// Products matching the current search, category and sort order.
  List<Product> get filteredProducts {
    final search = _query.trim().toLowerCase();
    final result = _products.where((product) {
      final matchesName = product.title.toLowerCase().contains(search);
      final matchesCategory =
          _selectedCategory == null || product.category == _selectedCategory;
      return matchesName && matchesCategory;
    }).toList();

    switch (_sort) {
      case SortOption.featured:
        break;
      case SortOption.priceLowToHigh:
        result.sort((a, b) => a.price.compareTo(b.price));
      case SortOption.priceHighToLow:
        result.sort((a, b) => b.price.compareTo(a.price));
      case SortOption.topRated:
        result.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return result;
  }

  /// Fetches the catalogue. Returns `false` if the request failed.
  ///
  /// Calls made while a request is running share that request.
  Future<bool> loadProducts() {
    return _inFlight ??= _load().whenComplete(() {
      _inFlight = null;
    });
  }

  void setQuery(String value) {
    if (value == _query) return;
    _query = value;
    notifyListeners();
  }

  void selectCategory(String? slug) {
    if (slug == _selectedCategory) return;
    _selectedCategory = slug;
    notifyListeners();
  }

  void setSort(SortOption option) {
    if (option == _sort) return;
    _sort = option;
    notifyListeners();
  }

  /// Resets search and sorting and shows only the given category.
  void showCategory(String? slug) {
    _query = '';
    _sort = SortOption.featured;
    _selectedCategory = slug;
    notifyListeners();
  }

  void clearFilters() => showCategory(null);

  Future<bool> _load() async {
    _status = LoadStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      final products = await _api.fetchProducts();
      _categories = await _loadCategories(products);
      _products = products;
      _status = LoadStatus.success;
      notifyListeners();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      // Keep showing existing products if only a refresh failed.
      _status = _products.isEmpty ? LoadStatus.error : LoadStatus.success;
      notifyListeners();
      return false;
    }
  }

  /// Uses the categories endpoint, falling back to the product data.
  Future<List<ProductCategory>> _loadCategories(List<Product> products) async {
    final used = products
        .map((product) => product.category)
        .where((slug) => slug.isNotEmpty)
        .toSet();
    try {
      final remote = await _api.fetchCategories();
      return remote.where((category) => used.contains(category.slug)).toList();
    } on ApiException {
      return used.map(ProductCategory.fromSlug).toList();
    }
  }
}
