import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/settings_provider.dart';
import 'cart_screen.dart';
import 'favorites_tab.dart';
import 'feed_tab.dart';
import 'profile_tab.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int index = 0;

  static const titles = ['Maison Margiela', 'Favorites', 'Profile'];

  @override
  Widget build(BuildContext context) {
    final darkMode = context.watch<SettingsProvider>().darkMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[index]),
        actions: [
          IconButton(
            tooltip: darkMode ? 'Light mode' : 'Dark mode',
            icon: Icon(darkMode ? Icons.light_mode : Icons.dark_mode_outlined),
            onPressed: () =>
                context.read<SettingsProvider>().setDarkMode(!darkMode),
          ),
          const CartButton(),
        ],
      ),
      // IndexedStack сохраняет состояние вкладок при переключении
      body: IndexedStack(
        index: index,
        children: const [FeedTab(), FavoritesTab(), ProfileTab()],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.view_list_outlined),
            label: 'Feed',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_border),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

/// Иконка корзины с бейджем. context.watch перестраивает только эту кнопку,
/// когда на любом другом экране меняется корзина.
class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CartProvider>().count;

    return IconButton(
      tooltip: 'Cart',
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => const CartScreen()),
      ),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.shopping_bag_outlined),
      ),
    );
  }
}
