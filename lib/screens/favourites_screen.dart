import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/favourite_provider.dart';
import '../providers/navigation_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_grid.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<FavouriteProvider>().products;

    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: products.isEmpty
          ? EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'No favourites yet',
              message: 'Tap the heart on any product to save it here.',
              actionLabel: 'Browse products',
              onAction: () =>
                  context.read<NavigationProvider>().goTo(AppTab.home),
            )
          : CustomScrollView(
              slivers: [
                SliverProductGrid(products: products, heroPrefix: 'favourite'),
              ],
            ),
    );
  }
}
