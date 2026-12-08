import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load saved data before the first frame.
  final prefs = await SharedPreferences.getInstance();

  runApp(createApp(prefs));
}
