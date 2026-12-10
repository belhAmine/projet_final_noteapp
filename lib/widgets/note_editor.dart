import '../theme/adaptive_colors.dart';

import 'package:flutter/material.dart';

import '../models/note.dart';
import '../theme/app_theme.dart';
import 'formatted_note.dart';
import 'photo_picker.dart';

class NoteEditor extends StatefulWidget {
  final Note? note;

  const NoteEditor({super.key, this.note});

  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController titreController;
  late TextEditingController contenuController;
  late String categorie;
  late bool favori;
  late List<String> photoIds;
  bool photoEnCours = false;

  final FocusNode contenuFocus = FocusNode();

  bool apercu = false;

  final Map<String, IconData> categories = {
    'Études': Icons.school_rounded,
    'Personnel': Icons.person_rounded,
    'Travail': Icons.work_rounded,
    'Idées': Icons.lightbulb_rounded,
    'Voyage': Icons.flight_takeoff_rounded,
  };

  bool get modification => widget.note != null;

  @override
  void initState() {
    super.initState();

    titreController = TextEditingController(text: widget.note?.titre ?? '');

    contenuController = TextEditingController(text: widget.note?.contenu ?? '');

    categorie = widget.note?.categorie ?? 'Études';
    favori = widget.note?.favori ?? false;
    photoIds = List<String>.of(widget.note?.photoIds ?? []);
  }

  @override
  void dispose() {
    titreController.dispose();
    contenuController.dispose();
    contenuFocus.dispose();
    super.dispose();
  }

  int compterMots() {
    final texte = contenuController.text.trim();

    if (texte.isEmpty) return 0;

    return texte.split(RegExp(r'\s+')).length;
  }

  // Appliquer un format au texte sélectionné.
  void formater(String debut, String fin) {
    final texte = contenuController.text;
    final selection = contenuController.selection;

    final start = selection.isValid ? selection.start : texte.length;

    final end = selection.isValid ? selection.end : texte.length;

    final texteSelectionne = start == end
        ? 'texte'
        : texte.substring(start, end);

    final nouveauTexte = texte.replaceRange(
      start,
      end,
      '$debut$texteSelectionne$fin',
    );

    contenuController.value = TextEditingValue(
      text: nouveauTexte,
      selection: TextSelection(
        baseOffset: start + debut.length,
        extentOffset: start + debut.length + texteSelectionne.length,
      ),
    );

    setState(() {
      apercu = false;
    });

    contenuFocus.requestFocus();
  }

  // Enregistrer la nouvelle note ou les modifications.
  void enregistrer() {
    if (photoEnCours) return;
    if (!formKey.currentState!.validate()) return;

    if (contenuController.text.trim().isEmpty && photoIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir un contenu ou ajouter une photo'),
        ),
      );
      return;
    }

    final note = Note(
      id: widget.note?.id ?? DateTime.now().microsecondsSinceEpoch,
      titre: titreController.text.trim(),
      contenu: contenuController.text.trim(),
      categorie: categorie,
      date: widget.note?.date ?? DateTime.now(),
      favori: favori,
      photoIds: List<String>.of(photoIds),
    );

    Navigator.pop(context, note);
  }

  Widget titreSection(String titre) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        titre,
        style: TextStyle(
          color: AdaptiveColors.secondary,
          fontSize: 12,
          letterSpacing: 1.1,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget creerBandeau() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5544D8), Color(0xFF9B7DF5)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x306D5CE8),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            modification ? Icons.edit_note_rounded : Icons.auto_stories_rounded,
            color: AdaptiveColors.surface,
            size: 42,
          ),
          const SizedBox(height: 12),
          Text(
            modification ? 'Améliore tes idées' : 'Capture tes idées',
            style: TextStyle(
              color: AdaptiveColors.surface,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Un espace pour écrire, réfléchir et créer.',
            style: TextStyle(color: AdaptiveColors.surface, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget creerCategories() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categories.entries.map((item) {
        final selectionnee = categorie == item.key;

        return ChoiceChip(
          avatar: Icon(
            item.value,
            size: 19,
            color: selectionnee ? Colors.white : AppTheme.primary,
          ),
          label: Text(item.key),
          selected: selectionnee,
          selectedColor: AppTheme.primary,
          backgroundColor: AdaptiveColors.surface,
          showCheckmark: false,
          side: BorderSide.none,
          labelStyle: TextStyle(
            fontWeight: FontWeight.w600,
            color: selectionnee ? Colors.white : AdaptiveColors.text,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onSelected: (_) {
            setState(() {
              categorie = item.key;
            });
          },
        );
      }).toList(),
    );
  }

  Widget boutonOutil(IconData icon, String tooltip, VoidCallback action) {
    return IconButton(
      tooltip: tooltip,
      onPressed: action,
      icon: Icon(icon, color: AppTheme.primary),
    );
  }

  Widget creerEditeur() {
    return Container(
      decoration: BoxDecoration(
        color: AdaptiveColors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x101C2540),
            blurRadius: 18,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.description_outlined, color: AppTheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Éditeur de texte',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AdaptiveColors.text,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: apercu ? 'Modifier le texte' : 'Afficher l aperçu',
                  icon: Icon(
                    apercu ? Icons.edit : Icons.visibility_outlined,
                    color: AppTheme.primary,
                  ),
                  onPressed: () {
                    setState(() {
                      apercu = !apercu;
                    });
                  },
                ),
              ],
            ),

            const Divider(),

            if (!apercu)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    boutonOutil(
                      Icons.format_bold,
                      'Gras',
                      () => formater('**', '**'),
                    ),
                    boutonOutil(
                      Icons.format_italic,
                      'Italique',
                      () => formater('*', '*'),
                    ),
                    boutonOutil(
                      Icons.format_underlined,
                      'Souligner',
                      () => formater('<u>', '</u>'),
                    ),
                    boutonOutil(
                      Icons.format_list_bulleted,
                      'Liste à puces',
                      () => formater('\n• ', ''),
                    ),
                    boutonOutil(
                      Icons.format_list_numbered,
                      'Liste numérotée',
                      () => formater('\n1. ', ''),
                    ),
                  ],
                ),
              ),

            const Divider(),

            if (apercu)
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 200),
                padding: const EdgeInsets.all(12),
                child: contenuController.text.isEmpty
                    ? const Text('Aucun contenu')
                    : FormattedNote(contenu: contenuController.text),
              )
            else
              TextFormField(
                controller: contenuController,
                focusNode: contenuFocus,
                minLines: 7,
                maxLines: 15,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.7,
                  color: AdaptiveColors.text,
                ),
                decoration: const InputDecoration(
                  hintText: 'Écris tes idées ici...',
                  border: InputBorder.none,
                ),
                onChanged: (_) {
                  setState(() {});
                },
              ),

            const Divider(),

            Row(
              children: [
                Text(
                  '${compterMots()} mots',
                  style: TextStyle(
                    color: AdaptiveColors.secondary,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                Text(
                  '${contenuController.text.length} caractères',
                  style: TextStyle(
                    color: AdaptiveColors.secondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return Scaffold(
      backgroundColor: AdaptiveColors.background,

      appBar: AppBar(
        backgroundColor: AdaptiveColors.background,
        centerTitle: true,
        title: Text(
          modification ? 'Modifier une note' : 'Nouvelle note',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AdaptiveColors.text,
          ),
        ),
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  creerBandeau(),

                  const SizedBox(height: 28),

                  titreSection('CHOISIR UNE CATÉGORIE'),

                  creerCategories(),

                  const SizedBox(height: 28),

                  titreSection('TITRE'),

                  TextFormField(
                    controller: titreController,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Titre de la note...',
                      prefixIcon: const Icon(
                        Icons.title_rounded,
                        color: AppTheme.primary,
                      ),
                      filled: true,
                      fillColor: AdaptiveColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (valeur) {
                      if (valeur == null || valeur.trim().isEmpty) {
                        return 'Veuillez saisir un titre';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 28),

                  titreSection('CONTENU'),

                  creerEditeur(),

                  const SizedBox(height: 22),

                  PhotoPicker(
                    photoIds: photoIds,
                    onChanged: (photos) {
                      setState(() => photoIds = photos);
                    },
                    onBusyChanged: (enCours) {
                      if (mounted) {
                        setState(() => photoEnCours = enCours);
                      }
                    },
                  ),

                  const SizedBox(height: 22),

                  Material(
                    color: AdaptiveColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    child: CheckboxListTile(
                      secondary: Icon(
                        favori ? Icons.star_rounded : Icons.star_border_rounded,
                        color: AppTheme.primary,
                      ),
                      title: const Text('Ajouter aux favoris'),
                      value: favori,
                      activeColor: AppTheme.primary,
                      onChanged: (valeur) {
                        setState(() {
                          favori = valeur ?? false;
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: 28),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: photoEnCours ? null : enregistrer,
                      icon: const Icon(Icons.save_outlined),
                      label: Text(
                        modification
                            ? 'Enregistrer les modifications'
                            : 'Enregistrer la note',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
