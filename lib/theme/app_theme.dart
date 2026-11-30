import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const purple = Color(0xff6a2bd9);
  static const darkPurple = Color(0xff4a1ba8);
  static const green = Color(0xff1e9e57);
  static const background = Color(0xfff7f5fe);
  static const ink = Color(0xff1e1b2e);
  static const muted = Color(0xff6b6880);
  static const gap = 16.0;
  static const gutter = 20.0;
  static const radius = 22.0;

  static ThemeData get light {
    final base = ThemeData(
      fontFamily: 'Plus Jakarta Sans',
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      colorScheme: ColorScheme.fromSeed(seedColor: purple).copyWith(
        primary: purple,
        onPrimary: Colors.white,
        surface: Colors.white,
        onSurface: ink,
        onSurfaceVariant: muted,
      ),
      scaffoldBackgroundColor: background,
      brightness: Brightness.light,
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shadowColor: purple.withValues(alpha: .12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xffded8ec)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(56, 56),
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: ink,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: Color(0xffeee5ff),
      ),
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
    );
  }
}
