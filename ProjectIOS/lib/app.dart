import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/orders_provider.dart';
import 'providers/products_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/user_provider.dart';
import 'screens/login_screen.dart';
import 'screens/product_link_screen.dart';
import 'screens/registration_screen.dart';
import 'screens/root_screen.dart';
import 'services/product_service.dart';
import 'theme/app_theme.dart';

/// Creates all app-wide providers. [service] can be replaced in tests.
Widget createApp(SharedPreferences prefs, {ProductService? service}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) {
          final products = ProductsProvider(service ?? ProductService());
          products.load(); // Start loading the catalog right away.
          return products;
        },
      ),
      ChangeNotifierProvider(create: (_) => UserProvider(prefs)),
      ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
      ChangeNotifierProvider(create: (_) => CartProvider(prefs)),
      ChangeNotifierProvider(create: (_) => FavoritesProvider(prefs)),
      ChangeNotifierProvider(create: (_) => OrdersProvider(prefs)),
    ],
    child: const StoreApp(),
  );
}

class StoreApp extends StatelessWidget {
  const StoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    // read: the start screen is chosen only once.
    final user = context.read<UserProvider>();

    Widget startScreen;
    if (user.isLoggedIn) {
      startScreen = const RootScreen();
    } else if (user.isRegistered) {
      startScreen = const LoginScreen(); // logged out earlier
    } else {
      startScreen = const RegistrationScreen(); // first launch
    }

    // watch: rebuild when the theme changes.
    final themeMode = context.watch<SettingsProvider>().themeMode;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Maison Margiela',
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: themeMode,
      // Allow mouse drag so pull-to-refresh works on web.
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: PointerDeviceKind.values.toSet(),
      ),
      // "/" is the start screen. Deep links: the product opens on top.
      onGenerateRoute: (settings) {
        if (settings.name == '/') {
          return MaterialPageRoute<void>(builder: (_) => startScreen);
        }
        return productLinkRoute(settings.name);
      },
      // App started by a link: start screen first, product on top of it.
      onGenerateInitialRoutes: (initialRoute) {
        final routes = <Route<dynamic>>[
          MaterialPageRoute<void>(builder: (_) => startScreen),
        ];
        final link = productLinkRoute(initialRoute);
        if (link != null) routes.add(link);
        return routes;
      },
      // Any other link shows "Product not found".
      onUnknownRoute: (settings) => MaterialPageRoute<void>(
        builder: (_) => const ProductLinkScreen(productId: ''),
      ),
    );
  }
}

/// narxoz://store/product/5 arrives in Flutter as the route "/product/5".
Route<void>? productLinkRoute(String? routeName) {
  final parts = Uri.parse(routeName ?? '/').pathSegments;
  if (parts.length == 2 && parts[0] == 'product') {
    return MaterialPageRoute<void>(
      builder: (_) => ProductLinkScreen(productId: parts[1]),
    );
  }
  return null;
}
