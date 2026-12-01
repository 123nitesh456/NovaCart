import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/navigation_provider.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../utils/responsive.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/price_summary.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final cart = context.read<CartProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear cart?'),
        content: const Text('All products will be removed from your cart.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) cart.clear();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final items = cart.items;
    final side = Responsive.sidePadding(context);
    final remaining =
        AppConstants.freeDeliveryThresholdCents - cart.subtotalCents;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        actions: [
          if (!cart.isEmpty)
            TextButton(
              onPressed: () => _confirmClear(context),
              child: const Text('Clear all'),
            ),
        ],
      ),
      body: cart.isEmpty
          ? EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'Your cart is empty',
              message: 'Products you add will appear here.',
              actionLabel: 'Start shopping',
              onAction: () =>
                  context.read<NavigationProvider>().goTo(AppTab.home),
            )
          : ListView(
              padding: EdgeInsets.fromLTRB(side, 4, side, 16),
              children: [
                for (final item in items)
                  Padding(
                    key: ValueKey(item.product.id),
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CartItemTile(item: item),
                  ),
                SectionCard(
                  child: Column(
                    children: [
                      PriceSummary(
                        subtotalCents: cart.subtotalCents,
                        deliveryFeeCents: cart.deliveryFeeCents,
                      ),
                      if (remaining > 0) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Add ${formatCents(remaining)} more for free delivery',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : Padding(
              padding: EdgeInsets.fromLTRB(side, 8, side, 12),
              child: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CheckoutScreen(),
                  ),
                ),
                child: Text(
                  'Checkout  •  ${formatCents(cart.grandTotalCents)}',
                ),
              ),
            ),
    );
  }
}
