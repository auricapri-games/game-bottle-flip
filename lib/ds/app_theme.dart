import 'package:flutter/material.dart';
import 'package:game_bottle_flip/ds/app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData build() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: AppColors.primary,
        onPrimary: AppColors.background,
        secondary: AppColors.secondary,
        onSecondary: AppColors.background,
        tertiary: AppColors.text,
        onTertiary: AppColors.background,
        error: Color(0xFFE57373),
        onError: AppColors.background,
        surface: AppColors.background,
        onSurface: AppColors.text,
        surfaceContainerHigh: AppColors.backgroundAlt,
        surfaceContainerHighest: AppColors.accent,
        outline: AppColors.secondary,
        outlineVariant: AppColors.accent,
      ),
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'monospace',
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
      ),
    );
  }
}
