import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';
import 'edit_note_screen.dart';

class DetailScreen extends StatefulWidget {
  final Note note;

  const DetailScreen({
    super.key,
    required this.note,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  Color couleurCategorie() {
    switch (widget.note.categorie) {
      case 'Études':
        return const Color(0xFF6D5CE8);
      case 'Personnel':
        return const Color(0xFF15803D);
      case 'Travail':
        return const Color(0xFFDB2777);
      case 'Idées':
        return const Color(0xFFB45309);
      case 'Voyage':
        return const Color(0xFF2563EB);
      default:
        return AppTheme.primary;
    }
  }

  IconData iconeCategorie() {
    switch (widget.note.categorie) {
      case 'Études':
        return Icons.school_rounded;
      case 'Personnel':
        return Icons.person_rounded;
      case 'Travail':
        return Icons.work_rounded;
      case 'Idées':
        return Icons.lightbulb_rounded;
      case 'Voyage':
        return Icons.flight_takeoff_rounded;
      default:
        return Icons.description_rounded;
    }
  }

  String formaterDate(DateTime date) {
    const mois = [
      'janvier',
      'février',
      'mars',
      'avril',
      'mai',
      'juin',
      'juillet',
      'août',
      'septembre',
      'octobre',
      'novembre',
      'décembre',
    ];

    return '${date.day} ${mois[date.month - 1]} ${date.year}';
  }

  int compterMots() {
    final contenu = widget.note.contenu.trim();

    if (contenu.isEmpty) {
      return 0;
    }

    return contenu.split(RegExp(r'\s+')).length;
  }

  int tempsLecture() {
    final minutes = (compterMots() / 200).ceil();

    return minutes < 1 ? 1 : minutes;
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

  // Copier le contenu de la note.
  Future<void> copierNote() async {
    try {
      await Clipboard.setData(
        ClipboardData(
          text: widget.note.contenu,
        ),
      );

      if (!mounted) return;

      afficherMessage('Contenu copié avec succès');
    } catch (erreur) {
      if (!mounted) return;

      afficherMessage('Impossible de copier le contenu');
    }
  }

  // Ajouter ou retirer des favoris.
  void changerFavori() {
    setState(() {
      widget.note.favori = !widget.note.favori;
    });

    afficherMessage(
      widget.note.favori
          ? 'Note ajoutée aux favoris'
          : 'Note retirée des favoris',
    );
  }

  // Modifier la note.
  Future<void> modifierNote() async {
    final resultat = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EditNoteScreen(
          note: widget.note,
        ),
      ),
    );

    if (!mounted) return;

    if (resultat == true) {
      setState(() {});

      afficherMessage('Note modifiée avec succès');
    }
  }

  // Supprimer avec confirmation.
  Future<void> supprimerNote() async {
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Supprimer la note ?'),
          content: Text(
            'Voulez-vous vraiment supprimer '
            '"${widget.note.titre}" ?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD95870),
                foregroundColor: Colors.white,
              ),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (confirmation == true) {
      Navigator.pop(context, true);
    }
  }

  // Carte des statistiques.
  Widget statistique(
    IconData icone,
    String valeur,
    String titre,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0x30FFFFFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0x35FFFFFF),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icone,
            color: Colors.white,
            size: 23,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  valeur,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                Text(
                  titre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Bandeau moderne de la note.
  Widget creerBandeau() {
    final note = widget.note;
    final couleur = couleurCategorie();

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        color: couleur,
        boxShadow: [
          BoxShadow(
            color: couleur.withAlpha(65),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/background.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) {
                return ColoredBox(color: couleur);
              },
            ),
          ),

          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    couleur.withAlpha(248),
                    couleur.withAlpha(215),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: const Color(0x35FFFFFF),
                        borderRadius:
                            BorderRadius.circular(16),
                      ),
                      child: Icon(
                        iconeCategorie(),
                        color: Colors.white,
                        size: 30,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Text(
                        note.categorie.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                Text(
                  note.titre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        formaterDate(note.date),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                Row(
                  children: [
                    Expanded(
                      child: statistique(
                        Icons.article_outlined,
                        '${compterMots()} mots',
                        'Contenu',
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: statistique(
                        Icons.schedule_rounded,
                        '${tempsLecture()} min',
                        'Lecture estimée',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Carte contenant le texte de la note.
  Widget creerContenu() {
    final note = widget.note;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x101C2540),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.description_outlined,
                color: couleurCategorie(),
                size: 25,
              ),

              const SizedBox(width: 10),

              const Expanded(
                child: Text(
                  'Ma note',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textColor,
                  ),
                ),
              ),

              IconButton(
                tooltip: 'Copier le contenu',
                onPressed: copierNote,
                icon: Icon(
                  Icons.copy_rounded,
                  color: couleurCategorie(),
                ),
              ),
            ],
          ),

          const Divider(
            color: Color(0xFFECEAF5),
            height: 30,
          ),

          SelectableText(
            note.contenu,
            style: const TextStyle(
              fontSize: 16,
              height: 1.9,
              color: Color(0xFF273152),
            ),
          ),

          const SizedBox(height: 25),

          const Divider(
            color: Color(0xFFECEAF5),
          ),

          const SizedBox(height: 15),

          InkWell(
            onTap: changerFavori,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: note.favori
                    ? const Color(0xFFFFF4D8)
                    : const Color(0xFFF5F3FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    note.favori
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: note.favori
                        ? const Color(0xFFD97706)
                        : AppTheme.primary,
                  ),

                  const SizedBox(width: 8),

                  Text(
                    note.favori
                        ? 'Note favorite'
                        : 'Ajouter aux favoris',
                    style: TextStyle(
                      color: note.favori
                          ? const Color(0xFFB45309)
                          : AppTheme.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final note = widget.note;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FC),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F3FC),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,

        title: const Text(
          'Détails de la note',
          style: TextStyle(
            color: AppTheme.textColor,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              tooltip: note.favori
                  ? 'Retirer des favoris'
                  : 'Ajouter aux favoris',
              onPressed: changerFavori,
              icon: Icon(
                note.favori
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
                color: AppTheme.primary,
                size: 29,
              ),
            ),
          ),
        ],
      ),

      body: Container(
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

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 760,
            ),

            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),

              child: Column(
                children: [
                  creerBandeau(),

                  const SizedBox(height: 25),

                  creerContenu(),

                  const SizedBox(height: 25),
                ],
              ),
            ),
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Color(0x151C2540),
                blurRadius: 20,
                offset: Offset(0, -5),
              ),
            ],
          ),

          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: modifierNote,
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text('Modifier la note'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 54),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 14),

              SizedBox(
                width: 60,
                height: 54,
                child: ElevatedButton(
                  onPressed: supprimerNote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color(0xFFFCE4E8),
                    foregroundColor:
                        const Color(0xFFD95870),
                    padding: EdgeInsets.zero,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(16),
                    ),
                  ),
                  child: const Tooltip(
                    message: 'Supprimer la note',
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 26,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}