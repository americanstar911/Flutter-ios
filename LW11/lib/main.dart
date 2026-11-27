import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notes_screen.dart';
import 'storage_keys.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // read the saved theme before runApp, so there is no white flash
  final prefs = await SharedPreferences.getInstance();
  final bool isDark = prefs.getBool(darkModeKey) ?? false;

  runApp(MyApp(prefs: prefs, startDark: isDark));
}

class MyApp extends StatefulWidget {
  final SharedPreferences prefs;
  final bool startDark;

  const MyApp({super.key, required this.prefs, required this.startDark});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool isDark;

  @override
  void initState() {
    super.initState();
    isDark = widget.startDark;
  }

  Future<void> changeTheme(bool value) async {
    setState(() {
      isDark = value;
    });
    await widget.prefs.setBool(darkModeKey, value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Notes Vault',
      theme: ThemeData(colorSchemeSeed: Colors.blueGrey, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.blueGrey,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: NotesScreen(
        prefs: widget.prefs,
        isDark: isDark,
        onThemeChanged: changeTheme,
      ),
    );
  }
}
