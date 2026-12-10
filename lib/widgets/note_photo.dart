import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../services/photo_service.dart';

class NotePhoto extends StatefulWidget {
  final String photoId;
  final VoidCallback? onDelete;

  const NotePhoto({super.key, required this.photoId, this.onDelete});

  @override
  State<NotePhoto> createState() => _NotePhotoState();
}

class _NotePhotoState extends State<NotePhoto> {
  late Future<Uint8List?> image;

  @override
  void initState() {
    super.initState();
    chargerImage();
  }

  void chargerImage() {
    image = PhotoService.current().charger(widget.photoId);
  }

  @override
  void didUpdateWidget(covariant NotePhoto oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.photoId != widget.photoId) {
      chargerImage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: image,

      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError || snapshot.data == null) {
          return const Center(
            child: Icon(Icons.broken_image_outlined, size: 50),
          );
        }

        return Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),

              child: Image.memory(
                snapshot.data!,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
              ),
            ),

            if (widget.onDelete != null)
              Positioned(
                top: 8,
                right: 8,

                child: IconButton(
                  style: IconButton.styleFrom(backgroundColor: Colors.black54),

                  icon: const Icon(Icons.delete_outline, color: Colors.white),

                  onPressed: widget.onDelete,
                ),
              ),
          ],
        );
      },
    );
  }
}
