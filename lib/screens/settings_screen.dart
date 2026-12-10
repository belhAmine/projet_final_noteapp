import '../theme/adaptive_colors.dart';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  final bool notifications;
  final ValueChanged<bool> onNotificationsChanged;
  final VoidCallback onDeleteAll;

  const SettingsScreen({
    super.key,
    required this.notifications,
    required this.onNotificationsChanged,
    required this.onDeleteAll,
  });

  Future<void> confirmerSuppression(BuildContext context) async {
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Supprimer toutes les notes ?'),
          content: const Text(
            'Toutes vos notes seront supprimÃ©es. '
            'Voulez-vous continuer ?',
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

    if (!context.mounted) return;

    if (confirmation == true) {
      onDeleteAll();
    }
  }

  void afficherAPropos(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'NotesApp',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.note_alt,
        size: 50,
        color: AppTheme.primary,
      ),
      applicationLegalese: 'DÃ©veloppÃ© par Amine Belhenniche',
      children: [
        const SizedBox(height: 15),

        const Text(
          'NotesApp est une application de gestion '
          'de notes personnelles.',
        ),

        const SizedBox(height: 10),

        const Text('Projet final - DÃ©veloppement dâ€™applications'),

        const Text('CollÃ¨ge BorÃ©al'),

        const Text('Technologies : Flutter et Dart'),
      ],
    );
  }

  Widget creerCarte(Widget enfant) {
    return Card(
      color: AdaptiveColors.surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: enfant,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(22),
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
            'ParamÃ¨tres',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AdaptiveColors.text,
            ),
          ),

          const SizedBox(height: 50),

          creerCarte(
            SwitchListTile(
              title: Text(
                'Notifications',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AdaptiveColors.text,
                ),
              ),
              value: notifications,
              activeThumbColor: AppTheme.primary,
              onChanged: onNotificationsChanged,
            ),
          ),

          creerCarte(
            ListTile(
              title: Text(
                'Supprimer toutes les notes',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AdaptiveColors.text,
                ),
              ),

              trailing: const Icon(
                Icons.chevron_right,
                color: AppTheme.primary,
              ),

              onTap: () {
                confirmerSuppression(context);
              },
            ),
          ),

          creerCarte(
            ListTile(
              title: Text(
                'Ã€ propos',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AdaptiveColors.text,
                ),
              ),

              trailing: const Icon(
                Icons.chevron_right,
                color: AppTheme.primary,
              ),

              onTap: () {
                afficherAPropos(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}
