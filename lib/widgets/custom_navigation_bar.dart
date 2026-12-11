import 'package:flutter/material.dart';

class CustomNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const CustomNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  static const List<String> titres = [
    'Notes',
    'Favoris',
    'Catégories',
    'Réglages',
    'Profil',
  ];

  static const List<IconData> icones = [
    Icons.notes_outlined,
    Icons.star_border_rounded,
    Icons.grid_view_outlined,
    Icons.settings_outlined,
    Icons.person_outline_rounded,
  ];

  static const List<IconData> iconesActives = [
    Icons.notes_rounded,
    Icons.star_rounded,
    Icons.grid_view_rounded,
    Icons.settings_rounded,
    Icons.person_rounded,
  ];

  Widget creerOnglet(BuildContext context, int index) {
    final selectionne = selectedIndex == index;

    final sombre = Theme.of(context).brightness == Brightness.dark;

    final couleurInactive = sombre
        ? const Color(0xFFAAA8C0)
        : const Color(0xFF77738B);

    return Expanded(
      child: Semantics(
        selected: selectionne,
        button: true,

        child: Material(
          color: Colors.transparent,

          child: InkWell(
            borderRadius: BorderRadius.circular(18),

            onTap: () => onChanged(index),

            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 5),

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  // INDICATEUR ANIME
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),

                    curve: Curves.easeOutCubic,

                    width: selectionne ? 55 : 42,
                    height: 42,

                    decoration: BoxDecoration(
                      gradient: selectionne
                          ? const LinearGradient(
                              colors: [Color(0xFF6D5CE8), Color(0xFF9B7DF5)],
                            )
                          : null,

                      color: selectionne ? null : Colors.transparent,

                      borderRadius: BorderRadius.circular(15),

                      boxShadow: selectionne
                          ? [
                              BoxShadow(
                                color: const Color(0xFF7863E9)
                                    .withValues(alpha: 0.30),

                                blurRadius: 12,

                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [],
                    ),

                    // ANIMATION DES ICONES
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),

                      transitionBuilder: (child, animation) {
                        return ScaleTransition(scale: animation, child: child);
                      },

                      child: Icon(
                        selectionne ? iconesActives[index] : icones[index],

                        key: ValueKey('$index-$selectionne'),

                        size: selectionne ? 26 : 24,

                        color: selectionne ? Colors.white : couleurInactive,
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // TITRE DE L'ONGLET
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),

                    style: TextStyle(
                      color: selectionne
                          ? sombre
                                ? const Color(0xFFB9A7FF)
                                : const Color(0xFF6D5CE8)
                          : couleurInactive,

                      fontSize: 10,

                      fontWeight: selectionne
                          ? FontWeight.bold
                          : FontWeight.w500,
                    ),

                    child: Text(
                      titres[index],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  const SizedBox(height: 5),

                  // PETIT POINT DE SELECTION
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),

                    width: selectionne ? 5 : 0,
                    height: 5,

                    decoration: const BoxDecoration(
                      color: Color(0xFF9B7DF5),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sombre = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,

      child: Center(
        heightFactor: 1,

        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),

          child: Container(
            margin: const EdgeInsets.fromLTRB(14, 8, 14, 12),

            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),

            decoration: BoxDecoration(
              color: sombre ? const Color(0xFF202231) : Colors.white,

              borderRadius: BorderRadius.circular(28),

              border: Border.all(
                color: sombre
                    ? const Color(0xFF33354A)
                    : const Color(0xFFE8E4F5),
              ),

              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: sombre ? 0.25 : 0.08),

                  blurRadius: 25,

                  offset: const Offset(0, 8),
                ),
              ],
            ),

            child: Row(
              children: List.generate(
                titres.length,
                (index) => creerOnglet(context, index),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
