 import 'package:flutter/material.dart';

/// Tema visual de la app: azul marino + dorado, look elegante.
/// Coherente con el logo (ver logo_elegante_1024.png).
class AppTheme {
  static const Color navy = Color(0xFF1B2A4A);
  static const Color navyDark = Color(0xFF0D1626);
  static const Color gold = Color(0xFFC9A227);
  static const Color goldLight = Color(0xFFE6C65C);
  static const Color cream = Color(0xFFF7F5F0);
  static const Color slate = Color(0xFF5F6B7A);

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: cream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: navy,
        primary: navy,
        secondary: gold,
        surface: cream,
        onPrimary: cream,
        onSecondary: navyDark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: navy,
        foregroundColor: cream,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: cream,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: navyDark, fontSize: 14),
        bodySmall: TextStyle(color: slate, fontSize: 12),
        titleMedium: TextStyle(color: navyDark, fontWeight: FontWeight.w600),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: navyDark,
          padding: const EdgeInsets.symmetric(vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: slate, width: 0.6),
        ),
        labelStyle: const TextStyle(color: slate),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFE3E0D8), width: 0.6),
        ),
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFFE3E0D8)),
    );
  }

  /// Color para resaltar el valor "ganador" en la tabla de comparación.
  static const Color winner = gold;
  static const Color winnerBackground = Color(0xFFFBF1D8);
}