import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../providers/cart_provider.dart';
import '../screens/product_details_screen.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/shop_actions.dart';
import 'product_image.dart';
import 'quantity_selector.dart';

/// One cart row. Swipe it left or tap the bin to remove it.
class CartItemTile extends StatelessWidget {
  const CartItemTile({super.key, required this.item});

  final CartItem item;

  void _remove(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    final cart = context.read<CartProvider>();
    final removed = item;
    final index = cart.remove(removed.product.id);
    if (index == null) return;
    showAppSnackBar(
      messenger,
      'Removed from cart',
      actionLabel: 'Undo',
      onAction: () => cart.restore(index, removed),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cart = context.read<CartProvider>();
    final product = item.product;
    final heroTag = 'cart-${product.id}';
    final radius = BorderRadius.circular(AppRadius.medium);

    return Dismissible(
      key: ValueKey('dismiss-${product.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _remove(context),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(color: AppColors.danger, borderRadius: radius),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context)
              .push(ProductDetailsScreen.route(product, heroTag)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.small),
                  child: SizedBox.square(
                    dimension: 78,
                    child: Hero(
                      tag: heroTag,
                      child: ProductImage(url: product.thumbnail, padding: 4),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              product.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove item',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _remove(context),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.danger,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${formatCents(product.priceCents)} each',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          QuantitySelector(
                            quantity: item.quantity,
                            onDecrease: item.quantity > 1
                                ? () => cart.decrement(product.id)
                                : null,
                            onIncrease: item.quantity <
                                    CartProvider.maxQuantityFor(product)
                                ? () => cart.increment(product.id)
                                : null,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                formatCents(item.lineTotalCents),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
