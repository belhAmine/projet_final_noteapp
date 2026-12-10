import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final String uid;

  FirestoreService(this.uid);

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> document(String cle) {
    return _db.collection('users').doc(uid).collection('data').doc(cle);
  }

  Future<void> sauvegarder(String cle, Object valeur) async {
    await document(cle)
        .set({'valeur': valeur, 'updatedAt': FieldValue.serverTimestamp()});
  }

  Future<Object?> charger(String cle) async {
    final resultat = await document(cle)
        .get(const GetOptions(source: Source.server));

    return resultat.data()?['valeur'];
  }

  Stream<Object?> ecouter(String cle) {
    return document(cle)
        .snapshots(includeMetadataChanges: true)
        .where(
          (snapshot) =>
              !snapshot.metadata.hasPendingWrites &&
              !snapshot.metadata.isFromCache,
        )
        .map((snapshot) => snapshot.data()?['valeur'])
        .distinct();
  }

  Future<void> supprimer(String cle) async {
    await document(cle).delete();
  }
}
