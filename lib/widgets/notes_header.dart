import 'package:flutter/material.dart';

class NotesHeader extends StatelessWidget {
  final int nombreNotes;
  final int nombreFavoris;

  const NotesHeader({
    super.key,
    required this.nombreNotes,
    required this.nombreFavoris,
  });

  Widget compteur(String titre, int nombre, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x35FFFFFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0x40FFFFFF),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 25,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  '$nombre',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  titre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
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
    return Column(
      children: [
        // LOGO ET NOM DE L'APPLICATION
        Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF5544D8),
                    Color(0xFF9B7DF5),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x306D5CE8),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.edit_note_rounded,
                color: Colors.white,
                size: 34,
              ),
            ),

            const SizedBox(width: 12),

            const Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    'NotesApp',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1C2540),
                    ),
                  ),

                  Text(
                    'Ton espace personnel',
                    style: TextStyle(
                      color: Color(0xFF8791A8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const CircleAvatar(
              radius: 23,
              backgroundColor: Color(0xFFECEAFF),
              child: Text(
                'A',
                style: TextStyle(
                  color: Color(0xFF6D5CE8),
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 25),

        // BANDEAU AVEC PHOTO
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
              // PHOTO D'ARRIERE-PLAN
              Positioned.fill(
                child: Image.asset(
                  'assets/images/background.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  errorBuilder: (context, error, stack) {
                    return const ColoredBox(
                      color: Color(0xFF5544D8),
                    );
                  },
                ),
              ),

              // FILTRE VIOLET TRANSPARENT
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xEE302080),
                        Color(0xB05544D8),
                        Color(0x406D5CE8),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),
              ),

              // CONTENU DU BANDEAU
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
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

                    const Text(
                      'Bonjour Amine !',
                      style: TextStyle(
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
                        shadows: [
                          Shadow(
                            color: Colors.black54,
                            blurRadius: 5,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // COMPTEURS DYNAMIQUES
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