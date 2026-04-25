import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:game_bottle_flip/ds/app_theme.dart';
import 'package:game_bottle_flip/screens/splash_screen.dart';

void main() {
  runApp(const GameBottleFlipApp());
}

class GameBottleFlipApp extends StatelessWidget {
  const GameBottleFlipApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bottle Flip',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: const _Boot(),
    );
  }
}

/// Wraps the splash screen so we can prompt for ad consent on first
/// launch (required by AdMob + LGPD/GDPR).
class _Boot extends StatefulWidget {
  const _Boot();

  @override
  State<_Boot> createState() => _BootState();
}

class _BootState extends State<_Boot> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      try {
        await ConsentService.load();
        if (!mounted) return;
        await ConsentService.ensureConsent(context);
      } on Object {
        // Consent service is best-effort: a missing platform plugin (web,
        // tests) shouldn't block the rest of the app.
      }
    });
  }

  @override
  Widget build(BuildContext context) => const SplashScreen();
}
