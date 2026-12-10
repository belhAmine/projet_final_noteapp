import 'package:flutter/material.dart';
import '../models/app_notification.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

class NotificationsScreen extends StatelessWidget {
  final NotificationService service;

  const NotificationsScreen({
    super.key,
    required this.service,
  });

  IconData choisirIcone(String type) {
    switch (type) {
      case 'ajout':
        return Icons.note_add_rounded;
      case 'modification':
        return Icons.edit_rounded;
      case 'suppression':
        return Icons.delete_outline_rounded;
      case 'favori':
        return Icons.star_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color choisirCouleur(String type) {
    switch (type) {
      case 'ajout':
        return const Color(0xFF15803D);
      case 'modification':
        return const Color(0xFF2563EB);
      case 'suppression':
        return const Color(0xFFD95870);
      case 'favori':
        return const Color(0xFFD97706);
      default:
        return AppTheme.primary;
    }
  }

  String formaterDate(DateTime date) {
    final heure = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '${date.day}/${date.month}/${date.year}'
        ' - $heure:$minute';
  }

  Future<void> confirmerSuppression(
    BuildContext context,
  ) async {
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Effacer les notifications ?'),
          content: const Text(
            'Tout l historique sera supprimé.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Effacer',
                style: TextStyle(
                  color: Color(0xFFD95870),
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmation == true) {
      await service.toutEffacer();
    }
  }

  Widget creerBandeau() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF5544D8),
            Color(0xFF9B7DF5),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x306D5CE8),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.notifications_active_rounded,
            color: Colors.white,
            size: 42,
          ),
          const SizedBox(height: 15),
          const Text(
            'Notifications',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${service.nombreNonLues} '
            'notification(s) non lue(s)',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget creerCarte(AppNotification notification) {
    final couleur = choisirCouleur(notification.type);

    return Card(
      color: notification.lue
          ? Colors.white
          : const Color(0xFFF0ECFF),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),

        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: couleur.withAlpha(28),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            choisirIcone(notification.type),
            color: couleur,
          ),
        ),

        title: Text(
          notification.titre,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.textColor,
          ),
        ),

        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),
            Text(notification.message),
            const SizedBox(height: 8),
            Text(
              formaterDate(notification.date),
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.secondary,
              ),
            ),
          ],
        ),

        trailing: notification.lue
            ? const Icon(
                Icons.done_all_rounded,
                color: AppTheme.secondary,
                size: 20,
              )
            : const Icon(
                Icons.circle,
                color: AppTheme.primary,
                size: 11,
              ),

        onTap: () {
          service.marquerCommeLue(notification);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FC),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F3FC),
        centerTitle: true,
        title: const Text(
          'Centre de notifications',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Effacer l historique',
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFFD95870),
            ),
            onPressed: () {
              confirmerSuppression(context);
            },
          ),
        ],
      ),

      body: ListenableBuilder(
        listenable: service,
        builder: (context, child) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 760,
              ),
              child: ListView(
                padding: const EdgeInsets.all(22),
                children: [
                  creerBandeau(),

                  const SizedBox(height: 25),

                  if (service.erreurSauvegarde)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 15),
                      child: Text(
                        'Erreur de sauvegarde de l historique',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),

                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Activités récentes',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          service.toutMarquerCommeLu();
                        },
                        child: const Text('Tout lire'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  if (service.notifications.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Column(
                        children: [
                          Icon(
                            Icons.notifications_none_rounded,
                            size: 80,
                            color: AppTheme.primary,
                          ),
                          SizedBox(height: 20),
                          Text(
                            'Aucune notification',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Tes activités apparaîtront ici.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  else
                    ...service.notifications.map(creerCarte),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}