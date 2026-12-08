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
import 'screens/registration_screen.dart';
import 'screens/root_screen.dart';
import 'services/product_service.dart';
import 'theme/app_theme.dart';

/// Все глобальные состояния (store) создаются здесь один раз
/// и доступны любому экрану через context.watch / context.read.
/// service можно подменить в тестах, чтобы не ходить в сеть.
Widget createApp(SharedPreferences prefs, {ProductService? service}) {
  return MultiProvider(
    providers: [
      // ..load() — запрос к API стартует сразу при запуске
      ChangeNotifierProvider(
        create: (_) => ProductsProvider(service ?? ProductService())..load(),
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
    // read, а не watch: стартовый экран выбирается один раз
    final isRegistered = context.read<UserProvider>().isRegistered;
    // watch: при смене темы MaterialApp перестраивается.
    // Значение уже прочитано с диска в main(), поэтому нет "мигания" темы.
    final themeMode = context.watch<SettingsProvider>().themeMode;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Maison Margiela',
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: themeMode,
      // Чтобы в Chrome список можно было тянуть мышью (pull-to-refresh)
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: PointerDeviceKind.values.toSet(),
      ),
      home: isRegistered ? const RootScreen() : const RegistrationScreen(),
    );
  }
}
