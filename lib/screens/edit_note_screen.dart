import 'package:flutter/material.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';

class EditNoteScreen extends StatefulWidget {
  final Note note;

  const EditNoteScreen({
    super.key,
    required this.note,
  });

  @override
  State<EditNoteScreen> createState() => _EditNoteScreenState();
}

class _EditNoteScreenState extends State<EditNoteScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController titreController;
  late TextEditingController contenuController;

  late String categorie;
  late bool favori;

  final List<String> categories = [
    'Études',
    'Personnel',
    'Travail',
    'Idées',
    'Voyage',
  ];

  @override
  void initState() {
    super.initState();

    titreController = TextEditingController(
      text: widget.note.titre,
    );

    contenuController = TextEditingController(
      text: widget.note.contenu,
    );

    categorie = widget.note.categorie;
    favori = widget.note.favori;
  }

  void modifierNote() {
    if (_formKey.currentState!.validate()) {
      widget.note.titre = titreController.text.trim();
      widget.note.contenu = contenuController.text.trim();
      widget.note.categorie = categorie;
      widget.note.favori = favori;

      Navigator.pop(context, true);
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
        title: Text(widget.note.titre),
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
                'Modifier une note',
                style: TextStyle(
                  color: AppTheme.secondary,
                ),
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
                  onPressed: modifierNote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Enregistrer les modifications',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.notes),
            label: 'Notes',
          ),
          NavigationDestination(
            icon: Icon(Icons.star),
            label: 'Favoris',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view),
            label: 'Catégories',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings),
            label: 'Réglages',
          ),
        ],
      ),
    );
  }
}