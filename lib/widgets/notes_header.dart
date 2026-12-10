import 'package:flutter/material.dart';

class NotesHeader extends StatelessWidget {
  final int nombreNotes;
  final int nombreFavoris;
  final int nombreNotifications;

  final VoidCallback? onNotifications;
  final VoidCallback? onProfil;

  final String nomUtilisateur;
  final String? photoUtilisateur;

  const NotesHeader({
    super.key,
    required this.nombreNotes,
    required this.nombreFavoris,
    this.nombreNotifications = 0,
    this.onNotifications,
    this.onProfil,
    this.nomUtilisateur = 'Utilisateur',
    this.photoUtilisateur,
  });

  // PRENOM DE L'UTILISATEUR
  String get prenom {
    final nom = nomUtilisateur.trim();

    if (nom.isEmpty) return 'Utilisateur';

    return nom.split(RegExp(r'\s+')).first;
  }

  // INITIALES DU PROFIL
  String get initiales {
    final mots = nomUtilisateur
        .trim()
        .split(RegExp(r'\s+'))
        .where((mot) => mot.isNotEmpty)
        .take(2);

    final resultat = mots
        .map((mot) => mot.characters.first.toUpperCase())
        .join();

    return resultat.isEmpty ? 'U' : resultat;
  }

  // MESSAGE SELON L'HEURE
  String get salutation {
    final heure = DateTime.now().hour;

    if (heure < 18) {
      return 'Bonjour';
    }

    return 'Bonsoir';
  }

  // DATE DU JOUR
  String get dateDuJour {
    final date = DateTime.now();

    const jours = [
      'Lundi',
      'Mardi',
      'Mercredi',
      'Jeudi',
      'Vendredi',
      'Samedi',
      'Dimanche',
    ];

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

    return '${jours[date.weekday - 1]} '
        '${date.day} ${mois[date.month - 1]}';
  }

  // COMPTEUR ANIME
  Widget compteur(String titre, int nombre, IconData icone) {
    return Container(
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),

        borderRadius: BorderRadius.circular(18),

        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(icone, color: Colors.white, size: 23),

          const SizedBox(height: 12),

          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: nombre.toDouble()),

            duration: const Duration(milliseconds: 700),

            curve: Curves.easeOutCubic,

            builder: (context, valeur, child) {
              return Text(
                '${valeur.round()}',

                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              );
            },
          ),

          Text(
            titre,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,

            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }

  // PHOTO DU PROFIL
  Widget creerAvatar() {
    final photo = photoUtilisateur;

    final possedePhoto = photo != null && photo.isNotEmpty;

    return Tooltip(
      message: 'Mon profil',

      child: InkWell(
        onTap: onProfil,
        borderRadius: BorderRadius.circular(50),

        child: Container(
          padding: const EdgeInsets.all(3),

          decoration: BoxDecoration(
            shape: BoxShape.circle,

            border: Border.all(color: const Color(0xFF9B7DF5), width: 2),
          ),

          child: CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFFE7DFFF),

            foregroundImage: possedePhoto ? NetworkImage(photo) : null,

            onForegroundImageError: possedePhoto
                ? (error, stackTrace) {}
                : null,

            child: Text(
              initiales,

              style: const TextStyle(
                color: Color(0xFF6549D6),
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // BANDEAU PRINCIPAL
  Widget creerBandeau() {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),

        gradient: const LinearGradient(
          colors: [Color(0xFF5544D8), Color(0xFF7863E9), Color(0xFF9B7DF5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),

        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7863E9).withValues(alpha: 0.25),

            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),

      child: Stack(
        children: [
          // IMAGE DE FOND
          Positioned.fill(
            child: Opacity(
              opacity: 0.12,

              child: Image.asset(
                'assets/images/background.jpg',
                fit: BoxFit.cover,

                errorBuilder: (context, error, stack) {
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),

          // DECORATION
          Positioned(
            top: -45,
            right: -35,

            child: Container(
              width: 180,
              height: 180,

              decoration: BoxDecoration(
                shape: BoxShape.circle,

                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),

          Positioned(
            bottom: -60,
            left: -50,

            child: Container(
              width: 170,
              height: 170,

              decoration: BoxDecoration(
                shape: BoxShape.circle,

                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(22),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text(
                            'TON ESPACE PRODUCTIVITÉ',

                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),

                              fontSize: 10,
                              letterSpacing: 1.1,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 12),

                          const Text(
                            'Tes idées,\nsans limites.',

                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 29,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.7,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            'Écris aujourd’hui. Inspire demain.',

                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.88),

                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    Transform.rotate(
                      angle: -0.15,

                      child: Container(
                        width: 75,
                        height: 90,

                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.17),

                          borderRadius: BorderRadius.circular(22),
                        ),

                        child: const Icon(
                          Icons.auto_stories_rounded,
                          color: Colors.white,
                          size: 48,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // STATISTIQUES
                Row(
                  children: [
                    Expanded(
                      child: compteur(
                        'Notes',
                        nombreNotes,
                        Icons.description_outlined,
                      ),
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: compteur(
                        'Favoris',
                        nombreFavoris,
                        Icons.star_outline_rounded,
                      ),
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: compteur(
                        'Alertes',
                        nombreNotifications,
                        Icons.notifications_outlined,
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

  // INTERFACE PRINCIPALE
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final sombre = theme.brightness == Brightness.dark;

    final couleurTexte = sombre
        ? const Color(0xFFF4F2FF)
        : const Color(0xFF24213A);

    final couleurSecondaire = sombre
        ? const Color(0xFFB8B6CC)
        : const Color(0xFF77738B);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        // LOGO ET NOTIFICATIONS
        Row(
          children: [
            Container(
              width: 48,
              height: 48,

              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF5544D8), Color(0xFF9B7DF5)],
                ),

                borderRadius: BorderRadius.circular(16),
              ),

              child: const Icon(
                Icons.edit_note_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    'NotesApp',

                    style: TextStyle(
                      color: couleurTexte,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),

                  Text(
                    'Ton espace personnel',

                    style: TextStyle(color: couleurSecondaire, fontSize: 12),
                  ),
                ],
              ),
            ),

            Container(
              decoration: BoxDecoration(
                color: sombre
                    ? const Color(0xFF25283D)
                    : const Color(0xFFEDE9FF),

                borderRadius: BorderRadius.circular(16),
              ),

              child: IconButton(
                tooltip: 'Notifications',
                onPressed: onNotifications,

                icon: Badge(
                  isLabelVisible: nombreNotifications > 0,

                  backgroundColor: const Color(0xFFEF4444),

                  label: Text(
                    nombreNotifications > 99 ? '99+' : '$nombreNotifications',
                  ),

                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: Color(0xFF9B7DF5),
                    size: 27,
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 28),

        // MESSAGE PERSONNALISE
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    dateDuJour.toUpperCase(),

                    style: TextStyle(
                      color: couleurSecondaire,
                      fontSize: 11,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    '$salutation, $prenom ! 👋',

                    style: TextStyle(
                      color: couleurTexte,
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.7,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    'Prêt à capturer de nouvelles idées ?',

                    style: TextStyle(color: couleurSecondaire, fontSize: 13),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            creerAvatar(),
          ],
        ),

        const SizedBox(height: 22),

        creerBandeau(),
      ],
    );
  }
}
