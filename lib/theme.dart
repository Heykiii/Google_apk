import 'package:flutter/material.dart';

/// Black + yellow only, matching the reference screenshot.
class AppColors {
  static const yellow = Color(0xFFE9B840);
  static const yellowDeep = Color(0xFFC99A2E);
  static const black = Color(0xFF000000); // pure black = OLED battery saving
  static const panel = Color(0xFF1A1916);
  static const tileTop = Color(0xFF4A4229);
  static const tileBottom = Color(0xFF26241F);
  static const pill = Color(0xFF3A3833);
  static const text = Color(0xFFF2EFE6);
  static const muted = Color(0xFF8C8778);
  static const ink = Color(0xFF111111); // text on yellow
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.black,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.yellow,
      surface: AppColors.panel,
      onSurface: AppColors.text,
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(
          fontSize: 84, fontWeight: FontWeight.w800, color: AppColors.ink, letterSpacing: -2, height: 1),
      titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.ink),
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.text),
      bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.text),
      bodySmall: TextStyle(fontSize: 12, color: AppColors.muted),
    ),
  );
}
