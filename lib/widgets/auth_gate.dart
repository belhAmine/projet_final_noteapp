import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/forgot_password_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  int _page = 0;

  late final Stream<User?> _session;

  @override
  void initState() {
    super.initState();
    _session = AuthService.instance.session;
  }

  void afficherConnexion() {
    setState(() => _page = 0);
  }

  void afficherInscription() {
    setState(() => _page = 1);
  }

  void afficherMotDePasseOublie() {
    setState(() => _page = 2);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _session,

      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Erreur de connexion à Firebase.')),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF6D5CE8)),
            ),
          );
        }

        final utilisateur = snapshot.data;

        // Utilisateur connecté
        if (utilisateur != null) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('NotesApp'),
              actions: [
                IconButton(
                  tooltip: 'Déconnexion',
                  icon: const Icon(Icons.logout),
                  onPressed: () async {
                    await AuthService.instance.deconnexion();

                    if (mounted) {
                      afficherConnexion();
                    }
                  },
                ),
              ],
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: Colors.green,
                    size: 80,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Bienvenue ${utilisateur.displayName ?? 'Utilisateur'} !',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(utilisateur.email ?? ''),
                  const SizedBox(height: 15),
                  const Text('Connexion réussie avec Firebase.'),
                ],
              ),
            ),
          );
        }

        // Utilisateur non connecté
        switch (_page) {
          case 1:
            return RegisterScreen(onLogin: afficherConnexion);

          case 2:
            return ForgotPasswordScreen(onLogin: afficherConnexion);

          default:
            return LoginScreen(
              onRegister: afficherInscription,
              onForgotPassword: afficherMotDePasseOublie,
            );
        }
      },
    );
  }
}
