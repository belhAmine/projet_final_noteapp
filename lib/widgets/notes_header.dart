import 'package:flutter/material.dart';

import '../theme/adaptive_colors.dart';

class NotesHeader extends StatelessWidget {
  final int nombreNotes;
  final int nombreFavoris;
  final int nombreNotifications;

  final String nomUtilisateur;
  final String? photoUtilisateur;

  final VoidCallback? onNotifications;
  final VoidCallback? onProfil;

  const NotesHeader({
    super.key,
    required this.nombreNotes,
    required this.nombreFavoris,
    this.nombreNotifications = 0,
    this.nomUtilisateur = 'Utilisateur',
    this.photoUtilisateur,
    this.onNotifications,
    this.onProfil,
  });

  String get prenom {
    final nom = nomUtilisateur.trim();

    if (nom.isEmpty) return 'Utilisateur';

    return nom.split(RegExp(r'\s+')).first;
  }

  String get initiales {
    final mots = nomUtilisateur
        .trim()
        .split(RegExp(r'\s+'))
        .where((mot) => mot.isNotEmpty);

    if (mots.isEmpty) return 'U';

    return mots.take(2).map((mot) => mot.characters.first.toUpperCase()).join();
  }

  // COMPTEURS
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
          Icon(icon, color: Colors.white, size: 24),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  '$nombre',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  titre,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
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

    final photo = photoUtilisateur;

    final possedePhoto = photo != null && photo.isNotEmpty;

    return Column(
      children: [
        Row(
          children: [
            // LOGO
            Container(
              width: 48,
              height: 48,

              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF5544D8), Color(0xFF9B7DF5)],
                ),

                borderRadius: BorderRadius.circular(14),
              ),

              child: const Icon(
                Icons.edit_note_rounded,
                color: Colors.white,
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

                  child: Icon(
                    Icons.notifications_none_rounded,
                    color: AdaptiveColors.primary,
                    size: 28,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 10),

            // PHOTO DE PROFIL
            Tooltip(
              message: 'Mon profil',

              child: InkWell(
                borderRadius: BorderRadius.circular(30),

                onTap: onProfil,

                child: CircleAvatar(
                  radius: 23,

                  backgroundColor: const Color(0xFFECEAFF),

                  foregroundImage: possedePhoto ? NetworkImage(photo) : null,

                  onForegroundImageError: possedePhoto
                      ? (error, stackTrace) {}
                      : null,

                  child: Text(
                    initiales,

                    style: const TextStyle(
                      color: Color(0xFF6D5CE8),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 25),

        // BANDEAU PRINCIPAL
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

              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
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

                    // NOM DYNAMIQUE
                    Text(
                      'Bonjour $prenom !',

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 29,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Chaque grande idée commence '
                      'par une note.',

                      style: TextStyle(
                        color: Colors.white,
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
