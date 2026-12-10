import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  static final AuthService instance = AuthService();

  FirebaseAuth get _auth => FirebaseAuth.instance;

  User? get utilisateur => _auth.currentUser;

  Stream<User?> get session => _auth.authStateChanges();

  // Inscription
  Future<UserCredential> inscription({
    required String nom,
    required String email,
    required String motDePasse,
  }) async {
    final resultat = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: motDePasse,
    );

    await resultat.user?.updateDisplayName(nom.trim());

    return resultat;
  }

  // Connexion par email
  Future<UserCredential> connexion({
    required String email,
    required String motDePasse,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: motDePasse,
    );
  }

  // Connexion avec Google
  Future<UserCredential> connexionGoogle() async {
    final provider = GoogleAuthProvider();

    provider.setCustomParameters({'prompt': 'select_account'});

    if (kIsWeb) {
      return await _auth.signInWithPopup(provider);
    }

    throw UnsupportedError('Connexion Google configuree pour le Web.');
  }

  // Mot de passe oublie
  Future<void> reinitialiserMotDePasse(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  // Verification de l'email
  Future<void> verifierEmail() async {
    await _auth.currentUser?.sendEmailVerification();
  }

  // Modifier le nom du profil
  Future<void> modifierNom(String nom) async {
    await _auth.currentUser?.updateDisplayName(nom.trim());
  }

  // Modifier la photo du profil
  Future<void> modifierPhoto(String url) async {
    await _auth.currentUser?.updatePhotoURL(url);
  }

  // Deconnexion
  Future<void> deconnexion() async {
    await _auth.signOut();
  }

  // Messages d'erreur en francais
  static String messageErreur(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Adresse email invalide.';

      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email ou mot de passe incorrect.';

      case 'email-already-in-use':
        return 'Cette adresse email est deja utilisee.';

      case 'weak-password':
        return 'Le mot de passe est trop faible.';

      case 'user-disabled':
        return 'Ce compte a ete desactive.';

      case 'network-request-failed':
        return 'Verifiez votre connexion Internet.';

      case 'popup-closed-by-user':
        return 'Connexion Google annulee.';

      case 'popup-blocked':
        return 'Autorisez les fenetres contextuelles.';

      case 'unauthorized-domain':
        return 'Ce domaine doit etre autorise dans Firebase.';

      case 'too-many-requests':
        return 'Trop de tentatives. Reessayez plus tard.';

      default:
        return 'Une erreur est survenue.';
    }
  }
}
