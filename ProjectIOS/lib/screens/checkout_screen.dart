import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/delivery.dart';
import '../models/order.dart';
import '../providers/cart_provider.dart';
import '../providers/orders_provider.dart';
import '../providers/user_provider.dart';
import '../utils/format.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final cityCtrl = TextEditingController();
  final streetCtrl = TextEditingController();
  final aptCtrl = TextEditingController();

  int methodIndex = 0;
  int pickupPointIndex = 0;
  bool usePoints = false;
  bool saveDetails = true;
  bool placing = false;

  DeliveryMethod get method => deliveryMethods[methodIndex];

  @override
  void initState() {
    super.initState();
    // Prefill from the previous order.
    final user = context.read<UserProvider>();
    nameCtrl.text = user.deliveryField('name');
    phoneCtrl.text = user.deliveryField('phone');
    cityCtrl.text = user.deliveryField('city');
    streetCtrl.text = user.deliveryField('street');
    aptCtrl.text = user.deliveryField('apt');
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    cityCtrl.dispose();
    streetCtrl.dispose();
    aptCtrl.dispose();
    super.dispose();
  }

  Future<void> submit(int deliveryPrice, int pointsUsed) async {
    if (!formKey.currentState!.validate()) return;
    setState(() => placing = true);

    final cart = context.read<CartProvider>();
    final m = method;
    final name = nameCtrl.text.trim();
    final phone = phoneCtrl.text.trim();
    final city = cityCtrl.text.trim();
    final street = streetCtrl.text.trim();
    final apt = aptCtrl.text.trim();

    String addressText;
    if (m.isPickup) {
      addressText = pickupPoints[pickupPointIndex];
    } else {
      addressText = '$city, $street';
      if (apt.isNotEmpty) addressText += ', $apt';
    }

    if (saveDetails) {
      final details = {'name': name, 'phone': phone};
      if (!m.isPickup) {
        details['city'] = city;
        details['street'] = street;
        details['apt'] = apt;
      }
      await context.read<UserProvider>().saveDelivery(details);
    }
    if (!mounted) return;

    // Copy cart items into the order.
    final lines = cart.items.map((i) {
      return OrderLine(
        name: i.product.name,
        size: i.size,
        quantity: i.quantity,
        price: i.product.price,
      );
    }).toList();

    final order = await context.read<OrdersProvider>().place(
      lines: lines,
      delivery: m.name,
      deliveryPrice: deliveryPrice,
      pointsUsed: pointsUsed,
      subtotal: cart.subtotal,
      address: addressText,
      contact: '$name, $phone',
      isPickup: m.isPickup,
      eta: DateTime.now().add(Duration(days: m.maxDays)),
    );
    cart.clear();

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => OrderSuccessScreen(order: order)),
    );
  }

  Widget _title(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? Function(String?)? validator,
    TextInputType? type,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(labelText: label),
        validator: validator,
      ),
    );
  }

  /// Returns [message] if the text is shorter than [min] characters.
  String? _checkLength(String? value, int min, String message) {
    if (value == null || value.trim().length < min) return message;
    return null;
  }

  String? _checkPhone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return 'Enter a valid phone number';
    return null;
  }

  Widget _methodTile(int i, double subtotal) {
    final m = deliveryMethods[i];
    final price = m.priceFor(subtotal);

    var subtitle = m.etaLabel();
    if (m.freeOverThreshold) subtitle += ' · free over \$$freeDeliveryFrom';

    return _ChoiceTile(
      selected: methodIndex == i,
      title: m.name,
      subtitle: subtitle,
      trailing: price == 0 ? 'Free' : '\$$price',
      onTap: () => setState(() => methodIndex = i),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      fontSize: bold ? 18 : 14,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = method;
    final cart = context.watch<CartProvider>();
    final points = context.watch<OrdersProvider>().points;
    final deliveryPrice = m.priceFor(cart.subtotal);
    final pointsUsed = usePoints ? math.min(points, cart.subtotal.floor()) : 0;
    final total = cart.subtotal + deliveryPrice - pointsUsed;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              key: formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _title('DELIVERY METHOD'),
                  for (var i = 0; i < deliveryMethods.length; i++)
                    _methodTile(i, cart.subtotal),
                  const SizedBox(height: 16),
                  if (m.isPickup) ...[
                    _title('PICKUP POINT'),
                    for (var i = 0; i < pickupPoints.length; i++)
                      _ChoiceTile(
                        selected: pickupPointIndex == i,
                        title: pickupPoints[i],
                        subtitle: 'Open daily 10:00-20:00',
                        onTap: () => setState(() => pickupPointIndex = i),
                      ),
                  ] else ...[
                    _title('ADDRESS'),
                    _field(
                      cityCtrl,
                      'City',
                      validator: (v) => _checkLength(v, 2, 'Enter a city'),
                    ),
                    _field(
                      streetCtrl,
                      'Street and house',
                      validator: (v) =>
                          _checkLength(v, 3, 'Enter a street and house'),
                    ),
                    _field(aptCtrl, 'Apartment / office (optional)'),
                  ],
                  const SizedBox(height: 8),
                  _title('CONTACT'),
                  _field(
                    nameCtrl,
                    'Recipient name',
                    validator: (v) => _checkLength(v, 2, 'Enter a name'),
                  ),
                  _field(
                    phoneCtrl,
                    'Phone',
                    type: TextInputType.phone,
                    validator: _checkPhone,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Save details for next time'),
                    value: saveDetails,
                    onChanged: (v) => setState(() => saveDetails = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Use loyalty points ($points)'),
                    subtitle: const Text('1 point = \$1 discount'),
                    value: usePoints,
                    onChanged: points == 0
                        ? null
                        : (v) => setState(() => usePoints = v),
                  ),
                  const Divider(height: 32),
                  _row('Subtotal', formatPrice(cart.subtotal)),
                  _row(
                    'Delivery',
                    deliveryPrice == 0 ? 'Free' : '\$$deliveryPrice',
                  ),
                  if (pointsUsed > 0) _row('Points', '-\$$pointsUsed'),
                  _row('Total', formatPrice(total), bold: true),
                  const SizedBox(height: 4),
                  Text(
                    '${m.etaLabel()}  ·  you will earn '
                    '${(total * 0.05).floor()} points',
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: placing
                          ? null
                          : () => submit(deliveryPrice, pointsUsed),
                      child: Text(placing ? 'Placing order...' : 'Place order'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  final bool selected;
  final String title;
  final String subtitle;
  final String? trailing;
  final VoidCallback onTap;

  const _ChoiceTile({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? colors.onSurface : colors.outline,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) Text(trailing!),
            ],
          ),
        ),
      ),
    );
  }
}
