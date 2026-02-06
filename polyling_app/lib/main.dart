import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:polyling_app/state/app_state.dart';
import 'package:polyling_app/ui/home_screen.dart';

void main() {
  runApp(const PolyLingApp());
}

class PolyLingApp extends StatelessWidget {
  const PolyLingApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF2B5BFF),
        secondary: Color(0xFFFF7A2E),
        surface: Colors.white,
        background: Color(0xFFF4F6FB),
      ),
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PolyLing',
      theme: baseTheme.copyWith(
        textTheme:
            GoogleFonts.spaceGroteskTextTheme(baseTheme.textTheme).copyWith(
          bodyMedium: GoogleFonts.dmSans(),
        ),
      ),
      home: HomeScreen(appState: AppState()),
    );
  }
}
