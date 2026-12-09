import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

class DonneesNotes {
  final List<Note> notes;
  final bool notifications;

  DonneesNotes({
    required this.notes,
    required this.notifications,
  });
}

class NoteService {
  final SharedPreferencesAsync prefs =
      SharedPreferencesAsync();

  static const String cle = 'notes_app_data';

  Future<void> attente = Future.value();

  // Sauvegarder les notes et les paramètres.
  Future<void> sauvegarder(
    List<Note> notes,
    bool notifications,
  ) {
    final donnees = {
      'notes': notes.map((note) => note.toJson()).toList(),
      'notifications': notifications,
    };

    final texteJson = jsonEncode(donnees);

    // Effectuer les sauvegardes dans le bon ordre.
    final operation = attente.then(
      (_) => prefs.setString(cle, texteJson),
    );

    attente = operation.then<void>(
      (_) {},
      onError: (Object erreur, StackTrace stack) {},
    );

    return operation;
  }

  // Charger les données sauvegardées.
  Future<DonneesNotes?> charger() async {
    final texteJson = await prefs.getString(cle);

    if (texteJson == null) {
      return null;
    }

    final donnees =
        jsonDecode(texteJson) as Map<String, dynamic>;

    final liste = donnees['notes'] as List;

    return DonneesNotes(
      notes: liste.map((element) {
        return Note.fromJson(
          Map<String, dynamic>.from(element as Map),
        );
      }).toList(),
      notifications: donnees['notifications'] as bool,
    );
  }
}