import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/note.dart';

import '../services/note_service.dart';
import '../services/notification_service.dart';
import '../services/reminder_service.dart';
import '../services/user_storage.dart';

import '../theme/app_theme.dart';
import '../theme/adaptive_colors.dart';

import '../widgets/notes_header.dart';
import '../widgets/note_card.dart';
import '../widgets/theme_button.dart';

import 'add_note_screen.dart';
import 'detail_screen.dart';
import 'favorites_screen.dart';
import 'categories_screen.dart';
import 'settings_screen.dart';
import 'notifications_screen.dart';
import 'reminders_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  bool affichageGrille = true;

  bool notifications = true;
  bool chargement = true;
  bool erreurChargement = false;

  bool erreurCloud = false;
  bool actualisationDisponible = false;
  bool synchronisation = false;

  int sauvegardesEnCours = 0;

  DateTime? derniereSynchronisation;

  StreamSubscription<DonneesNotes>? abonnementCloud;

  String categorieSelectionnee = 'Toutes les notes';

  late final UserStorage stockage;
  late final NoteService noteService;
  late final NotificationService notificationService;
  late final ReminderService reminderService;

  late final Stream<User?> utilisateurStream;

  final TextEditingController rechercheController = TextEditingController();

  List<Note> notes = [];

  // INITIALISATION
  @override
  void initState() {
    super.initState();

    stockage = UserStorage.current();

    noteService = NoteService(stockage: stockage);

    notificationService = NotificationService(stockage: stockage);

    reminderService = ReminderService(notificationService: notificationService);

    utilisateurStream = FirebaseAuth.instance.userChanges();

    chargerDonnees();
  }

  @override
  void dispose() {
    abonnementCloud?.cancel();

    reminderService.dispose();
    notificationService.dispose();
    rechercheController.dispose();

    super.dispose();
  }

  // CONVERTIR LES NOTES POUR COMPARAISON
  String signature(List<Note> liste, bool notificationsActives) {
    return jsonEncode({
      'notes': liste.map((note) => note.toJson()).toList(),
      'notifications': notificationsActives,
    });
  }

  // ECOUTER LES MODIFICATIONS FIRESTORE
  Future<void> demarrerSynchronisation() async {
    await abonnementCloud?.cancel();

    if (!mounted) return;

    abonnementCloud = noteService.ecouterNotes().listen(
      (donnees) {
        if (!mounted) return;

        final donneesDistantes = signature(
          donnees.notes,
          donnees.notifications,
        );

        final donneesLocales = signature(notes, notifications);

        setState(() {
          actualisationDisponible = donneesDistantes != donneesLocales;

          derniereSynchronisation = DateTime.now();

          erreurCloud = false;
        });
      },
      onError: (Object erreur) {
        if (!mounted) return;

        setState(() {
          erreurCloud = true;
        });
      },
    );
  }

  // ACTUALISER DEPUIS FIRESTORE
  Future<void> actualiserDepuisCloud() async {
    if (synchronisation || sauvegardesEnCours > 0) {
      return;
    }

    setState(() {
      synchronisation = true;
    });

    try {
      await noteService.attente;

      final valeur = await stockage.cloud.charger(NoteService.cle);

      if (!mounted) return;

      if (valeur is! String) {
        afficherMessage('Aucune donnée disponible dans le Cloud.');
        return;
      }

      final donnees = noteService.convertir(valeur);

      stockage.actualiserCache(NoteService.cle, valeur);

      setState(() {
        notes = donnees.notes;

        notifications = donnees.notifications;

        derniereSynchronisation = DateTime.now();

        actualisationDisponible = false;
        erreurCloud = false;
      });

      await demarrerSynchronisation();

      afficherMessage('Notes synchronisées avec le Cloud');
    } catch (_) {
      if (!mounted) return;

      setState(() {
        erreurCloud = true;
      });

      afficherMessage('Impossible de synchroniser les notes');
    } finally {
      if (mounted) {
        setState(() {
          synchronisation = false;
        });
      }
    }
  }

  // CHARGER LES DONNEES
  Future<void> chargerDonnees() async {
    if (!mounted) return;

    setState(() {
      chargement = true;
      erreurChargement = false;
    });

    try {
      final donnees = await noteService.charger();

      if (!mounted) return;

      if (donnees != null) {
        notes = donnees.notes;
        notifications = donnees.notifications;

        derniereSynchronisation = DateTime.now();
      }

      await notificationService.charger();

      if (!mounted) return;

      await reminderService.charger();

      if (!mounted) return;

      setState(() {
        chargement = false;
      });

      await demarrerSynchronisation();
    } catch (_) {
      if (!mounted) return;

      setState(() {
        chargement = false;
        erreurChargement = true;
        erreurCloud = true;
      });
    }
  }

  // SAUVEGARDER LES DONNEES
  Future<bool> sauvegarderDonnees() async {
    if (!mounted) return false;

    setState(() {
      sauvegardesEnCours++;
    });

    try {
      await noteService.sauvegarder(notes, notifications);

      if (mounted) {
        setState(() {
          erreurCloud = false;
          derniereSynchronisation = DateTime.now();
        });
      }

      return true;
    } catch (_) {
      if (mounted) {
        setState(() {
          erreurCloud = true;
        });

        afficherMessage('Erreur de sauvegarde Cloud');
      }

      return false;
    } finally {
      if (mounted) {
        setState(() {
          sauvegardesEnCours--;
        });
      }
    }
  }

  // AFFICHER UN MESSAGE
  void afficherMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF273152),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // ENVOYER UNE NOTIFICATION
  Future<void> envoyerNotification(
    String titre,
    String message,
    String type,
  ) async {
    if (!mounted || !notifications) return;

    await notificationService.ajouter(
      titre: titre,
      message: message,
      type: type,
    );
  }

  // OUVRIR LES NOTIFICATIONS
  void ouvrirNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NotificationsScreen(service: notificationService),
      ),
    );
  }

  // OUVRIR LES RAPPELS
  void ouvrirRappels() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RemindersScreen(service: reminderService),
      ),
    );
  }

  // OUVRIR LE PROFIL
  void ouvrirProfil() {
    setState(() {
      selectedIndex = 4;
    });
  }

  // RECHERCHE ET FILTRAGE
  List<Note> get notesFiltrees {
    final recherche = rechercheController.text.trim().toLowerCase();

    return notes.where((note) {
      final categorieCorrecte =
          categorieSelectionnee == 'Toutes les notes' ||
          note.categorie == categorieSelectionnee;

      final rechercheCorrecte =
          note.titre.toLowerCase().contains(recherche) ||
          note.contenu.toLowerCase().contains(recherche) ||
          note.categorie.toLowerCase().contains(recherche);

      return categorieCorrecte && rechercheCorrecte;
    }).toList();
  }

  // AJOUTER UNE NOTE
  Future<void> ajouterNote() async {
    final nouvelleNote = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (context) => const AddNoteScreen()),
    );

    if (!mounted || nouvelleNote == null) return;

    setState(() {
      notes.add(nouvelleNote);
      selectedIndex = 0;
      categorieSelectionnee = 'Toutes les notes';
      rechercheController.clear();
    });

    final sauvegarde = await sauvegarderDonnees();

    if (!mounted || !sauvegarde) return;

    afficherMessage('Note enregistrée dans le Cloud');

    await envoyerNotification(
      'Nouvelle note créée',
      '${nouvelleNote.titre} a été ajoutée.',
      'ajout',
    );
  }

  // CONSULTER, MODIFIER OU SUPPRIMER
  Future<void> afficherDetail(Note note) async {
    final ancienTitre = note.titre;
    final ancienContenu = note.contenu;
    final ancienneCategorie = note.categorie;
    final ancienFavori = note.favori;
    final anciennesPhotos = jsonEncode(note.photoIds);

    final resultat = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => DetailScreen(note: note)),
    );

    if (!mounted) return;

    // SUPPRESSION
    if (resultat == true) {
      setState(() {
        notes.removeWhere((element) => element.id == note.id);
      });

      final sauvegarde = await sauvegarderDonnees();

      if (!mounted || !sauvegarde) return;

      afficherMessage('Note supprimée');

      await envoyerNotification(
        'Note supprimée',
        '${note.titre} a été supprimée.',
        'suppression',
      );

      return;
    }

    // MODIFICATION
    final modification =
        ancienTitre != note.titre ||
        ancienContenu != note.contenu ||
        ancienneCategorie != note.categorie ||
        anciennesPhotos != jsonEncode(note.photoIds);

    final favoriModifie = ancienFavori != note.favori;

    setState(() {});

    if (!modification && !favoriModifie) return;

    final sauvegarde = await sauvegarderDonnees();

    if (!mounted || !sauvegarde) return;

    if (modification) {
      afficherMessage('Note mise à jour dans le Cloud');

      await envoyerNotification(
        'Note modifiée',
        '${note.titre} a été mise à jour.',
        'modification',
      );
    }

    if (favoriModifie) {
      await envoyerNotification(
        note.favori ? 'Nouveau favori' : 'Favori retiré',
        note.favori
            ? '${note.titre} est dans tes favoris.'
            : '${note.titre} a été retirée des favoris.',
        'favori',
      );
    }
  }

  // GESTION DES FAVORIS
  Future<void> changerFavori(Note note) async {
    setState(() {
      note.favori = !note.favori;
    });

    final estFavori = note.favori;
    final titre = note.titre;

    final sauvegarde = await sauvegarderDonnees();

    if (!mounted || !sauvegarde) return;

    afficherMessage(
      estFavori ? 'Note ajoutée aux favoris' : 'Note retirée des favoris',
    );

    await envoyerNotification(
      estFavori ? 'Nouveau favori' : 'Favori retiré',
      estFavori
          ? '$titre est dans tes favoris.'
          : '$titre a été retirée des favoris.',
      'favori',
    );
  }

  // ACTIVER OU DESACTIVER LES NOTIFICATIONS
  Future<void> changerNotifications(bool valeur) async {
    setState(() {
      notifications = valeur;
    });

    final sauvegarde = await sauvegarderDonnees();

    if (!mounted || !sauvegarde) return;

    afficherMessage(
      valeur ? 'Notifications activées' : 'Notifications désactivées',
    );

    if (valeur) {
      await envoyerNotification(
        'Bienvenue dans NotesApp',
        'Les notifications sont maintenant activées.',
        'information',
      );
    }
  }

  // SUPPRIMER TOUTES LES NOTES
  Future<void> supprimerToutesLesNotes() async {
    final nombre = notes.length;

    setState(() {
      notes.clear();
      rechercheController.clear();
      categorieSelectionnee = 'Toutes les notes';
    });

    final sauvegarde = await sauvegarderDonnees();

    if (!mounted || !sauvegarde) return;

    afficherMessage('Toutes les notes ont été supprimées');

    await envoyerNotification(
      'Notes supprimées',
      '$nombre note(s) supprimée(s).',
      'suppression',
    );
  }

  // SELECTIONNER UNE CATEGORIE
  void selectionnerCategorie(String categorie) {
    setState(() {
      if (selectedIndex != 0) {
        rechercheController.clear();
      }

      categorieSelectionnee = categorie;
      selectedIndex = 0;
    });
  }

  // CHANGER DE PAGE
  void changerPage(int index) {
    setState(() {
      selectedIndex = index;

      if (index == 0) {
        categorieSelectionnee = 'Toutes les notes';
      }
    });
  }

  // BOUTONS DE CATEGORIES
  Widget creerPuce(String titre, String categorie) {
    final selectionnee = categorieSelectionnee == categorie;

    return Padding(
      padding: const EdgeInsets.only(right: 8),

      child: ChoiceChip(
        label: Text(titre),
        selected: selectionnee,
        selectedColor: AppTheme.primary,
        backgroundColor: AdaptiveColors.surface,
        showCheckmark: false,
        side: BorderSide.none,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

        labelStyle: TextStyle(
          color: selectionnee ? Colors.white : AdaptiveColors.primary,
          fontWeight: FontWeight.w600,
        ),

        onSelected: (_) {
          selectionnerCategorie(categorie);
        },
      ),
    );
  }

  // EN-TETE AVEC PROFIL FIREBASE
  Widget afficherHeader() {
    return ListenableBuilder(
      listenable: notificationService,

      builder: (context, child) {
        return StreamBuilder<User?>(
          stream: utilisateurStream,

          builder: (context, snapshot) {
            final user = FirebaseAuth.instance.currentUser;

            final nom = user?.displayName?.trim();

            return NotesHeader(
              nombreNotes: notes.length,

              nombreFavoris: notes.where((note) => note.favori).length,

              nombreNotifications: notificationService.nombreNonLues,

              onNotifications: ouvrirNotifications,

              nomUtilisateur: nom == null || nom.isEmpty ? 'Utilisateur' : nom,

              photoUtilisateur: user?.photoURL,

              onProfil: ouvrirProfil,
            );
          },
        );
      },
    );
  }

  // ETAT DE LA SYNCHRONISATION CLOUD
  Widget afficherEtatCloud() {
    IconData icone;
    Color couleur;
    String message;

    if (synchronisation || sauvegardesEnCours > 0) {
      icone = Icons.sync;
      couleur = AdaptiveColors.primary;
      message = 'Synchronisation en cours...';
    } else if (erreurCloud) {
      icone = Icons.cloud_off_outlined;
      couleur = Colors.red;
      message = 'Erreur de synchronisation Cloud';
    } else if (actualisationDisponible) {
      icone = Icons.cloud_download_outlined;
      couleur = Colors.orange;
      message = 'Nouvelles données disponibles';
    } else if (derniereSynchronisation == null) {
      icone = Icons.cloud_outlined;
      couleur = AdaptiveColors.primary;
      message = 'Aucune synchronisation enregistrée';
    } else {
      icone = Icons.cloud_done_outlined;
      couleur = Colors.green;
      message = 'Dernière synchronisation réussie';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),

      decoration: BoxDecoration(
        color: AdaptiveColors.surface,
        borderRadius: BorderRadius.circular(14),

        border: Border.all(color: couleur.withValues(alpha: 0.25)),
      ),

      child: Row(
        children: [
          Icon(icone, color: couleur, size: 22),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: AdaptiveColors.text,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          if (synchronisation || sauvegardesEnCours > 0)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            IconButton(
              tooltip: 'Actualiser depuis Firestore',
              onPressed: actualiserDepuisCloud,
              icon: Icon(Icons.refresh, color: couleur, size: 20),
            ),
        ],
      ),
    );
  }

  // INTERFACE PRINCIPALE
  Widget afficherAccueil() {
    final liste = notesFiltrees;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AdaptiveColors.surfaceSecondaire,
            AdaptiveColors.background,
            AdaptiveColors.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),

      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),

            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 10),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        afficherHeader(),

                        const SizedBox(height: 18),

                        // NOUVEAU BANDEAU CLOUD
                        afficherEtatCloud(),

                        const SizedBox(height: 18),

                        // RECHERCHE
                        TextField(
                          controller: rechercheController,

                          onChanged: (_) {
                            setState(() {});
                          },

                          decoration: InputDecoration(
                            hintText: 'Rechercher une note...',

                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: AdaptiveColors.primary,
                            ),

                            suffixIcon: rechercheController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close),

                                    onPressed: () {
                                      setState(() {
                                        rechercheController.clear();
                                      });
                                    },
                                  )
                                : null,

                            filled: true,

                            fillColor: AdaptiveColors.surface,

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 15),

                        // CATEGORIES
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,

                          child: Row(
                            children: [
                              creerPuce('Toutes', 'Toutes les notes'),
                              creerPuce('Études', 'Études'),
                              creerPuce('Perso', 'Personnel'),
                              creerPuce('Travail', 'Travail'),
                              creerPuce('Idées', 'Idées'),
                              creerPuce('Voyage', 'Voyage'),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // TITRE
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                rechercheController.text.trim().isNotEmpty
                                    ? 'Résultats'
                                    : 'Mes notes',

                                style: TextStyle(
                                  color: AdaptiveColors.text,
                                  fontSize: 23,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            IconButton(
                              tooltip: 'Affichage en liste',
                              isSelected: !affichageGrille,
                              icon: const Icon(Icons.view_list_outlined),
                              selectedIcon: const Icon(Icons.view_list_rounded),
                              color: !affichageGrille
                                  ? AdaptiveColors.primary
                                  : AdaptiveColors.secondary,
                              onPressed: () =>
                                  setState(() => affichageGrille = false),
                            ),
                            IconButton(
                              tooltip: 'Affichage en grille',
                              isSelected: affichageGrille,
                              icon: const Icon(Icons.grid_view_outlined),
                              selectedIcon: const Icon(Icons.grid_view_rounded),
                              color: affichageGrille
                                  ? AdaptiveColors.primary
                                  : AdaptiveColors.secondary,
                              onPressed: () =>
                                  setState(() => affichageGrille = true),
                            ),
                          ],
                        ),

                        Text(
                          '${liste.length} note(s)',
                          style: TextStyle(color: AdaptiveColors.secondary),
                        ),
                        const SizedBox(height: 15),
                      ],
                    ),
                  ),
                ),

                // AUCUNE NOTE
                if (liste.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(30),

                      child: Column(
                        children: [
                          Icon(
                            Icons.note_alt_outlined,
                            color: AdaptiveColors.primary,
                            size: 80,
                          ),

                          const SizedBox(height: 20),

                          Text(
                            rechercheController.text.isNotEmpty
                                ? 'Aucun résultat trouvé'
                                : 'Aucune note disponible',

                            style: TextStyle(
                              color: AdaptiveColors.text,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            rechercheController.text.isNotEmpty
                                ? 'Essayez une autre recherche.'
                                : 'Créez votre première note.',

                            textAlign: TextAlign.center,

                            style: TextStyle(color: AdaptiveColors.secondary),
                          ),

                          if (notes.isEmpty) ...[
                            const SizedBox(height: 20),

                            FilledButton.icon(
                              onPressed: ajouterNote,
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('Créer une note'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                else
                  // AFFICHAGE RESPONSIVE : GRILLE OU LISTE
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    sliver: SliverLayoutBuilder(
                      builder: (context, constraints) {
                        // Les cartes gardent une largeur lisible sur mobile.
                        final colonnes =
                            affichageGrille &&
                                constraints.crossAxisExtent >= 600
                            ? 2
                            : 1;
                        final lignes = (liste.length / colonnes).ceil();

                        Widget carte(Note note) {
                          return NoteCard(
                            key: ValueKey(note.id),
                            note: note,
                            onTap: () => afficherDetail(note),
                            onFavorite: () => changerFavori(note),
                          );
                        }

                        return SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            if (colonnes == 1) return carte(liste[index]);
                            final premier = index * colonnes;
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: carte(liste[premier])),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: premier + 1 < liste.length
                                      ? carte(liste[premier + 1])
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            );
                          }, childCount: lignes),
                        );
                      },
                    ),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // GESTION DES PAGES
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

      case 4:
        return const ProfileScreen();

      default:
        return afficherAccueil();
    }
  }

  // INTERFACE GENERALE
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (chargement) {
      return Scaffold(
        backgroundColor: AdaptiveColors.background,

        body: const Center(
          child: CircularProgressIndicator(color: AppTheme.primary),
        ),
      );
    }

    if (erreurChargement) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              const Icon(Icons.cloud_off_outlined, color: Colors.red, size: 65),

              const SizedBox(height: 20),

              const Text('Impossible de charger les données Cloud'),

              const SizedBox(height: 15),

              ElevatedButton(
                onPressed: chargerDonnees,
                child: const Text('Réessayer'),
              ),

              TextButton(
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                },
                child: const Text('Se déconnecter'),
              ),
            ],
          ),
        ),
      );
    }

    return AbsorbPointer(
      absorbing: synchronisation || sauvegardesEnCours > 0,

      child: Scaffold(
        backgroundColor: AdaptiveColors.background,

        // BARRE SUPERIEURE
        appBar: selectedIndex == 4
            ? null
            : AppBar(
                title: const Text('NotesApp'),

                actions: [
                  // BOUTON CLOUD
                  IconButton(
                    tooltip: erreurCloud
                        ? 'Erreur Cloud'
                        : actualisationDisponible
                        ? 'Actualiser les notes'
                        : 'Synchroniser avec Firestore',

                    icon: Icon(
                      erreurCloud
                          ? Icons.cloud_off_outlined
                          : actualisationDisponible
                          ? Icons.cloud_download_outlined
                          : derniereSynchronisation == null
                          ? Icons.cloud_outlined
                          : Icons.cloud_done_outlined,

                      color: erreurCloud
                          ? Colors.red
                          : actualisationDisponible
                          ? Colors.orange
                          : AdaptiveColors.primary,
                    ),

                    onPressed: actualiserDepuisCloud,
                  ),

                  // MODE SOMBRE
                  const ThemeButton(),

                  // RAPPELS
                  IconButton(
                    tooltip: 'Rappels',
                    icon: const Icon(Icons.alarm_rounded),
                    onPressed: ouvrirRappels,
                  ),

                  // PHOTO UTILISATEUR
                  StreamBuilder<User?>(
                    stream: utilisateurStream,

                    builder: (context, snapshot) {
                      final user = FirebaseAuth.instance.currentUser;

                      final photo = user?.photoURL;

                      final possedePhoto = photo != null && photo.isNotEmpty;

                      final nom = user?.displayName?.trim() ?? '';

                      return Padding(
                        padding: const EdgeInsets.only(right: 10),

                        child: IconButton(
                          tooltip: 'Mon profil',
                          onPressed: ouvrirProfil,

                          icon: CircleAvatar(
                            radius: 18,

                            backgroundColor: theme.colorScheme.primaryContainer,

                            foregroundImage: possedePhoto
                                ? NetworkImage(photo)
                                : null,

                            onForegroundImageError: possedePhoto
                                ? (error, stackTrace) {}
                                : null,

                            child: Text(
                              nom.isNotEmpty
                                  ? nom.characters.first.toUpperCase()
                                  : 'U',

                              style: TextStyle(
                                color: theme.colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),

        body: afficherPage(),

        // BOUTON NOUVELLE NOTE
        floatingActionButton: selectedIndex == 0
            ? FloatingActionButton.extended(
                onPressed: ajouterNote,
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Nouvelle note'),
              )
            : null,

        // BARRE DE NAVIGATION
        bottomNavigationBar: NavigationBar(
          backgroundColor: AdaptiveColors.surface,
          selectedIndex: selectedIndex,

          indicatorColor: theme.colorScheme.primaryContainer,

          onDestinationSelected: changerPage,

          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.notes_outlined),

              selectedIcon: Icon(
                Icons.notes_rounded,
                color: AdaptiveColors.primary,
              ),

              label: 'Notes',
            ),

            NavigationDestination(
              icon: const Icon(Icons.star_border_rounded),

              selectedIcon: Icon(
                Icons.star_rounded,
                color: AdaptiveColors.primary,
              ),

              label: 'Favoris',
            ),

            NavigationDestination(
              icon: const Icon(Icons.grid_view_outlined),

              selectedIcon: Icon(
                Icons.grid_view_rounded,
                color: AdaptiveColors.primary,
              ),

              label: 'Catégories',
            ),

            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),

              selectedIcon: Icon(
                Icons.settings_rounded,
                color: AdaptiveColors.primary,
              ),

              label: 'Réglages',
            ),

            NavigationDestination(
              icon: const Icon(Icons.person_outline),

              selectedIcon: Icon(
                Icons.person_rounded,
                color: AdaptiveColors.primary,
              ),

              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
