import 'package:flutter_test/flutter_test.dart';
import 'package:novacart/providers/cart_provider.dart';
import 'package:novacart/utils/constants.dart';

import 'test_helpers.dart';

void main() {
  late MemoryStore store;
  late CartProvider cart;

  setUp(() {
    store = MemoryStore();
    cart = CartProvider(store);
  });

  test('adding the same product twice raises its quantity', () {
    cart
      ..add(testProduct(1))
      ..add(testProduct(1));

    expect(cart.items.length, 1);
    expect(cart.items.single.quantity, 2);
  });

  test('quantity never exceeds stock or drops below one', () {
    final product = testProduct(1, stock: 2);

    expect(cart.add(product, 10), 2);
    expect(cart.add(product), 0);
    cart.increment(1);
    expect(cart.quantityOf(1), 2);

    cart
      ..decrement(1)
      ..decrement(1);
    expect(cart.quantityOf(1), 1);
  });

  test('out of stock products cannot be added', () {
    expect(cart.add(testProduct(1, stock: 0)), 0);
    expect(cart.isEmpty, isTrue);
  });

  test('totals are exact and include the delivery fee', () {
    cart
      ..add(testProduct(1, price: 0.1), 3)
      ..add(testProduct(2, price: 9.99), 2);

    expect(cart.subtotalCents, 2028);
    expect(cart.deliveryFeeCents, AppConstants.deliveryFeeCents);
    expect(cart.grandTotalCents, 2527);
  });

  test('delivery is free from the threshold upwards', () {
    cart.add(testProduct(1, price: 50));

    expect(cart.deliveryFeeCents, 0);
    expect(cart.grandTotalCents, 5000);
  });

  test('a removed item can be restored in the same position', () {
    cart
      ..add(testProduct(1))
      ..add(testProduct(2));
    final first = cart.items.first;

    final index = cart.remove(1);
    cart.restore(index!, first);

    expect(cart.items.map((item) => item.product.id), [1, 2]);
  });

  test('cart is restored by a new provider', () async {
    cart.add(testProduct(7, price: 12.5), 3);
    await cart.saved;

    final restored = CartProvider(store);
    await restored.load();

    expect(restored.quantityOf(7), 3);
    expect(restored.subtotalCents, 3750);
  });

  test('damaged saved data is ignored', () async {
    store.values[AppConstants.cartStorageKey] = 'not json';

    await cart.load();

    expect(cart.isEmpty, isTrue);
  });
}
