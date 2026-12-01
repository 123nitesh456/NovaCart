import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/favourite_provider.dart';
import '../providers/navigation_provider.dart';

/// Replaces any visible snack bar with a new one.
void showAppSnackBar(
  ScaffoldMessengerState messenger,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
        persist: false,
        action: actionLabel == null || onAction == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction),
      ),
    );
}

/// Adds to the cart and tells the user what happened.
void addToCartWithFeedback(
  BuildContext context,
  Product product, [
  int quantity = 1,
]) {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final navigation = context.read<NavigationProvider>();
  final added = context.read<CartProvider>().add(product, quantity);

  showAppSnackBar(
    messenger,
    added == 0
        ? 'No more units of this product are available.'
        : added == 1
            ? 'Added to cart'
            : 'Added $added items to cart',
    actionLabel: 'View cart',
    onAction: () {
      navigator.popUntil((route) => route.isFirst);
      navigation.goTo(AppTab.cart);
    },
  );
}

/// Adds or removes a favourite. Removal can be undone.
void toggleFavouriteWithFeedback(BuildContext context, Product product) {
  final messenger = ScaffoldMessenger.of(context);
  final favourites = context.read<FavouriteProvider>();
  final removedIndex = favourites.remove(product.id);

  if (removedIndex == null) {
    favourites.add(product);
    showAppSnackBar(messenger, 'Saved to favourites');
  } else {
    showAppSnackBar(
      messenger,
      'Removed from favourites',
      actionLabel: 'Undo',
      onAction: () => favourites.insert(removedIndex, product),
    );
  }
}
