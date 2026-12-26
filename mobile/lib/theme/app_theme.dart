import 'package:flutter/material.dart';

/// मरून, भगवा व सोनेरी रंगांची थीम. लोगो assets/ मध्ये ठेवला जाईल.
class AppTheme {
  static const Color maroon = Color(0xFF7B1E1E);
  static const Color saffron = Color(0xFFE07A1F);
  static const Color gold = Color(0xFFD4AF37);
  static const Color cream = Color(0xFFFFF8EE);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: maroon,
      primary: maroon,
      secondary: saffron,
      tertiary: gold,
      surface: cream,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: cream,
      appBarTheme: const AppBarTheme(
        backgroundColor: maroon,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: saffron,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      cardTheme: CardThemeData(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        color: Colors.white,
      ),
    );
  }
}
