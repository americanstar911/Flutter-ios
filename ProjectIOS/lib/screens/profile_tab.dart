import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../providers/orders_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/user_provider.dart';
import 'login_screen.dart';
import 'orders_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'You can log in again with your email and password.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await context.read<UserProvider>().logout();
    if (!context.mounted) return;

    // Close all screens and show the login screen.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final orders = context.watch<OrdersProvider>();
    final settings = context.watch<SettingsProvider>();
    final favorites = context.watch<FavoritesProvider>();
    final colors = Theme.of(context).colorScheme;
    final name = user.name;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: CircleAvatar(
            radius: 40,
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: const TextStyle(fontSize: 32),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 24),
        ListTile(
          leading: const Icon(Icons.email_outlined),
          title: Text(user.email),
        ),
        ListTile(
          leading: const Icon(Icons.badge_outlined),
          title: Text(user.role),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: colors.onSurface),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'LOYALTY',
                    style: TextStyle(letterSpacing: 2, fontSize: 12),
                  ),
                  Text(
                    orders.levelName.toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${orders.points} points',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: orders.progress, minHeight: 6),
              const SizedBox(height: 8),
              Text(
                orders.isMaxLevel
                    ? 'Highest level reached'
                    : '${orders.pointsToNext} points to ${orders.nextLevelName}',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(Icons.receipt_long_outlined),
          title: const Text('Order history'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const OrdersScreen()),
          ),
        ),
        const Divider(),
        SwitchListTile(
          title: const Text('Dark mode'),
          value: settings.darkMode,
          onChanged: (value) =>
              context.read<SettingsProvider>().setDarkMode(value),
        ),
        SwitchListTile(
          title: const Text('Notifications'),
          subtitle: const Text('Pop-ups: added to cart, order status'),
          value: settings.notifications,
          onChanged: (value) =>
              context.read<SettingsProvider>().setNotifications(value),
        ),
        ListTile(
          leading: const Icon(Icons.bookmark_border),
          title: Text('Saved items: ${favorites.items.length}'),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () => context.read<FavoritesProvider>().clear(),
          child: const Text('Clear favorites'),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () => _logout(context),
          icon: const Icon(Icons.logout),
          label: const Text('Log out'),
        ),
      ],
    );
  }
}
