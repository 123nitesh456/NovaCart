import 'package:novacart/models/product.dart';
import 'package:novacart/services/storage_service.dart';

/// In-memory replacement for SharedPreferences.
class MemoryStore implements KeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}

Product testProduct(
  int id, {
  double price = 10,
  int stock = 5,
  double rating = 4,
  String title = 'Item',
  String category = 'beauty',
}) =>
    Product(
      id: id,
      title: title,
      price: price,
      stock: stock,
      rating: rating,
      category: category,
    );
