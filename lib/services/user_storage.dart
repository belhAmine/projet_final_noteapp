import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserStorage {
  final String uid;

  UserStorage(this.uid) {
    if (uid.trim().isEmpty) {
      throw ArgumentError('Identifiant utilisateur invalide.');
    }
  }

  factory UserStorage.current() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('Aucun utilisateur connecté.');
    }

    return UserStorage(user.uid);
  }

  SharedPreferencesAsync get _prefs => SharedPreferencesAsync();

  String cle(String nom) {
    return 'notesapp_${uid}_$nom';
  }

  // Enregistrer une chaîne
  Future<void> setString(String nom, String valeur) async {
    await _prefs.setString(cle(nom), valeur);
  }

  // Lire une chaîne
  Future<String?> getString(String nom) async {
    return await _prefs.getString(cle(nom));
  }

  // Enregistrer un booléen
  Future<void> setBool(String nom, bool valeur) async {
    await _prefs.setBool(cle(nom), valeur);
  }

  // Lire un booléen
  Future<bool?> getBool(String nom) async {
    return await _prefs.getBool(cle(nom));
  }

  // Enregistrer un entier
  Future<void> setInt(String nom, int valeur) async {
    await _prefs.setInt(cle(nom), valeur);
  }

  // Lire un entier
  Future<int?> getInt(String nom) async {
    return await _prefs.getInt(cle(nom));
  }

  // Enregistrer une liste
  Future<void> setStringList(String nom, List<String> valeurs) async {
    await _prefs.setStringList(cle(nom), valeurs);
  }

  // Lire une liste
  Future<List<String>?> getStringList(String nom) async {
    return await _prefs.getStringList(cle(nom));
  }

  // Supprimer une donnée du compte
  Future<void> remove(String nom) async {
    await _prefs.remove(cle(nom));
  }
}
