import 'package:flutter/material.dart';

import '../models/note.dart';

class NoteCard extends StatefulWidget {
  final Note note;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onFavorite,
  });

  @override
  State<NoteCard> createState() => _NoteCardState();
}

class _NoteCardState extends State<NoteCard> {
  bool survol = false;

  Note get note => widget.note;

  // COULEURS PAR CATEGORIE
  Color couleurCategorie() {
    switch (note.categorie) {
      case 'Études':
        return const Color(0xFF7863E9);

      case 'Personnel':
        return const Color(0xFF32966D);

      case 'Travail':
        return const Color(0xFFDB5689);

      case 'Idées':
        return const Color(0xFFD49A27);

      case 'Voyage':
        return const Color(0xFF4385DF);

      default:
        return const Color(0xFF7863E9);
    }
  }

  // ICONES PAR CATEGORIE
  IconData iconeCategorie() {
    switch (note.categorie) {
      case 'Études':
        return Icons.school_rounded;

      case 'Personnel':
        return Icons.person_rounded;

      case 'Travail':
        return Icons.work_outline_rounded;

      case 'Idées':
        return Icons.lightbulb_outline_rounded;

      case 'Voyage':
        return Icons.flight_takeoff_rounded;

      default:
        return Icons.description_outlined;
    }
  }

  // DATE EN FRANCAIS
  String formaterDate(DateTime date) {
    const mois = [
      'janv.',
      'févr.',
      'mars',
      'avr.',
      'mai',
      'juin',
      'juil.',
      'août',
      'sept.',
      'oct.',
      'nov.',
      'déc.',
    ];

    return '${date.day} ${mois[date.month - 1]} ${date.year}';
  }

  // APERCU DU CONTENU SANS BALISES
  String contenuSimple() {
    return note.contenu
        .replaceAll('**', '')
        .replaceAll('*', '')
        .replaceAll('<u>', '')
        .replaceAll('</u>', '')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final sombre = Theme.of(context).brightness == Brightness.dark;

    final couleur = couleurCategorie();

    final fond = Color.alphaBlend(
      couleur.withValues(alpha: sombre ? 0.16 : 0.13),
      sombre ? const Color(0xFF181B2B) : Colors.white,
    );

    final couleurTexte = sombre
        ? const Color(0xFFF4F2FF)
        : const Color(0xFF24213A);

    final couleurSecondaire = sombre
        ? const Color(0xFFB8B6CC)
        : const Color(0xFF6D6980);

    return MouseRegion(
      cursor: SystemMouseCursors.click,

      onEnter: (_) {
        setState(() => survol = true);
      },

      onExit: (_) {
        setState(() => survol = false);
      },

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,

        margin: const EdgeInsets.only(bottom: 15),

        transform: Matrix4.translationValues(0, survol ? -3 : 0, 0),

        decoration: BoxDecoration(
          color: fond,

          borderRadius: BorderRadius.circular(24),

          border: Border.all(
            color: couleur.withValues(alpha: survol ? 0.65 : 0.20),
          ),

          boxShadow: [
            BoxShadow(
              color: couleur.withValues(alpha: survol ? 0.18 : 0.06),

              blurRadius: survol ? 24 : 12,

              offset: const Offset(0, 6),
            ),
          ],
        ),

        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,

          child: InkWell(
            onTap: widget.onTap,

            child: Padding(
              padding: const EdgeInsets.all(18),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  // ICONE ET FAVORI
                  Row(
                    children: [
                      Container(
                        width: 45,
                        height: 45,

                        decoration: BoxDecoration(
                          color: couleur.withValues(alpha: 0.16),

                          borderRadius: BorderRadius.circular(14),
                        ),

                        child: Icon(iconeCategorie(), color: couleur, size: 25),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          note.categorie,

                          style: TextStyle(
                            color: couleur,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      IconButton(
                        tooltip: note.favori
                            ? 'Retirer des favoris'
                            : 'Ajouter aux favoris',

                        onPressed: widget.onFavorite,

                        icon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),

                          child: Icon(
                            note.favori
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,

                            key: ValueKey(note.favori),

                            color: note.favori
                                ? Colors.amber
                                : couleurSecondaire,

                            size: 27,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  // TITRE
                  Text(
                    note.titre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,

                    style: TextStyle(
                      color: couleurTexte,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // CONTENU
                  Text(
                    contenuSimple().isEmpty
                        ? 'Note avec pièces jointes'
                        : contenuSimple(),

                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,

                    style: TextStyle(
                      color: couleurSecondaire,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Divider(color: couleur.withValues(alpha: 0.18)),

                  const SizedBox(height: 5),

                  // DATE ET PHOTOS
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        color: couleurSecondaire,
                        size: 15,
                      ),

                      const SizedBox(width: 6),

                      Expanded(
                        child: Text(
                          formaterDate(note.date),

                          style: TextStyle(
                            color: couleurSecondaire,
                            fontSize: 11,
                          ),
                        ),
                      ),

                      if (note.photoIds.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),

                          decoration: BoxDecoration(
                            color: couleur.withValues(alpha: 0.12),

                            borderRadius: BorderRadius.circular(10),
                          ),

                          child: Row(
                            mainAxisSize: MainAxisSize.min,

                            children: [
                              Icon(
                                Icons.image_outlined,
                                color: couleur,
                                size: 16,
                              ),

                              const SizedBox(width: 5),

                              Text(
                                '${note.photoIds.length}',

                                style: TextStyle(
                                  color: couleur,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(width: 8),

                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: couleur,
                        size: 14,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
