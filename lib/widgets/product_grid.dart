import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../utils/responsive.dart';
import 'product_card.dart';

/// A responsive product grid for use inside a [CustomScrollView].
class SliverProductGrid extends StatelessWidget {
  const SliverProductGrid({
    super.key,
    required this.products,
    required this.heroPrefix,
  });

  final List<Product> products;
  final String heroPrefix;

  @override
  Widget build(BuildContext context) {
    final side = Responsive.sidePadding(context);
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(side, 4, side, 24),
      sliver: SliverGrid.builder(
        gridDelegate: Responsive.productGridDelegate(context),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return ProductCard(
            key: ValueKey(product.id),
            product: product,
            heroTag: '$heroPrefix-${product.id}',
          );
        },
      ),
    );
  }
}
