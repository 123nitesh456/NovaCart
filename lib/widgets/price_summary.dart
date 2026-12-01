import 'package:material_ui/material_ui.dart';

import '../utils/app_theme.dart';
import '../utils/formatters.dart';

/// Subtotal, delivery fee and grand total.
class PriceSummary extends StatelessWidget {
  const PriceSummary({
    super.key,
    required this.subtotalCents,
    required this.deliveryFeeCents,
  });

  final int subtotalCents;
  final int deliveryFeeCents;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        _row('Subtotal', formatCents(subtotalCents), textTheme.bodyLarge),
        const SizedBox(height: 8),
        _row(
          'Delivery',
          deliveryFeeCents == 0 ? 'Free' : formatCents(deliveryFeeCents),
          textTheme.bodyLarge,
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Divider(color: AppColors.border, height: 1),
        ),
        _row(
          'Grand total',
          formatCents(subtotalCents + deliveryFeeCents),
          textTheme.titleLarge,
        ),
      ],
    );
  }

  Widget _row(String label, String value, TextStyle? style) => Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      );
}

/// White rounded container used for grouped content.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        boxShadow: cardShadow,
      ),
      child: child,
    );
  }
}
