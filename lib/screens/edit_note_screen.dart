import 'package:flutter/material.dart';
import '../models/note.dart';
import '../widgets/note_editor.dart';

class EditNoteScreen extends StatelessWidget {
  final Note note;

  const EditNoteScreen({
    super.key,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    return NoteEditor(note: note);
  }
}