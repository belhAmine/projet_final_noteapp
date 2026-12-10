import 'package:flutter/material.dart';

import '../services/image_service.dart';
import '../services/photo_service.dart';
import 'note_photo.dart';

class PhotoPicker extends StatefulWidget {
  final List<String> photoIds;
  final ValueChanged<List<String>> onChanged;
  final ValueChanged<bool>? onBusyChanged;

  const PhotoPicker({
    super.key,
    required this.photoIds,
    required this.onChanged,
    this.onBusyChanged,
  });

  @override
  State<PhotoPicker> createState() => _PhotoPickerState();
}

class _PhotoPickerState extends State<PhotoPicker> {
  final ImageService imageService = ImageService();
  bool chargement = false;

  Future<void> ajouterPhoto() async {
    if (chargement) return;
    setState(() => chargement = true);
    widget.onBusyChanged?.call(true);

    try {
      final service = PhotoService.current();
      final image = await imageService.choisirImage();
      if (image == null || !mounted) return;

      final photoId = await service.enregistrer(image);
      if (!mounted) return;

      widget.onChanged([...widget.photoIds, photoId]);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d’ajouter la photo.')),
      );
    } finally {
      if (mounted) {
        setState(() => chargement = false);
        widget.onBusyChanged?.call(false);
      }
    }
  }

  void retirerPhoto(String photoId) {
    final photos = List<String>.of(widget.photoIds)..remove(photoId);
    widget.onChanged(photos);
  }

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.photo_library_outlined, color: couleurs.primary),
            const SizedBox(width: 10),
            Text(
              'Photos (${widget.photoIds.length})',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 15),
        ...widget.photoIds.map(
          (photoId) => Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: NotePhoto(
              key: ValueKey(photoId),
              photoId: photoId,
              onDelete: chargement ? null : () => retirerPhoto(photoId),
            ),
          ),
        ),
        SizedBox(
          width: double.infinity,
          height: 55,
          child: OutlinedButton.icon(
            onPressed: chargement ? null : ajouterPhoto,
            icon: chargement
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add_photo_alternate_outlined),
            label: Text(
              chargement ? 'Enregistrement en cours...' : 'Ajouter une photo',
            ),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
