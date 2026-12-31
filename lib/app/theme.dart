import 'package:flutter/material.dart';

class ArthoTheme {
  static const navy = Color(0xFF0A192F);
  static const deepNavy = Color(0xFF112240);
  static const emerald = Color(0xFF10B981);
  static const gold = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);

  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navy,
        primaryColor: emerald,
        colorScheme: const ColorScheme.dark(
          primary: emerald,
          secondary: gold,
          surface: deepNavy,
          error: danger,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: deepNavy,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: emerald,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      );
}