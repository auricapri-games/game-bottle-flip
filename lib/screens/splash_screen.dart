import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_bottle_flip/ds/app_colors.dart';
import 'package:game_bottle_flip/screens/home_screen.dart';
import 'package:game_bottle_flip/widgets/gradient_background.dart';

/// Boot screen with a bouncing-mascot animation. Auto-routes to Home
/// after [_kSplashMs] ms unless the user taps to skip.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

const _kSplashMs = 1600;

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  Timer? _route;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
    _route = Timer(const Duration(milliseconds: _kSplashMs), _toHome);
  }

  void _toHome() {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
    );
  }

  @override
  void dispose() {
    _route?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: _toHome,
        child: GradientBackground(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _ctrl,
                  builder: (_, __) {
                    final t = Curves.easeOutBack.transform(_ctrl.value);
                    return Transform.scale(
                      scale: 0.4 + 0.6 * t,
                      child: Opacity(
                        opacity: _ctrl.value.clamp(0.0, 1.0),
                        child: Image.asset(
                          'assets/sprites/mascot.png',
                          width: 180,
                          filterQuality: FilterQuality.medium,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _ctrl,
                    curve: const Interval(0.5, 1, curve: Curves.easeOut),
                  ),
                  child: const Text(
                    'BOTTLE FLIP',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _ctrl,
                    curve: const Interval(0.7, 1, curve: Curves.easeOut),
                  ),
                  child: const Text(
                    'AURICAPRI GAMES',
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 12,
                      letterSpacing: 3.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
