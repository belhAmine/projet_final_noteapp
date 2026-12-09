import 'package:flutter/material.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';
import '../services/note_service.dart';
import '../widgets/notes_header.dart';
import '../widgets/note_card.dart';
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

  Future<void> sauvegarderDonnees() async {
    try {
      await noteService.sauvegarder(
        notes,
        notifications,
      );
    } catch (erreur) {
      if (!mounted) return;
      afficherMessage('Erreur de sauvegarde');
    }
  }

  void afficherMessage(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.info_outline_rounded,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFF273152),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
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
        selectedIndex = 0;
      });

      afficherMessage('Nouvelle note ajoutée');
      await sauvegarderDonnees();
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

      afficherMessage('Note supprimée avec succès');
    } else {
      setState(() {});
    }

    await sauvegarderDonnees();
  }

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

  Future<void> supprimerToutesLesNotes() async {
    setState(() {
      notes.clear();
      rechercheController.clear();
      categorieSelectionnee = 'Toutes les notes';
    });

    afficherMessage('Toutes les notes ont été supprimées');

    await sauvegarderDonnees();
  }

  void selectionnerCategorie(String categorie) {
    setState(() {
      if (selectedIndex != 0) {
        rechercheController.clear();
      }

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

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(titre),
        selected: selectionnee,
        selectedColor: AppTheme.primary,
        backgroundColor: Colors.white,
        showCheckmark: false,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        labelStyle: TextStyle(
          color: selectionnee
              ? Colors.white
              : AppTheme.primary,
          fontWeight: FontWeight.w600,
        ),
        onSelected: (value) {
          selectionnerCategorie(categorie);
        },
      ),
    );
  }

  Widget afficherAccueil() {
    final liste = notesFiltrees;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFF0ECFF),
            Color(0xFFF7F8FD),
            Color(0xFFFFFFFF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 760,
            ),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      22, 22, 22, 10,
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        NotesHeader(
                          nombreNotes: notes.length,
                          nombreFavoris: notes.where(
                            (note) => note.favori,
                          ).length,
                        ),

                        const SizedBox(height: 25),

                        TextField(
                          controller: rechercheController,
                          onChanged: (value) {
                            setState(() {});
                          },
                          decoration: InputDecoration(
                            hintText:
                                'Rechercher une note...',
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: AppTheme.primary,
                            ),
                            suffixIcon:
                                rechercheController.text
                                        .isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.close,
                                        ),
                                        tooltip:
                                            'Effacer la recherche',
                                        onPressed: () {
                                          setState(() {
                                            rechercheController
                                                .clear();
                                          });
                                        },
                                      )
                                    : null,
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(18),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 15),

                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              creerPuce(
                                'Toutes',
                                'Toutes les notes',
                              ),
                              creerPuce('Études', 'Études'),
                              creerPuce('Perso', 'Personnel'),
                              creerPuce('Travail', 'Travail'),
                              creerPuce('Idées', 'Idées'),
                              creerPuce('Voyage', 'Voyage'),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                rechercheController.text
                                        .trim()
                                        .isNotEmpty
                                    ? 'Résultats'
                                    : 'Mes notes',
                                style: const TextStyle(
                                  color: AppTheme.textColor,
                                  fontSize: 23,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECEAFF),
                                borderRadius:
                                    BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${liste.length} note(s)',
                                style: const TextStyle(
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                      ],
                    ),
                  ),
                ),

                if (liste.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(30),
                      child: Column(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: const BoxDecoration(
                              color: Color(0xFFECEAFF),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.note_alt_outlined,
                              size: 50,
                              color: AppTheme.primary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            rechercheController.text
                                    .trim()
                                    .isNotEmpty
                                ? 'Aucun résultat trouvé'
                                : 'Aucune note disponible',
                            style: const TextStyle(
                              color: AppTheme.textColor,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Ajoute une note ou modifie tes filtres.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppTheme.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final note = liste[index];

                          return NoteCard(
                            note: note,
                            onTap: () => afficherDetail(note),
                            onFavorite: () =>
                                changerFavori(note),
                          );
                        },
                        childCount: liste.length,
                      ),
                    ),
                  ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 100),
                ),
              ],
            ),
          ),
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
          ? FloatingActionButton.extended(
              onPressed: ajouterNote,
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Nouvelle note'),
            )
          : null,

      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Color(0x101C2540),
              blurRadius: 20,
              offset: Offset(0, -5),
            ),
          ],
        ),
        child: NavigationBar(
          backgroundColor: Colors.white,
          selectedIndex: selectedIndex,
          indicatorColor: const Color(0xFFECEAFF),
          onDestinationSelected: changerPage,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.notes_outlined),
              selectedIcon: Icon(
                Icons.notes_rounded,
                color: AppTheme.primary,
              ),
              label: 'Notes',
            ),
            NavigationDestination(
              icon: Icon(Icons.star_border_rounded),
              selectedIcon: Icon(
                Icons.star_rounded,
                color: AppTheme.primary,
              ),
              label: 'Favoris',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(
                Icons.grid_view_rounded,
                color: AppTheme.primary,
              ),
              label: 'Catégories',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(
                Icons.settings_rounded,
                color: AppTheme.primary,
              ),
              label: 'Réglages',
            ),
          ],
        ),
      ),
    );
  }
}