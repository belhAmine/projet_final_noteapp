import 'package:flutter/material.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';

class AddNoteScreen extends StatefulWidget {
  const AddNoteScreen({super.key});

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final _formKey = GlobalKey<FormState>();

  final titreController = TextEditingController();
  final contenuController = TextEditingController();

  String categorie = 'Études';
  bool favori = false;

  final List<String> categories = [
    'Études',
    'Personnel',
    'Travail',
    'Idées',
    'Voyage',
  ];

  void enregistrerNote() {
    if (_formKey.currentState!.validate()) {
      final note = Note(
        id: DateTime.now().microsecondsSinceEpoch,
        titre: titreController.text.trim(),
        contenu: contenuController.text.trim(),
        categorie: categorie,
        date: DateTime.now(),
        favori: favori,
      );

      Navigator.pop(context, note);
    }
  }

  @override
  void dispose() {
    titreController.dispose();
    contenuController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle note'),
        backgroundColor: AppTheme.background,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Crée une note rapidement.',
                style: TextStyle(color: AppTheme.secondary),
              ),

              const SizedBox(height: 25),

              const Text('CATÉGORIE'),

              const SizedBox(height: 10),

              Wrap(
                spacing: 8,
                children: categories.map((item) {
                  return ChoiceChip(
                    label: Text(item),
                    selected: categorie == item,
                    selectedColor: AppTheme.primary,
                    labelStyle: TextStyle(
                      color: categorie == item
                          ? Colors.white
                          : AppTheme.primary,
                    ),
                    onSelected: (selected) {
                      setState(() {
                        categorie = item;
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 25),

              const Text('TITRE'),

              const SizedBox(height: 10),

              TextFormField(
                controller: titreController,
                decoration: InputDecoration(
                  hintText: 'Saisir un titre...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez saisir un titre';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 25),

              const Text('CONTENU'),

              const SizedBox(height: 10),

              TextFormField(
                controller: contenuController,
                maxLines: 7,
                decoration: InputDecoration(
                  hintText: 'Écris tes idées ici...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez saisir un contenu';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              CheckboxListTile(
                title: const Text('Ajouter aux favoris'),
                value: favori,
                activeColor: AppTheme.primary,
                onChanged: (value) {
                  setState(() {
                    favori = value ?? false;
                  });
                },
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: enregistrerNote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Enregistrer la note'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}