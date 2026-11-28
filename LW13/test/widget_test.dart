import 'package:flutter_test/flutter_test.dart';

import 'package:lw13_diary/models/diary_entry.dart';

void main() {
  test('coordinates are formatted with N/S and E/W', () {
    final entry = DiaryEntry(
      photoPath: 'photo.jpg',
      caption: 'Campus',
      latitude: 43.238949,
      longitude: 76.889709,
      time: DateTime(2026, 11, 24, 14, 30, 15),
    );

    expect(entry.coordinatesText, '43.2389° N, 76.8897° E');
  });

  test('south and west coordinates use S and W', () {
    final entry = DiaryEntry(
      photoPath: 'photo.jpg',
      caption: 'Test',
      latitude: -10.5,
      longitude: -20.25,
      time: DateTime(2026, 1, 2, 3, 4, 5),
    );

    expect(entry.coordinatesText, '10.5000° S, 20.2500° W');
  });

  test('time is formatted as yyyy-MM-dd HH:mm:ss', () {
    final entry = DiaryEntry(
      photoPath: 'photo.jpg',
      caption: 'Campus',
      latitude: 43.0,
      longitude: 76.0,
      time: DateTime(2026, 11, 24, 14, 30, 15),
    );

    expect(entry.formattedTime, '2026-11-24 14:30:15');
  });
}
