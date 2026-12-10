import '../theme/adaptive_colors.dart';

import 'package:flutter/material.dart';

import '../models/note.dart';
import '../theme/app_theme.dart';

class CategoriesScreen extends StatelessWidget {
  final List<Note> notes;
  final ValueChanged<String> onCategorieSelected;
  final VoidCallback onAdd;

  const CategoriesScreen({
    super.key,
    required this.notes,
    required this.onCategorieSelected,
    required this.onAdd,
  });

  static const List<String> categories = [
    'Toutes les notes',
    'Études',
    'Personnel',
    'Travail',
    'Idées',
    'Voyage',
  ];

  int compterNotes(String categorie) {
    if (categorie == 'Toutes les notes') {
      return notes.length;
    }

    return notes.where((note) {
      return note.categorie == categorie;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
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

            Text(
              'Catégories',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AdaptiveColors.text,
              ),
            ),

            Row(
              children: [
                Expanded(
                  child: Text(
                    'Toutes les notes • ${notes.length}',
                    style: TextStyle(
                      color: AdaptiveColors.secondary,
                      fontSize: 13,
                    ),
                  ),
                ),

                ElevatedButton(
                  onPressed: onAdd,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(56, 46),
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Icon(Icons.add),
                ),
              ],
            ),

            const SizedBox(height: 25),

            Expanded(
              child: ListView.builder(
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final categorie = categories[index];

                  return Card(
                    color: AdaptiveColors.surface,
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: ListTile(
                      minTileHeight: 62,

                      title: Text(
                        categorie,
                        style: TextStyle(
                          color: AdaptiveColors.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${compterNotes(categorie)}',
                            style: const TextStyle(
                              color: AppTheme.primary,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(width: 12),

                          const Icon(
                            Icons.chevron_right,
                            color: AppTheme.primary,
                          ),
                        ],
                      ),

                      onTap: () {
                        onCategorieSelected(categorie);
                      },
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
}
