import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/models/note.dart';
import 'package:notes_app/screens/add_note_screen.dart';

void main() {
  test('Creation d une note', () {
    final note = Note(
      id: 1,
      titre: 'Cours Flutter',
      contenu: 'Revision Dart',
      categorie: 'Etudes',
      date: DateTime(2026, 12, 9),
    );

    expect(note.titre, 'Cours Flutter');
    expect(note.favori, false);
  });

  test('Conversion JSON', () {
    final note = Note(
      id: 1,
      titre: 'Cours Reseaux',
      contenu: 'OSPF',
      categorie: 'Etudes',
      date: DateTime(2026, 12, 9),
      favori: true,
    );

    final json = note.toJson();
    final resultat = Note.fromJson(json);

    expect(resultat.titre, note.titre);
    expect(resultat.contenu, note.contenu);
    expect(resultat.favori, true);
  });

  testWidgets('Afficher le formulaire de creation',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AddNoteScreen(),
      ),
    );

    expect(
      find.text('Nouvelle note'),
      findsOneWidget,
    );

    expect(
      find.byType(TextFormField),
      findsNWidgets(2),
    );
  });
}