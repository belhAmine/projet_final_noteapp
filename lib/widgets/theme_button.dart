import 'package:flutter/material.dart';

import '../services/theme_service.dart';

class ThemeButton extends StatelessWidget {
  const ThemeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService.instance,
      builder: (context, child) {
        final sombre = ThemeService.instance.modeSombre;

        return IconButton(
          tooltip: sombre ? 'Activer le mode clair' : 'Activer le mode sombre',

          onPressed: () async {
            try {
              await ThemeService.instance.basculerTheme();
            } catch (_) {
              if (!context.mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Impossible de sauvegarder le theme'),
                ),
              );
            }
          },

          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Icon(
              sombre ? Icons.light_mode_rounded : Icons.dark_mode_rounded,

              key: ValueKey(sombre),

              color: sombre ? const Color(0xFFFBBF24) : const Color(0xFF6D5CE8),

              size: 26,
            ),
          ),
        );
      },
    );
  }
}
