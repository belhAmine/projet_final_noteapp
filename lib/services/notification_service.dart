import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/app_notification.dart';
import 'user_storage.dart';

class NotificationService extends ChangeNotifier {
  final UserStorage stockage;

  NotificationService({UserStorage? stockage})
    : stockage = stockage ?? UserStorage.current();

  static const String cle = 'notes_app_notifications';

  final List<AppNotification> _notifications = [];

  Future<void> _attente = Future.value();

  bool erreurSauvegarde = false;
  bool _ferme = false;

  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get nombreNonLues {
    return _notifications.where((n) => !n.lue).length;
  }

  void actualiser() {
    if (!_ferme) notifyListeners();
  }

  Future<void> charger() async {
    final texte = await stockage.getString(cle);

    if (_ferme) return;

    _notifications.clear();

    if (texte != null) {
      final liste = jsonDecode(texte) as List;

      _notifications.addAll(
        liste.map(
          (element) => AppNotification.fromJson(
            Map<String, dynamic>.from(element as Map),
          ),
        ),
      );
    }

    actualiser();
  }

  Future<void> sauvegarder() {
    final texte = jsonEncode(_notifications.map((n) => n.toJson()).toList());

    _attente = _attente.then((_) async {
      try {
        await stockage.setString(cle, texte);

        erreurSauvegarde = false;
      } catch (_) {
        erreurSauvegarde = true;
      }

      actualiser();
    });

    return _attente;
  }

  Future<void> ajouter({
    required String titre,
    required String message,
    required String type,
  }) async {
    if (_ferme) return;

    _notifications.insert(
      0,
      AppNotification(
        titre: titre,
        message: message,
        type: type,
        date: DateTime.now(),
      ),
    );

    // Garder les 100 dernieres notifications.
    if (_notifications.length > 100) {
      _notifications.removeLast();
    }

    actualiser();

    await sauvegarder();
  }

  Future<void> marquerCommeLue(AppNotification notification) async {
    if (_ferme) return;

    notification.lue = true;

    actualiser();

    await sauvegarder();
  }

  Future<void> toutMarquerCommeLu() async {
    if (_ferme) return;

    for (final notification in _notifications) {
      notification.lue = true;
    }

    actualiser();

    await sauvegarder();
  }

  Future<void> toutEffacer() async {
    if (_ferme) return;

    _notifications.clear();

    actualiser();

    await sauvegarder();
  }

  @override
  void dispose() {
    _ferme = true;

    super.dispose();
  }
}
