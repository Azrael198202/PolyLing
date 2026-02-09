import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:polyling_app/state/app_state.dart';
import 'package:polyling_app/state/app_state_scope.dart';
import 'package:polyling_app/ui/menu_screen.dart';
import 'package:polyling_app/ui/onboarding_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const AppStateRoot());
}

class PolyLingApp extends StatelessWidget {
  const PolyLingApp({super.key});

  static final AppState _appState = AppState();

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
      home: const AppRoot(),
    );
  }
}

class AppStateRoot extends StatelessWidget {
  const AppStateRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      appState: PolyLingApp._appState,
      child: const PolyLingApp(),
    );
  }
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  late final Future<bool> _seenFuture = _loadSeen();
  bool _proLoaded = false;

  Future<bool> _loadSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('seen_onboarding') ?? false;
  }

  Future<void> _setSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seen_onboarding', true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_proLoaded) {
      _proLoaded = true;
      AppStateScope.of(context).loadProStatus();
    }
    return FutureBuilder<bool>(
      future: _seenFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }
        final seen = snapshot.data ?? false;
        if (!seen) {
          return OnboardingScreen(
            onContinue: () async {
              await _setSeen();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const MenuScreen()),
                );
              }
            },
          );
        }
        return const MenuScreen();
      },
    );
  }
}
