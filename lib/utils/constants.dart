import 'package:material_ui/material_ui.dart';

/// App-wide constant values.
abstract final class AppConstants {
  static const String appName = 'Novacart';
  static const String apiBaseUrl = 'https://dummyjson.com';
  static const Duration apiTimeout = Duration(seconds: 15);

  static const String cartStorageKey = 'cart_items_v1';
  static const String favouritesStorageKey = 'favourite_products_v1';

  static const int maxQuantityPerItem = 99;
  static const int freeDeliveryThresholdCents = 5000;
  static const int deliveryFeeCents = 499;
  static const int featuredProductCount = 8;

  static const Map<String, IconData> categoryIcons = {
    'beauty': Icons.brush_outlined,
    'fragrances': Icons.spa_outlined,
    'furniture': Icons.chair_outlined,
    'groceries': Icons.local_grocery_store_outlined,
    'home-decoration': Icons.home_outlined,
    'kitchen-accessories': Icons.kitchen_outlined,
    'laptops': Icons.laptop_mac_outlined,
    'mens-shirts': Icons.checkroom_outlined,
    'mens-shoes': Icons.directions_walk_outlined,
    'mens-watches': Icons.watch_outlined,
    'mobile-accessories': Icons.headphones_outlined,
    'motorcycle': Icons.two_wheeler_outlined,
    'skin-care': Icons.face_outlined,
    'smartphones': Icons.smartphone_outlined,
    'sports-accessories': Icons.sports_basketball_outlined,
    'sunglasses': Icons.wb_sunny_outlined,
    'tablets': Icons.tablet_mac_outlined,
    'tops': Icons.dry_cleaning_outlined,
    'vehicle': Icons.directions_car_outlined,
    'womens-bags': Icons.shopping_bag_outlined,
    'womens-dresses': Icons.checkroom_outlined,
    'womens-jewellery': Icons.diamond_outlined,
    'womens-shoes': Icons.directions_walk_outlined,
    'womens-watches': Icons.watch_outlined,
  };

  static IconData iconForCategory(String slug) =>
      categoryIcons[slug] ?? Icons.category_outlined;
}
