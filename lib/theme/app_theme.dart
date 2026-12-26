import 'package:flutter/material.dart';

class AppTheme {
  static const goldFocus = Color(0xFFFFC83D);
  static const accentPink = Color(0xFFE91E63);
  static const accentCyan = Color(0xFF00E5FF);
  static const successGreen = Color(0xFF10B981);

  // ثيم داكن (الافتراضي)
  static const bgDark = Color(0xFF0E0924);
  static const cardDark = Color(0xFF1A123B);
  static const borderDark = Color(0xFF33256B);

  // ثيم فاتح بنفس الألوان المميزة
  static const bgLight = Color(0xFFF3F1FA);
  static const cardLight = Color(0xFFFFFFFF);
  static const borderLight = Color(0xFFD8D0F0);

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bgDark,
    cardColor: cardDark,
    colorScheme: const ColorScheme.dark(
      primary: goldFocus,
      secondary: accentPink,
      surface: cardDark,
    ),
  );

  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: bgLight,
    cardColor: cardLight,
    colorScheme: const ColorScheme.light(
      primary: goldFocus,
      secondary: accentPink,
      surface: cardLight,
    ),
  );
}
