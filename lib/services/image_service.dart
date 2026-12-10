import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;

class ImageService {
  final ImagePicker picker = ImagePicker();

  Future<Uint8List?> choisirImage() async {
    final fichier = await picker.pickImage(source: ImageSource.gallery);

    if (fichier == null) return null;

    final taille = await fichier.length();

    if (taille > 10 * 1024 * 1024) {
      throw Exception('Image trop volumineuse.');
    }

    final bytes = await fichier.readAsBytes();

    final image = img.decodeImage(bytes);

    if (image == null) {
      throw Exception('Format image non valide.');
    }

    final redimensionnee = image.width > 800 || image.height > 800
        ? img.copyResize(
            image,
            width: image.width >= image.height ? 800 : null,
            height: image.height > image.width ? 800 : null,
          )
        : image;

    for (int qualite = 80; qualite >= 20; qualite -= 10) {
      final resultat = img.encodeJpg(redimensionnee, quality: qualite);

      if (resultat.length <= 200 * 1024) {
        return Uint8List.fromList(resultat);
      }
    }

    throw Exception('Impossible de compresser cette image.');
  }
}
