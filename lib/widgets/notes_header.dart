import '../theme/adaptive_colors.dart';

import 'package:flutter/material.dart';

class NotesHeader extends StatelessWidget {
  final int nombreNotes;
  final int nombreFavoris;
  final int nombreNotifications;
  final VoidCallback? onNotifications;

  const NotesHeader({
    super.key,
    required this.nombreNotes,
    required this.nombreFavoris,
    this.nombreNotifications = 0,
    this.onNotifications,
  });

  Widget compteur(String titre, int nombre, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x35FFFFFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x40FFFFFF)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AdaptiveColors.surface, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$nombre',
                  style: TextStyle(
                    color: AdaptiveColors.surface,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  titre,
                  style: TextStyle(color: AdaptiveColors.surface, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF5544D8), Color(0xFF9B7DF5)],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.edit_note_rounded,
                color: AdaptiveColors.surface,
                size: 32,
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NotesApp',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AdaptiveColors.text,
                    ),
                  ),
                  Text(
                    'Ton espace personnel',
                    style: TextStyle(
                      fontSize: 12,
                      color: AdaptiveColors.secondary,
                    ),
                  ),
                ],
              ),
            ),

            // CLOCHE DE NOTIFICATIONS
            Container(
              decoration: BoxDecoration(
                color: AdaptiveColors.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: IconButton(
                tooltip: 'Notifications',
                onPressed: onNotifications,
                icon: Badge(
                  isLabelVisible: nombreNotifications > 0,
                  backgroundColor: const Color(0xFFEF4444),
                  textColor: Colors.white,
                  label: Text(
                    nombreNotifications > 99 ? '99+' : '$nombreNotifications',
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: Color(0xFF6D5CE8),
                    size: 28,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 10),

            const CircleAvatar(
              radius: 20,
              backgroundColor: Color(0xFFECEAFF),
              child: Text(
                'A',
                style: TextStyle(
                  color: Color(0xFF6D5CE8),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 25),

        Container(
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            color: const Color(0xFF5544D8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x406D5CE8),
                blurRadius: 25,
                offset: Offset(0, 10),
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
                    return const ColoredBox(color: Color(0xFF5544D8));
                  },
                ),
              ),

              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xEE302080),
                        Color(0xB05544D8),
                        Color(0x406D5CE8),
                      ],
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TON ESPACE PRODUCTIVITÉ',
                      style: TextStyle(
                        color: Color(0xFFEDE9FE),
                        fontSize: 11,
                        letterSpacing: 1.3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      'Bonjour Amine !',
                      style: TextStyle(
                        color: AdaptiveColors.surface,
                        fontSize: 29,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'Chaque grande idée commence '
                      'par une note.',
                      style: TextStyle(
                        color: AdaptiveColors.surface,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 25),

                    Row(
                      children: [
                        Expanded(
                          child: compteur(
                            'Mes notes',
                            nombreNotes,
                            Icons.description_outlined,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: compteur(
                            'Favoris',
                            nombreFavoris,
                            Icons.star_rounded,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
