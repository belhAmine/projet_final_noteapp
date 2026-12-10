import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onRegister;
  final VoidCallback onForgotPassword;

  const LoginScreen({
    super.key,
    required this.onRegister,
    required this.onForgotPassword,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _auth = AuthService.instance;

  bool _masquerMotDePasse = true;
  bool _chargement = false;

  static const violet = Color(0xFF6D5CE8);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void afficherMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> connecter() async {
    if (_chargement) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _chargement = true);

    try {
      await _auth.connexion(
        email: _emailController.text,
        motDePasse: _passwordController.text,
      );
    } on FirebaseAuthException catch (e) {
      afficherMessage(AuthService.messageErreur(e));
    } catch (_) {
      afficherMessage('Une erreur est survenue.');
    } finally {
      if (mounted) {
        setState(() => _chargement = false);
      }
    }
  }

  Future<void> connecterGoogle() async {
    if (_chargement) return;

    setState(() => _chargement = true);

    try {
      await _auth.connexionGoogle();
    } on FirebaseAuthException catch (e) {
      afficherMessage(AuthService.messageErreur(e));
    } catch (_) {
      afficherMessage('Impossible de se connecter avec Google.');
    } finally {
      if (mounted) {
        setState(() => _chargement = false);
      }
    }
  }

  InputDecoration decoration(String texte, IconData icone, {Widget? suffix}) {
    return InputDecoration(
      labelText: texte,
      prefixIcon: Icon(icone),
      suffixIcon: suffix,
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final sombre = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: sombre
          ? const Color(0xFF111827)
          : const Color(0xFFF5F3FC),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),

              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    Center(
                      child: Container(
                        width: 85,
                        height: 85,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6D5CE8), Color(0xFFA78BFA)],
                          ),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: const Icon(
                          Icons.edit_note_rounded,
                          size: 50,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    Text(
                      'NotesApp',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Bienvenue dans ton espace personnel',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),

                    const SizedBox(height: 40),

                    Text(
                      'Connexion',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: decoration(
                        'Adresse e-mail',
                        Icons.email_outlined,
                      ),
                      validator: (value) {
                        if (value == null || !value.contains('@')) {
                          return 'Entrez un e-mail valide';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _passwordController,
                      obscureText: _masquerMotDePasse,
                      autofillHints: const [AutofillHints.password],
                      decoration: decoration(
                        'Mot de passe',
                        Icons.lock_outline,
                        suffix: IconButton(
                          icon: Icon(
                            _masquerMotDePasse
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () {
                            setState(() {
                              _masquerMotDePasse = !_masquerMotDePasse;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Entrez votre mot de passe';
                        }

                        return null;
                      },
                    ),

                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _chargement ? null : widget.onForgotPassword,
                        child: const Text('Mot de passe oublié ?'),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _chargement ? null : connecter,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: violet,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),

                        child: _chargement
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Se connecter',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    const Row(
                      children: [
                        Expanded(child: Divider()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 15),
                          child: Text('OU'),
                        ),
                        Expanded(child: Divider()),
                      ],
                    ),

                    const SizedBox(height: 25),

                    SizedBox(
                      height: 55,

                      child: OutlinedButton.icon(
                        onPressed: _chargement ? null : connecterGoogle,

                        icon: const Text(
                          'G',
                          style: TextStyle(
                            color: Color(0xFF4285F4),
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        label: const Text('Continuer avec Google'),

                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,

                      children: [
                        const Text('Pas encore de compte ?'),

                        TextButton(
                          onPressed: _chargement ? null : widget.onRegister,
                          child: const Text(
                            "S'inscrire",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    Text(
                      'NotesApp • Ton espace productivité',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
