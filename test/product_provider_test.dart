import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:novacart/providers/product_provider.dart';
import 'package:novacart/services/api_service.dart';

import 'test_helpers.dart';

ProductProvider providerWith(MockClientHandler handler) =>
    ProductProvider(ApiService(client: MockClient(handler)));

Future<http.Response> fakeApi(http.Request request) async {
  if (request.url.path.endsWith('/categories')) {
    return http.Response(
      jsonEncode([
        {'slug': 'beauty', 'name': 'Beauty'},
        {'slug': 'laptops', 'name': 'Laptops'},
      ]),
      200,
    );
  }
  final products = [
    testProduct(1, title: 'Red Lipstick', price: 20, rating: 3),
    testProduct(2, title: 'Mascara', price: 5, rating: 5),
    testProduct(3, title: 'Laptop', price: 900, category: 'laptops'),
  ];
  return http.Response(
    jsonEncode({
      'products': products.map((product) => product.toJson()).toList(),
    }),
    200,
  );
}

void main() {
  test('loads products and categories', () async {
    final provider = providerWith(fakeApi);

    expect(await provider.loadProducts(), isTrue);
    expect(provider.status, LoadStatus.success);
    expect(provider.products.length, 3);
    expect(provider.categories.length, 2);
  });

  test('searches, filters, sorts and clears', () async {
    final provider = providerWith(fakeApi);
    await provider.loadProducts();
    List<int> ids() => provider.filteredProducts.map((p) => p.id).toList();

    provider.setQuery('  LIP ');
    expect(ids(), [1]);

    provider
      ..clearFilters()
      ..selectCategory('beauty')
      ..setSort(SortOption.priceLowToHigh);
    expect(ids(), [2, 1]);

    provider.setSort(SortOption.priceHighToLow);
    expect(ids(), [1, 2]);

    provider.setSort(SortOption.topRated);
    expect(ids(), [2, 1]);

    provider.clearFilters();
    expect(ids(), [1, 2, 3]);
    expect(provider.hasActiveFilters, isFalse);
  });

  test('reports a server error', () async {
    final provider = providerWith((_) async => http.Response('', 500));

    expect(await provider.loadProducts(), isFalse);
    expect(provider.status, LoadStatus.error);
    expect(provider.errorMessage, contains('500'));
  });

  test('reports a connection failure', () async {
    final provider = providerWith(
      (_) async => throw http.ClientException('offline'),
    );

    await provider.loadProducts();

    expect(provider.errorMessage, contains('internet'));
  });

  test('rejects badly formatted data', () async {
    final provider = providerWith((_) async => http.Response('{}', 200));

    await provider.loadProducts();

    expect(provider.status, LoadStatus.error);
    expect(provider.errorMessage, contains('unexpected format'));
  });
}
