import 'package:flutter/material.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';

class FavoritesScreen extends StatelessWidget {
  final List<Note> notes;
  final ValueChanged<Note> onNoteTap;
  final ValueChanged<Note> onToggleFavorite;

  const FavoritesScreen({
    super.key,
    required this.notes,
    required this.onNoteTap,
    required this.onToggleFavorite,
  });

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

  @override
  Widget build(BuildContext context) {
    final favoris = notes.where((note) {
      return note.favori;
    }).toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'NOTESAPP / AmineApp',
              style: TextStyle(
                color: AppTheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Notes Favoris',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.textColor,
              ),
            ),

            const Text(
              'Tes notes favorites',
              style: TextStyle(
                color: AppTheme.secondary,
              ),
            ),

            const SizedBox(height: 30),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFECEAFF),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.star,
                    color: AppTheme.primary,
                  ),

                  const SizedBox(width: 10),

                  Text(
                    '${favoris.length} note(s) favorite(s)',
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            Expanded(
              child: favoris.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.star_border,
                            size: 65,
                            color: AppTheme.secondary,
                          ),

                          SizedBox(height: 15),

                          Text(
                            'Aucune note favorite',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppTheme.secondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: favoris.length,
                      itemBuilder: (context, index) {
                        final note = favoris[index];

                        return Card(
                          color: Colors.white,
                          elevation: 0,
                          margin: const EdgeInsets.only(
                            bottom: 20,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(13),
                          ),
                          child: ListTile(
                            contentPadding:
                                const EdgeInsets.all(12),

                            title: Text(
                              note.titre,
                              style: const TextStyle(
                                color: AppTheme.textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),

                            subtitle: Text(
                              formaterDate(note.date),
                              style: const TextStyle(
                                color: AppTheme.secondary,
                                fontSize: 12,
                              ),
                            ),

                            trailing: IconButton(
                              tooltip: 'Retirer des favoris',
                              icon: const Icon(
                                Icons.star,
                                color: AppTheme.primary,
                              ),
                              onPressed: () {
                                onToggleFavorite(note);
                              },
                            ),

                            onTap: () {
                              onNoteTap(note);
                            },
                          ),
                        );
                      },
                    ),
            ),

            const Text(
              'Appuie sur une note pour la consulter.',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}