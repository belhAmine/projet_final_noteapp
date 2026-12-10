import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/reminder.dart';
import 'notification_service.dart';
import 'note_service.dart';

class ReminderService extends ChangeNotifier {
  final SharedPreferencesAsync prefs =
      SharedPreferencesAsync();

  final NotificationService notificationService;

  final NoteService noteService = NoteService();

  ReminderService({
    required this.notificationService,
  });

  static const String cle = 'notes_app_reminders';

  final List<Reminder> _rappels = [];

  Timer? timer;

  bool verification = false;
  bool erreur = false;
  bool ferme = false;

  List<Reminder> get rappels =>
      List.unmodifiable(_rappels);

  int get nombreActifs =>
      _rappels.where((r) => !r.termine).length;

  Future<void> charger() async {
    final texte = await prefs.getString(cle);

    if (ferme) return;

    _rappels.clear();

    if (texte != null) {
      final liste = jsonDecode(texte) as List;

      _rappels.addAll(
        liste.map(
          (element) => Reminder.fromJson(
            Map<String, dynamic>.from(element as Map),
          ),
        ),
      );
    }

    notifyListeners();

    timer?.cancel();

    timer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => verifierRappels(),
    );

    await verifierRappels();
  }

  Future<void> sauvegarder() async {
    final texte = jsonEncode(
      _rappels.map((r) => r.toJson()).toList(),
    );

    await prefs.setString(cle, texte);
  }

  Future<void> ajouter(Reminder rappel) async {
    if (verification || ferme) return;

    _rappels.add(rappel);

    _rappels.sort(
      (a, b) => a.date.compareTo(b.date),
    );

    try {
      await sauvegarder();
    } catch (_) {
      _rappels.remove(rappel);
      rethrow;
    }

    if (!ferme) notifyListeners();
  }

  Future<void> supprimer(int id) async {
    if (verification || ferme) return;

    final anciens = List<Reminder>.from(_rappels);

    _rappels.removeWhere((rappel) => rappel.id == id);

    try {
      await sauvegarder();
    } catch (_) {
      _rappels
        ..clear()
        ..addAll(anciens);
      rethrow;
    }

    if (!ferme) notifyListeners();
  }

  Future<void> verifierRappels() async {
    if (verification || ferme) return;

    verification = true;

    try {
      final donnees = await noteService.charger();

      if (ferme || donnees == null) return;

      final maintenant = DateTime.now();

      bool modification = false;

      for (final rappel in List<Reminder>.from(_rappels)) {
        if (ferme) return;

        if (rappel.termine) continue;

        final notes = donnees.notes.where(
          (note) => note.id == rappel.noteId,
        );

        // Annuler le rappel si la note a ete supprimee.
        if (notes.isEmpty) {
          rappel.termine = true;
          modification = true;
          continue;
        }

        if (!donnees.notifications) continue;

        if (!rappel.date.isAfter(maintenant)) {
          await notificationService.ajouter(
            titre: 'Rappel important',
            message: 'N\'oublie pas : ${notes.first.titre}',
            type: 'rappel',
          );

          rappel.termine = true;
          modification = true;
        }
      }

      if (modification) {
        await sauvegarder();
      }

      erreur = false;
    } catch (_) {
      erreur = true;
    } finally {
      verification = false;

      if (!ferme) notifyListeners();
    }
  }

  @override
  void dispose() {
    ferme = true;
    timer?.cancel();
    super.dispose();
  }
}