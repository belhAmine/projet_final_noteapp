import 'package:flutter/material.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';
import 'add_note_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Note> notes = [
    Note(
      id: 1,
      titre: 'Cours Réseaux',
      contenu: "Notes pour l'examen\n\n"
          "Routeur IP\n\n"
          "Switch\n"
          "Protocole OSPF\n"
          "DR / BDR\n"
          "Tables de routage",
      categorie: 'Études',
      date: DateTime(2026, 9, 12),
    ),
    Note(
      id: 2,
      titre: 'Liste des courses',
      contenu: 'Liste des achats',
      categorie: 'Personnel',
      date: DateTime.now(),
    ),
    Note(
      id: 3,
      titre: 'Idées projet',
      contenu: 'Notes du projet',
      categorie: 'Idées',
      date: DateTime.now(),
    ),
    Note(
      id: 4,
      titre: 'Voyage',
      contenu: 'Préparer mon prochain voyage',
      categorie: 'Voyage',
      date: DateTime.now(),
    ),
  ];

  Future<void> ajouterNote() async {
    final nouvelleNote = await Navigator.push<Note>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddNoteScreen(),
      ),
    );

    if (!mounted) return;

    if (nouvelleNote != null) {
      setState(() {
        notes.add(nouvelleNote);
      });
    }
  }

  Future<void> afficherDetail(Note note) async {
    final resultat = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(note: note),
      ),
    );

    if (!mounted) return;

    if (resultat == true) {
      setState(() {
        notes.removeWhere(
          (element) => element.id == note.id,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Note supprimée avec succès'),
        ),
      );
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'NotesApp',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Mes notes',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textColor,
                ),
              ),

              const Text(
                'Rechercher et organiser mes notes',
                style: TextStyle(
                  color: AppTheme.secondary,
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                readOnly: true,
                decoration: InputDecoration(
                  hintText: 'Rechercher une note...',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppTheme.primary,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 15),

              const Wrap(
                spacing: 10,
                children: [
                  Chip(
                    label: Text(
                      'Toutes',
                      style: TextStyle(color: Colors.white),
                    ),
                    backgroundColor: AppTheme.primary,
                  ),
                  Chip(label: Text('Études')),
                  Chip(label: Text('Perso')),
                ],
              ),

              const SizedBox(height: 20),

              const Text(
                'TOUTES LES NOTES',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.secondary,
                ),
              ),

              const SizedBox(height: 10),

              Expanded(
                child: notes.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.note_alt_outlined,
                              size: 60,
                              color: AppTheme.secondary,
                            ),
                            SizedBox(height: 15),
                            Text(
                              'Aucune note disponible',
                              style: TextStyle(
                                color: AppTheme.secondary,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Cliquez sur + pour ajouter une note',
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: notes.length,
                        itemBuilder: (context, index) {
                          final note = notes[index];

                          return Card(
                            color: Colors.white,
                            elevation: 0,
                            margin:
                                const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(16),
                            ),
                            child: InkWell(
                              borderRadius:
                                  BorderRadius.circular(16),
                              onTap: () => afficherDetail(note),
                              child: Padding(
                                padding:
                                    const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      note.categorie.toUpperCase(),
                                      style: const TextStyle(
                                        color: AppTheme.primary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),

                                    const SizedBox(height: 5),

                                    Text(
                                      note.titre,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.textColor,
                                      ),
                                    ),

                                    const SizedBox(height: 5),

                                    Text(
                                      note.contenu,
                                      maxLines: 1,
                                      overflow:
                                          TextOverflow.ellipsis,
                                    ),

                                    if (note.favori)
                                      const Icon(
                                        Icons.star,
                                        color: AppTheme.primary,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: ajouterNote,
        backgroundColor: AppTheme.primary,
        child: const Icon(
          Icons.add,
          color: Colors.white,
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