import 'package:flutter_test/flutter_test.dart';
import 'package:novacart/providers/favourite_provider.dart';

import 'test_helpers.dart';

void main() {
  test('favourites are unique, removable and persisted', () async {
    final store = MemoryStore();
    final favourites = FavouriteProvider(store)
      ..add(testProduct(1))
      ..add(testProduct(1))
      ..add(testProduct(2));
    expect(favourites.count, 2);

    favourites.remove(1);
    await favourites.saved;

    final restored = FavouriteProvider(store);
    await restored.load();

    expect(restored.isFavourite(1), isFalse);
    expect(restored.isFavourite(2), isTrue);
  });
}
