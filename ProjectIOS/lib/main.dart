import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/registration_screen.dart';
import 'screens/root_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = SharedPreferencesAsync();
  final isRegistered =
      await preferences.getBool('registration_complete') ?? false;

  runApp(Lab5App(isRegistered: isRegistered));
}

class Lab5App extends StatelessWidget {
  final bool isRegistered;

  const Lab5App({super.key, this.isRegistered = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Maison Margiela',
      theme: buildTheme(Brightness.light),
      home: isRegistered
          ? const RootScreen()
          : Builder(
              builder: (context) {
                return RegistrationScreen(
                  onRegistered: (name, email, role) async {
                    final preferences = SharedPreferencesAsync();

                    await preferences.setString('profile_name', name);
                    await preferences.setString('profile_email', email);
                    await preferences.setString('profile_role', role);
                    await preferences.setBool('registration_complete', true);

                    if (!context.mounted) return;

                    await showDialog<void>(
                      context: context,
                      barrierDismissible: false,
                      builder: (dialogContext) {
                        return AlertDialog(
                          scrollable: true,
                          title: const Text('Registration successful'),
                          content: Text(
                            'Your profile has been saved.\n\n'
                            'Full Name: $name\n'
                            'Email: $email\n'
                            'Role: $role',
                          ),
                          actionsPadding: const EdgeInsets.fromLTRB(
                            24,
                            0,
                            24,
                            20,
                          ),
                          actions: [
                            FilledButton(
                              onPressed: () {
                                Navigator.of(dialogContext).pop();
                              },
                              child: const Text('Continue'),
                            ),
                          ],
                        );
                      },
                    );

                    if (!context.mounted) return;

                    Navigator.of(context).pushAndRemoveUntil<void>(
                      MaterialPageRoute<void>(
                        builder: (context) => const RootScreen(),
                      ),
                      (route) => false,
                    );
                  },
                );
              },
            ),
    );
  }
}
