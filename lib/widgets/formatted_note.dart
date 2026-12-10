import 'package:flutter/material.dart';

class FormattedNote extends StatelessWidget {
  final String contenu;

  const FormattedNote({
    super.key,
    required this.contenu,
  });

  @override
  Widget build(BuildContext context) {
    final expression = RegExp(
      r'\*\*(.+?)\*\*|\*(.+?)\*|<u>(.+?)</u>',
      dotAll: true,
    );

    final List<TextSpan> spans = [];

    int position = 0;

    for (final match in expression.allMatches(contenu)) {
      if (match.start > position) {
        spans.add(
          TextSpan(
            text: contenu.substring(
              position,
              match.start,
            ),
          ),
        );
      }

      // Texte en gras
      if (match.group(1) != null) {
        spans.add(
          TextSpan(
            text: match.group(1),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }

      // Texte en italique
      else if (match.group(2) != null) {
        spans.add(
          TextSpan(
            text: match.group(2),
            style: const TextStyle(
              fontStyle: FontStyle.italic,
            ),
          ),
        );
      }

      // Texte souligne
      else {
        spans.add(
          TextSpan(
            text: match.group(3),
            style: const TextStyle(
              decoration: TextDecoration.underline,
            ),
          ),
        );
      }

      position = match.end;
    }

    if (position < contenu.length) {
      spans.add(
        TextSpan(
          text: contenu.substring(position),
        ),
      );
    }

    return SelectableText.rich(
      TextSpan(
        style: const TextStyle(
          color: Color(0xFF273152),
          fontSize: 16,
          height: 1.8,
        ),
        children: spans,
      ),
    );
  }
}