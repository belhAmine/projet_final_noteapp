import 'package:flutter/material.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';

class NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onFavorite,
  });

  Color couleurCategorie() {
    switch (note.categorie) {
      case 'Études':
        return const Color(0xFF7C3AED);
      case 'Personnel':
        return const Color(0xFF15803D);
      case 'Travail':
        return const Color(0xFFDB2777);
      case 'Idées':
        return const Color(0xFFD97706);
      case 'Voyage':
        return const Color(0xFF2563EB);
      default:
        return AppTheme.primary;
    }
  }

  IconData iconeCategorie() {
    switch (note.categorie) {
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
        return Icons.note_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final couleur = couleurCategorie();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D1C2540),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: couleur.withAlpha(28),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    iconeCategorie(),
                    color: couleur,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.categorie.toUpperCase(),
                        style: TextStyle(
                          color: couleur,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        note.titre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          color: AppTheme.textColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        note.contenu,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.secondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        '${note.date.day}/'
                        '${note.date.month}/'
                        '${note.date.year}',
                        style: const TextStyle(
                          color: AppTheme.secondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: note.favori
                      ? 'Retirer des favoris'
                      : 'Ajouter aux favoris',
                  onPressed: onFavorite,
                  icon: Icon(
                    note.favori
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: note.favori
                        ? AppTheme.primary
                        : const Color(0xFFCBD5E1),
                    size: 27,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}