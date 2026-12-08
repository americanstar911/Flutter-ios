import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/orders_provider.dart';
import '../utils/format.dart';
import 'tracking_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order history')),
      body: Builder(
        builder: (context) {
          final list = context.watch<OrdersProvider>().orders;

          if (list.isEmpty) {
            return const Center(child: Text('No orders yet.'));
          }

          final now = DateTime.now();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final o in list)
                ExpansionTile(
                  title: Text('${o.id}  •  ${formatPrice(o.total)}'),
                  subtitle: Text('${o.dateLabel}  •  ${o.statusAt(now)}'),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  expandedAlignment: Alignment.centerLeft,
                  children: [
                    for (final l in o.lines)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${l.name} (size ${l.size}) x${l.quantity}',
                              ),
                            ),
                            Text(formatPrice(l.price * l.quantity)),
                          ],
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text('Delivery: ${o.delivery}'),
                    Text(
                      '${o.isPickup ? 'Pickup point' : 'Address'}: ${o.address}',
                    ),
                    if (o.contact.isNotEmpty) Text('Contact: ${o.contact}'),
                    if (o.discount > 0) Text('Points used: -\$${o.discount}'),
                    Text('Points earned: +${o.pointsEarned}'),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => TrackingScreen(order: o),
                        ),
                      ),
                      icon: const Icon(Icons.local_shipping_outlined),
                      label: const Text('Track order'),
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}
