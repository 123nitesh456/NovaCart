import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';

/// Shared cart state, saved to local storage after every change.
class CartProvider extends ChangeNotifier {
  CartProvider(KeyValueStore store)
      : _storage = JsonListStorage(store, AppConstants.cartStorageKey);

  final JsonListStorage _storage;
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;

  /// Total number of units, shown on the cart badge.
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  int get subtotalCents =>
      _items.fold(0, (sum, item) => sum + item.lineTotalCents);

  int get deliveryFeeCents {
    if (isEmpty || subtotalCents >= AppConstants.freeDeliveryThresholdCents) {
      return 0;
    }
    return AppConstants.deliveryFeeCents;
  }

  int get grandTotalCents => subtotalCents + deliveryFeeCents;

  /// Completes when the latest change has been written to storage.
  Future<void> get saved => _storage.pending;

  static int maxQuantityFor(Product product) =>
      math.max(0, math.min(product.stock, AppConstants.maxQuantityPerItem));

  int quantityOf(int productId) {
    final index = _indexOf(productId);
    return index == -1 ? 0 : _items[index].quantity;
  }

  Future<void> load() async {
    final stored = await _storage.load(CartItem.fromJson);
    _items.clear();
    for (final item in stored) {
      final quantity = math.min(item.quantity, maxQuantityFor(item.product));
      if (quantity > 0 && _indexOf(item.product.id) == -1) {
        _items.add(item.copyWith(quantity: quantity));
      }
    }
    notifyListeners();
  }

  /// Adds a product, or raises its quantity if it is already in the cart.
  ///
  /// Returns the number of units actually added, which is limited by stock.
  int add(Product product, [int quantity = 1]) {
    final current = quantityOf(product.id);
    final target = math.min(current + quantity, maxQuantityFor(product));
    final added = target - current;
    if (added <= 0) return 0;

    final index = _indexOf(product.id);
    if (index == -1) {
      _items.add(CartItem(product: product, quantity: target));
    } else {
      _items[index] = _items[index].copyWith(quantity: target);
    }
    _commit();
    return added;
  }

  void increment(int productId) => _changeQuantity(productId, 1);

  /// Stops at one unit. Use [remove] to take a product out of the cart.
  void decrement(int productId) => _changeQuantity(productId, -1);

  /// Removes a product and returns its old position, or `null` if absent.
  int? remove(int productId) {
    final index = _indexOf(productId);
    if (index == -1) return null;
    _items.removeAt(index);
    _commit();
    return index;
  }

  /// Puts a removed item back where it was (used by "Undo").
  void restore(int index, CartItem item) {
    if (_indexOf(item.product.id) != -1) return;
    _items.insert(math.min(index, _items.length), item);
    _commit();
  }

  void clear() {
    if (isEmpty) return;
    _items.clear();
    _commit();
  }

  int _indexOf(int productId) =>
      _items.indexWhere((item) => item.product.id == productId);

  void _changeQuantity(int productId, int change) {
    final index = _indexOf(productId);
    if (index == -1) return;
    final item = _items[index];
    final target = item.quantity + change;
    if (target < 1 || target > maxQuantityFor(item.product)) return;
    _items[index] = item.copyWith(quantity: target);
    _commit();
  }

  void _commit() {
    notifyListeners();
    _storage.save(_items.map((item) => item.toJson()).toList());
  }
}
