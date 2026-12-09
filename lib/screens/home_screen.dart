import 'package:flutter/material.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';
import 'add_note_screen.dart';
import 'detail_screen.dart';
import 'categories_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  String categorieSelectionnee = 'Toutes les notes';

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
      favori: true,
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
      date: DateTime(2026, 5, 8),
      favori: true,
    ),

    Note(
      id: 4,
      titre: 'Voyage',
      contenu: 'Préparer mon prochain voyage',
      categorie: 'Voyage',
      date: DateTime(2026, 10, 5),
      favori: true,
    ),
  ];

  List<Note> get notesFiltrees {
    if (categorieSelectionnee == 'Toutes les notes') {
      return notes;
    }

    return notes.where((note) {
      return note.categorie == categorieSelectionnee;
    }).toList();
  }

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
        categorieSelectionnee = 'Toutes les notes';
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

  void changerFavori(Note note) {
    setState(() {
      note.favori = !note.favori;
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          note.favori
              ? 'Note ajoutée aux favoris'
              : 'Note retirée des favoris',
        ),
      ),
    );
  }

  void selectionnerCategorie(String categorie) {
    setState(() {
      categorieSelectionnee = categorie;
      selectedIndex = 0;
    });
  }

  void changerPage(int index) {
    if (index == 0 || index == 1 || index == 2) {
      setState(() {
        selectedIndex = index;

        if (index == 0) {
          categorieSelectionnee = 'Toutes les notes';
        }
      });
    }
  }

  Widget creerPuce(String titre, String categorie) {
    final selectionnee =
        categorieSelectionnee == categorie;

    return ChoiceChip(
      label: Text(titre),
      selected: selectionnee,
      selectedColor: AppTheme.primary,
      backgroundColor: const Color(0xFFECEAFF),
      showCheckmark: false,
      labelStyle: TextStyle(
        color: selectionnee
            ? Colors.white
            : AppTheme.primary,
      ),
      onSelected: (value) {
        selectionnerCategorie(categorie);
      },
    );
  }

  Widget afficherAccueil() {
    final liste = notesFiltrees;

    return SafeArea(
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

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  creerPuce('Toutes', 'Toutes les notes'),
                  const SizedBox(width: 8),
                  creerPuce('Études', 'Études'),
                  const SizedBox(width: 8),
                  creerPuce('Perso', 'Personnel'),
                  const SizedBox(width: 8),
                  creerPuce('Travail', 'Travail'),
                  const SizedBox(width: 8),
                  creerPuce('Idées', 'Idées'),
                  const SizedBox(width: 8),
                  creerPuce('Voyage', 'Voyage'),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: Text(
                    categorieSelectionnee.toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.secondary,
                    ),
                  ),
                ),

                Text(
                  '${liste.length} note(s)',
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Expanded(
              child: liste.isEmpty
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
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: liste.length,
                      itemBuilder: (context, index) {
                        final note = liste[index];

                        return Card(
                          color: Colors.white,
                          elevation: 0,
                          margin: const EdgeInsets.only(
                            bottom: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(16),
                          ),

                          child: InkWell(
                            borderRadius:
                                BorderRadius.circular(16),

                            onTap: () => afficherDetail(note),

                            child: Padding(
                              padding: const EdgeInsets.all(16),

                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          note.categorie
                                              .toUpperCase(),
                                          style: const TextStyle(
                                            color: AppTheme.primary,
                                            fontWeight:
                                                FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),

                                        const SizedBox(height: 5),

                                        Text(
                                          note.titre,
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight:
                                                FontWeight.bold,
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
                                      ],
                                    ),
                                  ),

                                  IconButton(
                                    tooltip: note.favori
                                        ? 'Retirer des favoris'
                                        : 'Ajouter aux favoris',

                                    icon: Icon(
                                      note.favori
                                          ? Icons.star
                                          : Icons.star_border,
                                      color: AppTheme.primary,
                                    ),

                                    onPressed: () {
                                      changerFavori(note);
                                    },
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
    );
  }

  Widget afficherPage() {
    switch (selectedIndex) {
      case 1:
        return FavoritesScreen(
          notes: notes,
          onNoteTap: afficherDetail,
          onToggleFavorite: changerFavori,
        );

      case 2:
        return CategoriesScreen(
          notes: notes,
          onCategorieSelected: selectionnerCategorie,
          onAdd: ajouterNote,
        );

      default:
        return afficherAccueil();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: afficherPage(),

      floatingActionButton: selectedIndex == 0
          ? FloatingActionButton(
              onPressed: ajouterNote,
              backgroundColor: AppTheme.primary,
              child: const Icon(
                Icons.add,
                color: Colors.white,
              ),
            )
          : null,

      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: selectedIndex,
        indicatorColor: const Color(0xFFECEAFF),
        onDestinationSelected: changerPage,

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