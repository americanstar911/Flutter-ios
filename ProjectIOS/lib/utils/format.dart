/// $1050 для целых цен, $1050.50 — если есть копейки.
String formatPrice(num value) =>
    value % 1 == 0 ? '\$${value.toInt()}' : '\$${value.toStringAsFixed(2)}';

String formatDay(DateTime d) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${d.day} ${months[d.month - 1]}';
}
