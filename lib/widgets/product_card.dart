import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../screens/product_details_screen.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/shop_actions.dart';
import 'favourite_button.dart';
import 'product_image.dart';
import 'rating_badge.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.heroTag});

  final Product product;

  /// Must be unique among all cards that are alive at the same time.
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(AppRadius.medium);

    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: radius, boxShadow: cardShadow),
      child: Material(
        color: AppColors.surface,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context)
              .push(ProductDetailsScreen.route(product, heroTag)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: heroTag,
                      child: ProductImage(url: product.thumbnail),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: FavouriteButton(product: product),
                    ),
                    if (!product.inStock)
                      const Positioned(
                        left: 8,
                        bottom: 8,
                        child: _OutOfStockLabel(),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(height: 1.25),
                    ),
                    const SizedBox(height: 4),
                    RatingBadge(rating: product.rating),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              formatCents(product.priceCents),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton.filled(
                          tooltip: 'Add to cart',
                          style: IconButton.styleFrom(
                            minimumSize: const Size.square(34),
                            padding: EdgeInsets.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: product.inStock
                              ? () => addToCartWithFeedback(context, product)
                              : null,
                          icon: const Icon(Icons.add_rounded, size: 20),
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
    );
  }
}

class _OutOfStockLabel extends StatelessWidget {
  const _OutOfStockLabel();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.danger,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'Out of stock',
        style: TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
