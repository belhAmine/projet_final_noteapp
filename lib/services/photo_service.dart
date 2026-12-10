import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PhotoService {
  final String uid;

  PhotoService(this.uid);

  factory PhotoService.current() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('Utilisateur non connecté.');
    }

    return PhotoService(user.uid);
  }

  CollectionReference<Map<String, dynamic>> get collection {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('photos');
  }

  // ENREGISTRER UNE PHOTO
  Future<String> enregistrer(Uint8List image) async {
    if (image.lengthInBytes > 200 * 1024) {
      throw Exception('Photo trop volumineuse.');
    }

    final document = collection.doc();

    await document.set({
      'image': Blob(image),
      'format': 'image/jpeg',
      'taille': image.lengthInBytes,
      'dateCreation': FieldValue.serverTimestamp(),
    });

    return document.id;
  }

  // CHARGER UNE PHOTO
  Future<Uint8List?> charger(String photoId) async {
    final document = await collection.doc(photoId).get();

    final valeur = document.data()?['image'];

    if (valeur is Blob) {
      return valeur.bytes;
    }

    return null;
  }

  // SUPPRIMER UNE PHOTO
  Future<void> supprimer(String photoId) async {
    await collection.doc(photoId).delete();
  }
}
