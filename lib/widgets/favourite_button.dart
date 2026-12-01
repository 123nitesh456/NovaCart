import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/favourite_provider.dart';
import '../utils/app_theme.dart';
import '../utils/shop_actions.dart';

/// Animated heart that reflects and toggles the shared favourite state.
class FavouriteButton extends StatelessWidget {
  const FavouriteButton({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final isFavourite = context.select<FavouriteProvider, bool>(
      (provider) => provider.isFavourite(product.id),
    );

    return IconButton(
      tooltip: isFavourite ? 'Remove from favourites' : 'Add to favourites',
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.92),
      ),
      onPressed: () => toggleFavouriteWithFeedback(context, product),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          isFavourite
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
          key: ValueKey(isFavourite),
          size: 20,
          color: isFavourite ? AppColors.accent : AppColors.textSecondary,
        ),
      ),
    );
  }
}
