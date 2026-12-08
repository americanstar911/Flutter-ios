import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Все сохранённые данные читаются с диска до первого кадра
  final prefs = await SharedPreferences.getInstance();

  runApp(createApp(prefs));
}
