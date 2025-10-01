import 'package:flutter/material.dart';

class AppTheme {
  static const Color neonGold = Color(0xFFFFD700);
  static const Color royalPurple = Color(0xFF7B3FF2);
  static const Color darkPurple = Color(0xFF2D1B4E);
  static const Color deepPurple = Color(0xFF1A0B2E);
  static const Color accentGold = Color(0xFFFFA500);

  static const Color whotGreen = Color(0xFF0B6623);
  static const Color whotDarkGreen = Color(0xFF084A1A);
  
  static const Color ludoRed = Color(0xFFDC143C);
  static const Color ludoBlue = Color(0xFF4169E1);
  static const Color ludoGreen = Color(0xFF228B22);
  static const Color ludoYellow = Color(0xFFFFD700);
  static const Color ludoCream = Color(0xFFF5E6D3);
  
  static const Color chessLight = Color(0xFFF0D9B5);
  static const Color chessDark = Color(0xFFB58863);
  static const Color chessFrame = Color(0xFF4A2511);
  
  static const Color draftRed = Color(0xFFDC143C);
  static const Color draftBlack = Color(0xFF1C1C1C);
  static const Color draftWood = Color(0xFF3E2723);
  static const Color draftMaple = Color(0xFFDEB887);
  static const Color draftMahogany = Color(0xFF8B4513);
  
  static const Color triviaPurple = Color(0xFF4C1D95);
  static const Color triviaDeepPurple = Color(0xFF2E1065);
  static const Color triviaGold = Color(0xFFFFD700);
  
  static const Color ticTacPink = Color(0xFFEC4899);
  static const Color ticTacBlue = Color(0xFF06B6D4);
  static const Color ticTacIndigo = Color(0xFF4338CA);
  static const Color ticTacLavender = Color(0xFFE0E7FF);
  static const Color ticTacSoftLavender = Color(0xFFC7D2FE);
  
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: deepPurple,
      primaryColor: royalPurple,
      colorScheme: ColorScheme.dark(
        primary: royalPurple,
        secondary: neonGold,
        surface: darkPurple,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: darkPurple,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: neonGold,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: royalPurple,
          foregroundColor: neonGold,
          padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 8,
        ),
      ),
      cardTheme: CardThemeData(
        color: darkPurple,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: royalPurple.withValues(alpha: 0.3), width: 1),
        ),
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          color: neonGold,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: neonGold,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: TextStyle(
          color: Colors.white,
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          color: Colors.white70,
          fontSize: 14,
        ),
      ),
    );
  }
}
