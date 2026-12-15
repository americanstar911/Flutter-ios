import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/settings_provider.dart';
import '../utils/format.dart';

class TrackingScreen extends StatefulWidget {
  final Order order;

  const TrackingScreen({super.key, required this.order});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  Timer? timer;
  int lastStep = 0;

  @override
  void initState() {
    super.initState();
    lastStep = widget.order.stepAt(DateTime.now());
    // Check the status every second.
    timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final order = widget.order;
    final now = DateTime.now();
    final step = order.stepAt(now);

    if (step != lastStep) {
      lastStep = step;
      if (context.read<SettingsProvider>().notifications) {
        final messenger = ScaffoldMessenger.of(context);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 2),
            content: Text('Order ${order.id}: ${order.steps[step]}'),
          ),
        );
      }
    }

    if (order.isFinishedAt(now)) timer?.cancel();
    setState(() {});
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  IconData _stepIcon(int i, int current, bool finished) {
    if (i < current) return Icons.check_circle;
    if (i == current && finished) return Icons.check_circle;
    if (i == current) return Icons.radio_button_checked;
    return Icons.radio_button_unchecked;
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final now = DateTime.now();
    final current = order.stepAt(now);
    final finished = order.isFinishedAt(now);
    final colors = Theme.of(context).colorScheme;
    final muted = TextStyle(color: colors.onSurfaceVariant);

    return Scaffold(
      appBar: AppBar(title: const Text('Tracking')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order ${order.id}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(order.steps[current].toUpperCase()),
                const SizedBox(height: 4),
                Text(
                  order.isPickup
                      ? 'Ready by ${formatDay(order.eta)}'
                      : 'Estimated arrival: ${formatDay(order.eta)}',
                  style: muted,
                ),
                const SizedBox(height: 24),
                for (var i = 0; i < order.steps.length; i++)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Icon(
                            _stepIcon(i, current, finished),
                            color: i <= current
                                ? colors.onSurface
                                : colors.outline,
                          ),
                          if (i < order.steps.length - 1)
                            Container(
                              width: 2,
                              height: 32,
                              color: i < current
                                  ? colors.onSurface
                                  : colors.outlineVariant,
                            ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          order.steps[i],
                          style: TextStyle(
                            fontWeight: i == current
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: i <= current
                                ? colors.onSurface
                                : colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                const Divider(height: 32),
                Text('Delivery: ${order.delivery}'),
                const SizedBox(height: 4),
                Text(
                  '${order.isPickup ? 'Pickup point' : 'Address'}: ${order.address}',
                ),
                if (order.contact.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('Contact: ${order.contact}'),
                ],
                const SizedBox(height: 4),
                Text('Total: ${formatPrice(order.total)}'),
                const SizedBox(height: 16),
                Text(
                  'Demo mode: the status advances every '
                  '${Order.stepSeconds} seconds.',
                  style: muted.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
