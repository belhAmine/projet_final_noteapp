import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService extends ChangeNotifier {
  static final ThemeService instance = ThemeService();

  static const String cle = 'notes_app_dark_mode';

  bool _modeSombre = false;

  bool get modeSombre => _modeSombre;

  ThemeMode get themeMode => _modeSombre ? ThemeMode.dark : ThemeMode.light;

  Future<void> charger() async {
    try {
      final prefs = SharedPreferencesAsync();

      _modeSombre = await prefs.getBool(cle) ?? false;
    } catch (_) {
      _modeSombre = false;
    }

    notifyListeners();
  }

  Future<void> changerTheme(bool valeur) async {
    _modeSombre = valeur;

    notifyListeners();

    final prefs = SharedPreferencesAsync();

    await prefs.setBool(cle, valeur);
  }

  Future<void> basculerTheme() async {
    await changerTheme(!_modeSombre);
  }
}
