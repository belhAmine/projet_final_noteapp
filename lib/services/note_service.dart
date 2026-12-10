import 'dart:convert';

import '../models/note.dart';
import 'user_storage.dart';

class DonneesNotes {
  final List<Note> notes;
  final bool notifications;

  DonneesNotes({required this.notes, required this.notifications});
}

class NoteService {
  final UserStorage stockage;

  NoteService({UserStorage? stockage})
    : stockage = stockage ?? UserStorage.current();

  static const String cle = 'notes_app_data';

  Future<void> attente = Future.value();

  // CONVERTIR LES DONNEES JSON
  DonneesNotes convertir(String texteJson) {
    final donnees = jsonDecode(texteJson) as Map<String, dynamic>;

    final liste = donnees['notes'] as List;

    return DonneesNotes(
      notes: liste.map((element) {
        return Note.fromJson(Map<String, dynamic>.from(element as Map));
      }).toList(),

      notifications: donnees['notifications'] as bool,
    );
  }

  // SAUVEGARDER LES NOTES
  Future<void> sauvegarder(List<Note> notes, bool notifications) {
    final donnees = {
      'notes': notes.map((note) => note.toJson()).toList(),

      'notifications': notifications,
    };

    final texteJson = jsonEncode(donnees);

    final operation = attente.then((_) => stockage.setString(cle, texteJson));

    attente = operation.then<void>(
      (_) {},
      onError: (Object erreur, StackTrace stack) {},
    );

    return operation;
  }

  // CHARGER LES NOTES
  Future<DonneesNotes?> charger() async {
    await attente;

    final texteJson = await stockage.getString(cle);

    if (texteJson == null) return null;

    return convertir(texteJson);
  }

  // ECOUTER LES MODIFICATIONS FIRESTORE
  Stream<DonneesNotes> ecouterNotes() {
    return stockage.cloud
        .ecouter(cle)
        .where((valeur) => valeur is String)
        .map((valeur) => convertir(valeur as String));
  }
}
