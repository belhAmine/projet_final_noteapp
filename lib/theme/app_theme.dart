import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF6D5CE8);
  static const Color background = Color(0xFFF7F8FD);
  static const Color textColor = Color(0xFF1C2540);
  static const Color secondary = Color(0xFF8791A8);

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
    ),
  );
}