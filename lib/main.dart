import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);
final ValueNotifier<Color> seedColorNotifier = ValueNotifier<Color>(Colors.deepPurpleAccent);

void main() => runApp(const AuraLiftsApp());

class AuraLiftsApp extends StatelessWidget {
  const AuraLiftsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, mode, __) {
        return ValueListenableBuilder<Color>(
          valueListenable: seedColorNotifier,
          builder: (_, seedColor, __) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: "Aura Lifts",
              themeMode: mode,
              theme: ThemeData(
                useMaterial3: true,
                brightness: Brightness.light,
                colorSchemeSeed: seedColor,
                scaffoldBackgroundColor: Colors.grey.shade50,
              ),
              darkTheme: ThemeData(
                useMaterial3: true,
                brightness: Brightness.dark,
                colorSchemeSeed: seedColor,
                scaffoldBackgroundColor: const Color(0xFF121212),
              ),
              home: const HomeScreen(),
            );
          },
        );
      },
    );
  }
}