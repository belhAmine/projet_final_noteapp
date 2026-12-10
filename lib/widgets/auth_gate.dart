import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';

import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/forgot_password_screen.dart';
import '../screens/home_screen.dart';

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

    _session = AuthService.instance.session.map((user) {
      if (user == null) {
        _page = 0;
      }

      return user;
    });
  }

  // PAGE DE CONNEXION
  void afficherConnexion() {
    setState(() {
      _page = 0;
    });
  }

  // PAGE D'INSCRIPTION
  void afficherInscription() {
    setState(() {
      _page = 1;
    });
  }

  // PAGE MOT DE PASSE OUBLIE
  void afficherMotDePasseOublie() {
    setState(() {
      _page = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _session,

      builder: (context, snapshot) {
        // ERREUR FIREBASE
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  Icon(Icons.error_outline, color: Colors.red, size: 65),

                  SizedBox(height: 20),

                  Text('Erreur de connexion à Firebase.'),
                ],
              ),
            ),
          );
        }

        // CHARGEMENT DE LA SESSION
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF6D5CE8)),
            ),
          );
        }

        final utilisateur = snapshot.data;

        // UTILISATEUR CONNECTE
        // REDIRECTION VERS LA PAGE D'ACCUEIL
        if (utilisateur != null) {
          return HomeScreen(key: ValueKey(utilisateur.uid));
        }

        // UTILISATEUR NON CONNECTE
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
