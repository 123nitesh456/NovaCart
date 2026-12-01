import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'providers/favourite_provider.dart';
import 'providers/navigation_provider.dart';
import 'providers/product_provider.dart';
import 'screens/main_shell.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';
import 'utils/app_theme.dart';
import 'utils/constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Restore saved data before the first frame is drawn.
  final store = PreferencesStore();
  final cart = CartProvider(store);
  final favourites = FavouriteProvider(store);
  await Future.wait([cart.load(), favourites.load()]);

  runApp(
    NovacartApp(api: ApiService(), cart: cart, favourites: favourites),
  );
}

class NovacartApp extends StatelessWidget {
  const NovacartApp({
    super.key,
    required this.api,
    required this.cart,
    required this.favourites,
  });

  final ApiService api;
  final CartProvider cart;
  final FavouriteProvider favourites;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ProductProvider(api)..loadProducts(),
        ),
        ChangeNotifierProvider.value(value: cart),
        ChangeNotifierProvider.value(value: favourites),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        // Allows mouse dragging of horizontal lists on web and desktop.
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          dragDevices: {
            PointerDeviceKind.touch,
            PointerDeviceKind.mouse,
            PointerDeviceKind.trackpad,
            PointerDeviceKind.stylus,
          },
        ),
        home: const MainShell(),
      ),
    );
  }
}
