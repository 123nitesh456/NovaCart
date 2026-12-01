import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/navigation_provider.dart';
import '../widgets/bottom_nav_bar.dart';
import 'cart_screen.dart';
import 'favourites_screen.dart';
import 'home_screen.dart';
import 'search_screen.dart';

/// Hosts the four main tabs and keeps their scroll positions alive.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final tab = context.select<NavigationProvider, AppTab>((nav) => nav.tab);

    // The Android back button returns to Home before leaving the app.
    return PopScope(
      canPop: tab == AppTab.home,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) context.read<NavigationProvider>().goTo(AppTab.home);
      },
      child: Scaffold(
        body: IndexedStack(
          index: tab.index,
          children: const [
            HomeScreen(),
            SearchScreen(),
            FavouritesScreen(),
            CartScreen(),
          ],
        ),
        bottomNavigationBar: const AppBottomNavBar(),
      ),
    );
  }
}
