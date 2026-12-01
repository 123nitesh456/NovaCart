import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/favourite_provider.dart';
import '../providers/navigation_provider.dart';

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final tab = context.select<NavigationProvider, AppTab>((nav) => nav.tab);
    final cartCount = context.select<CartProvider, int>((c) => c.itemCount);
    final favouriteCount =
        context.select<FavouriteProvider, int>((f) => f.count);

    return NavigationBar(
      selectedIndex: tab.index,
      onDestinationSelected: (index) {
        FocusManager.instance.primaryFocus?.unfocus();
        context.read<NavigationProvider>().goTo(AppTab.values[index]);
      },
      destinations: [
        const NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        const NavigationDestination(
          icon: Icon(Icons.search_rounded),
          label: 'Search',
        ),
        NavigationDestination(
          icon: _counted(favouriteCount, Icons.favorite_border_rounded),
          selectedIcon: _counted(favouriteCount, Icons.favorite_rounded),
          label: 'Favourites',
        ),
        NavigationDestination(
          icon: _counted(cartCount, Icons.shopping_bag_outlined),
          selectedIcon: _counted(cartCount, Icons.shopping_bag_rounded),
          label: 'Cart',
        ),
      ],
    );
  }

  Widget _counted(int count, IconData icon) => Badge.count(
        count: count,
        isLabelVisible: count > 0,
        child: Icon(icon),
      );
}
