import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/forgot_password_screen.dart';
import '../screens/profile_screen.dart';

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
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final utilisateur = snapshot.data;

        if (utilisateur != null) {
          return ProfileScreen(key: ValueKey(utilisateur.uid));
        }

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
