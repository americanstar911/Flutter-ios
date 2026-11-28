// One saved diary record: photo path, caption, coordinates and time.
class DiaryEntry {
  final String photoPath;
  final String caption;
  final double latitude;
  final double longitude;
  final DateTime time;

  DiaryEntry({
    required this.photoPath,
    required this.caption,
    required this.latitude,
    required this.longitude,
    required this.time,
  });

  // Example: 43.2389° N, 76.8897° E
  String get coordinatesText {
    final latLetter = latitude >= 0 ? 'N' : 'S';
    final lngLetter = longitude >= 0 ? 'E' : 'W';

    return '${latitude.abs().toStringAsFixed(4)}° $latLetter, '
        '${longitude.abs().toStringAsFixed(4)}° $lngLetter';
  }

  String get formattedTime => formatTime(time);
}

// Example: 2026-11-24 14:30:15
String formatTime(DateTime time) {
  String two(int number) => number.toString().padLeft(2, '0');

  return '${time.year}-${two(time.month)}-${two(time.day)} '
      '${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
}
