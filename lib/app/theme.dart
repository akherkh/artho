import 'package:flutter/material.dart';

class ArthoTheme {
  static const navy = Color(0xFF0A192F);
  static const emerald = Color(0xFF10B981);
  static const gold = Color(0xFFF59E0B);

  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navy,
        primaryColor: emerald,
        colorScheme: const ColorScheme.dark(
          primary: emerald,
          secondary: gold,
          surface: Color(0xFF112240),
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
              fontWeight: FontWeight.bold, color: Colors.white),
          bodyLarge: TextStyle(color: Colors.white70),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: emerald,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        ),
      );
}