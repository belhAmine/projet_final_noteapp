import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final String uid;

  FirestoreService(this.uid);

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> document(String cle) {
    return _db.collection('users').doc(uid).collection('data').doc(cle);
  }

  // SAUVEGARDER
  Future<void> sauvegarder(String cle, Object valeur) async {
    await document(cle)
        .set({'valeur': valeur, 'updatedAt': FieldValue.serverTimestamp()});
  }

  // CHARGER
  Future<Object?> charger(String cle) async {
    final resultat = await document(cle)
        .get(const GetOptions(source: Source.server));

    return resultat.data()?['valeur'];
  }

  // SYNCHRONISATION EN TEMPS REEL
  Stream<Object?> ecouter(String cle) {
    return document(cle)
        .snapshots()
        .where((snapshot) => !snapshot.metadata.hasPendingWrites)
        .map((snapshot) => snapshot.data()?['valeur']);
  }

  // SUPPRIMER
  Future<void> supprimer(String cle) async {
    await document(cle).delete();
  }
}
