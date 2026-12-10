import 'package:flutter/material.dart';

import '../services/theme_service.dart';

class AdaptiveColors {
  static bool get sombre => ThemeService.instance.modeSombre;

  static Color get background =>
      sombre ? const Color(0xFF111827) : const Color(0xFFF5F3FC);

  static Color get surface => sombre ? const Color(0xFF1F2937) : Colors.white;

  static Color get surfaceSecondaire =>
      sombre ? const Color(0xFF293548) : const Color(0xFFF0ECFF);

  static Color get text =>
      sombre ? const Color(0xFFF8FAFC) : const Color(0xFF1C2540);

  static Color get secondary =>
      sombre ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

  static Color get bordure =>
      sombre ? const Color(0xFF374151) : const Color(0xFFECEAF5);

  static Color get primary =>
      sombre ? const Color(0xFFA78BFA) : const Color(0xFF6D5CE8);
}
