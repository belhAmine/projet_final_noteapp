import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firestore_service.dart';

class UserStorage {
  final String uid;

  late final FirestoreService cloud;

  final Map<String, Object?> _cache = {};

  UserStorage(this.uid) {
    if (uid.trim().isEmpty) {
      throw ArgumentError('Identifiant invalide.');
    }

    cloud = FirestoreService(uid);
  }

  factory UserStorage.current() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('Aucun utilisateur connecté.');
    }

    return UserStorage(user.uid);
  }

  String cle(String nom) {
    return 'notesapp_${uid}_$nom';
  }

  // ENREGISTRER DANS FIRESTORE
  Future<void> _enregistrer(String nom, Object valeur) async {
    await cloud.sauvegarder(nom, valeur);

    _cache[nom] = valeur;
  }

  // CHARGER ET MIGRER LES ANCIENNES DONNEES
  Future<Object?> _charger(String nom) async {
    if (_cache.containsKey(nom)) {
      return _cache[nom];
    }

    final valeurCloud = await cloud.charger(nom);

    if (valeurCloud != null) {
      _cache[nom] = valeurCloud;

      return valeurCloud;
    }

    final prefs = SharedPreferencesAsync();

    final anciennesDonnees = await prefs.getAll(allowList: {cle(nom)});

    final ancienneValeur = anciennesDonnees[cle(nom)];

    if (ancienneValeur == null) {
      _cache[nom] = null;

      return null;
    }

    // Ne pas écraser les données d'un autre appareil.
    final reference = cloud.document(nom);

    final valeur = await FirebaseFirestore.instance.runTransaction<Object?>((
      transaction,
    ) async {
      final snapshot = await transaction.get(reference);

      if (snapshot.exists) {
        return snapshot.data()?['valeur'];
      }

      transaction.set(reference, {
        'valeur': ancienneValeur,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return ancienneValeur;
    });

    _cache[nom] = valeur;

    return valeur;
  }

  // STRING
  Future<void> setString(String nom, String valeur) async {
    await _enregistrer(nom, valeur);
  }

  Future<String?> getString(String nom) async {
    return await _charger(nom) as String?;
  }

  // BOOLEAN
  Future<void> setBool(String nom, bool valeur) async {
    await _enregistrer(nom, valeur);
  }

  Future<bool?> getBool(String nom) async {
    return await _charger(nom) as bool?;
  }

  // INTEGER
  Future<void> setInt(String nom, int valeur) async {
    await _enregistrer(nom, valeur);
  }

  Future<int?> getInt(String nom) async {
    return await _charger(nom) as int?;
  }

  // LISTE
  Future<void> setStringList(String nom, List<String> valeurs) async {
    await _enregistrer(nom, valeurs);
  }

  Future<List<String>?> getStringList(String nom) async {
    final valeur = await _charger(nom);

    if (valeur == null) return null;

    return List<String>.from(valeur as List);
  }

  // SUPPRIMER UNE DONNEE
  Future<void> remove(String nom) async {
    await cloud.document(nom).set({
      'valeur': null,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    final prefs = SharedPreferencesAsync();

    await prefs.remove(cle(nom));

    _cache[nom] = null;
  }
}
