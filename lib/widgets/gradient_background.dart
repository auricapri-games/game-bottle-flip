import 'package:flutter/material.dart';
import 'package:game_bottle_flip/ds/app_colors.dart';

/// Full-screen gradient background. Used by every screen so they share
/// the same retro-8bit look (Game Boy green, deep → mid).
class GradientBackground extends StatelessWidget {
  const GradientBackground({required this.child, super.key, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topCenter,
          radius: 1.4,
          colors: [
            AppColors.backgroundAlt,
            AppColors.background,
          ],
          stops: [0.0, 0.95],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: padding ?? const EdgeInsets.all(20),
          child: child,
        ),
      ),
    );
  }
}
