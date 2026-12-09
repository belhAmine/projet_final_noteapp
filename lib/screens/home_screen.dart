import 'package:flutter/material.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';
import '../services/note_service.dart';
import 'add_note_screen.dart';
import 'detail_screen.dart';
import 'categories_screen.dart';
import 'favorites_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  bool notifications = false;
  bool chargement = true;
  bool erreurChargement = false;

  String categorieSelectionnee = 'Toutes les notes';

  final NoteService noteService = NoteService();

  final TextEditingController rechercheController =
      TextEditingController();

  List<Note> notes = [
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

  @override
  void initState() {
    super.initState();
    chargerDonnees();
  }

  // Charger les données au démarrage.
  Future<void> chargerDonnees() async {
    setState(() {
      chargement = true;
      erreurChargement = false;
    });

    try {
      final donnees = await noteService.charger();

      if (donnees == null) {
        await noteService.sauvegarder(
          notes,
          notifications,
        );
      }

      if (!mounted) return;

      setState(() {
        if (donnees != null) {
          notes = donnees.notes;
          notifications = donnees.notifications;
        }

        chargement = false;
      });
    } catch (erreur) {
      if (!mounted) return;

      setState(() {
        chargement = false;
        erreurChargement = true;
      });
    }
  }

  // Enregistrer les données localement.
  Future<void> sauvegarderDonnees() async {
    try {
      await noteService.sauvegarder(
        notes,
        notifications,
      );
    } catch (erreur) {
      if (!mounted) return;

      afficherMessage(
        'Erreur de sauvegarde des données',
      );
    }
  }

  void afficherMessage(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  List<Note> get notesFiltrees {
    final recherche =
        rechercheController.text.trim().toLowerCase();

    return notes.where((note) {
      final correspondCategorie =
          categorieSelectionnee == 'Toutes les notes' ||
          note.categorie == categorieSelectionnee;

      final correspondRecherche =
          note.titre.toLowerCase().contains(recherche) ||
          note.contenu.toLowerCase().contains(recherche) ||
          note.categorie.toLowerCase().contains(recherche);

      return correspondCategorie && correspondRecherche;
    }).toList();
  }

  @override
  void dispose() {
    rechercheController.dispose();
    super.dispose();
  }

  // Ajouter une nouvelle note.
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
        rechercheController.clear();
      });

      await sauvegarderDonnees();
    }
  }

  // Consulter, modifier ou supprimer une note.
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

      afficherMessage('Note supprimée avec succès');
    } else {
      setState(() {});
    }

    await sauvegarderDonnees();
  }

  // Ajouter ou retirer un favori.
  Future<void> changerFavori(Note note) async {
    setState(() {
      note.favori = !note.favori;
    });

    afficherMessage(
      note.favori
          ? 'Note ajoutée aux favoris'
          : 'Note retirée des favoris',
    );

    await sauvegarderDonnees();
  }

  // Modifier la préférence de notifications.
  Future<void> changerNotifications(bool valeur) async {
    setState(() {
      notifications = valeur;
    });

    afficherMessage(
      notifications
          ? 'Préférence de notifications activée'
          : 'Préférence de notifications désactivée',
    );

    await sauvegarderDonnees();
  }

  // Supprimer toutes les notes.
  Future<void> supprimerToutesLesNotes() async {
    setState(() {
      notes.clear();
      rechercheController.clear();
      categorieSelectionnee = 'Toutes les notes';
    });

    afficherMessage(
      'Toutes les notes ont été supprimées',
    );

    await sauvegarderDonnees();
  }

  void selectionnerCategorie(String categorie) {
    setState(() {
      categorieSelectionnee = categorie;
      selectedIndex = 0;
    });
  }

  void changerPage(int index) {
    setState(() {
      selectedIndex = index;

      if (index == 0) {
        categorieSelectionnee = 'Toutes les notes';
      }
    });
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

  // Créer une carte pour chaque note.
  Widget creerCarteNote(Note note) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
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
                      overflow: TextOverflow.ellipsis,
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
              controller: rechercheController,

              onChanged: (value) {
                setState(() {});
              },

              decoration: InputDecoration(
                hintText: 'Rechercher une note...',

                prefixIcon: const Icon(
                  Icons.search,
                  color: AppTheme.primary,
                ),

                suffixIcon:
                    rechercheController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: 'Effacer la recherche',
                        onPressed: () {
                          setState(() {
                            rechercheController.clear();
                          });
                        },
                      )
                    : null,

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
                    rechercheController.text.trim().isNotEmpty
                        ? 'RÉSULTATS DE RECHERCHE'
                        : categorieSelectionnee.toUpperCase(),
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
                  ? Center(
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Icon(
                            rechercheController.text
                                    .trim()
                                    .isNotEmpty
                                ? Icons.search_off
                                : Icons.note_alt_outlined,
                            size: 60,
                            color: AppTheme.secondary,
                          ),

                          const SizedBox(height: 15),

                          Text(
                            rechercheController.text
                                    .trim()
                                    .isNotEmpty
                                ? 'Aucun résultat trouvé'
                                : 'Aucune note disponible',
                            style: const TextStyle(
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
                        return creerCarteNote(liste[index]);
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

      case 3:
        return SettingsScreen(
          notifications: notifications,
          onNotificationsChanged: changerNotifications,
          onDeleteAll: supprimerToutesLesNotes,
        );

      default:
        return afficherAccueil();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (chargement) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: AppTheme.primary,
          ),
        ),
      );
    }

    if (erreurChargement) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Impossible de charger les données',
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: chargerDonnees,
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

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