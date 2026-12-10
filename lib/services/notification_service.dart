import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_notification.dart';

class NotificationService extends ChangeNotifier {
  final SharedPreferencesAsync prefs =
      SharedPreferencesAsync();

  static const String cle = 'notes_app_notifications';

  final List<AppNotification> _notifications = [];

  Future<void> _attente = Future.value();

  bool erreurSauvegarde = false;

  List<AppNotification> get notifications =>
      List.unmodifiable(_notifications);

  int get nombreNonLues {
    return _notifications.where((n) => !n.lue).length;
  }

  Future<void> charger() async {
    final texte = await prefs.getString(cle);

    if (texte != null) {
      final liste = jsonDecode(texte) as List;

      _notifications
        ..clear()
        ..addAll(
          liste.map(
            (element) => AppNotification.fromJson(
              Map<String, dynamic>.from(element as Map),
            ),
          ),
        );
    }

    notifyListeners();
  }

  Future<void> sauvegarder() {
    final texte = jsonEncode(
      _notifications.map((n) => n.toJson()).toList(),
    );

    _attente = _attente.then((_) async {
      try {
        await prefs.setString(cle, texte);
        erreurSauvegarde = false;
      } catch (_) {
        erreurSauvegarde = true;
      }

      notifyListeners();
    });

    return _attente;
  }

  Future<void> ajouter({
    required String titre,
    required String message,
    required String type,
  }) async {
    _notifications.insert(
      0,
      AppNotification(
        titre: titre,
        message: message,
        type: type,
        date: DateTime.now(),
      ),
    );

    // Limiter l'historique aux 100 dernieres activites.
    if (_notifications.length > 100) {
      _notifications.removeLast();
    }

    notifyListeners();

    await sauvegarder();
  }

  Future<void> marquerCommeLue(
    AppNotification notification,
  ) async {
    notification.lue = true;

    notifyListeners();

    await sauvegarder();
  }

  Future<void> toutMarquerCommeLu() async {
    for (final notification in _notifications) {
      notification.lue = true;
    }

    notifyListeners();

    await sauvegarder();
  }

  Future<void> toutEffacer() async {
    _notifications.clear();

    notifyListeners();

    await sauvegarder();
  }
}