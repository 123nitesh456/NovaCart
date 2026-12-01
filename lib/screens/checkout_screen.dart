import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../providers/cart_provider.dart';
import '../providers/navigation_provider.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/responsive.dart';
import '../widgets/empty_state.dart';
import '../widgets/price_summary.dart';

/// A demonstration checkout. No payment or personal data is collected.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  // A snapshot, so the summary stays stable while the order is "placed".
  late final List<CartItem> _items;
  late final int _subtotalCents;
  late final int _deliveryFeeCents;

  @override
  void initState() {
    super.initState();
    final cart = context.read<CartProvider>();
    _items = cart.items;
    _subtotalCents = cart.subtotalCents;
    _deliveryFeeCents = cart.deliveryFeeCents;
  }

  void _placeOrder() {
    final cart = context.read<CartProvider>();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => OrderSuccessScreen(
          totalCents: _subtotalCents + _deliveryFeeCents,
        ),
      ),
    );
    cart.clear();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final side = Responsive.sidePadding(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout summary')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 4, side, 16),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Order items', style: textTheme.titleMedium),
                for (final item in _items)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            '${item.quantity} × ${item.product.title}',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(formatCents(item.lineTotalCents)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            child: PriceSummary(
              subtotalCents: _subtotalCents,
              deliveryFeeCents: _deliveryFeeCents,
            ),
          ),
          const SizedBox(height: 14),
          const SectionCard(
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, color: AppColors.primary),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Demo checkout: no payment is taken and nothing is shipped.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12),
          child: FilledButton(
            onPressed: _items.isEmpty ? null : _placeOrder,
            child: const Text('Place demo order'),
          ),
        ),
      ),
    );
  }
}

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.totalCents});

  final int totalCents;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: EmptyState(
          icon: Icons.check_circle_rounded,
          title: 'Demo order placed!',
          message: 'Order total: ${formatCents(totalCents)}.\n'
              'No payment was taken.',
          actionLabel: 'Continue shopping',
          onAction: () {
            context.read<NavigationProvider>().goTo(AppTab.home);
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
      ),
    );
  }
}
