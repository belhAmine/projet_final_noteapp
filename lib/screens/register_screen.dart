import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  final VoidCallback onLogin;

  const RegisterScreen({super.key, required this.onLogin});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();

  final _auth = AuthService.instance;

  bool _chargement = false;
  bool _masquerMotDePasse = true;
  bool _masquerConfirmation = true;

  static const violet = Color(0xFF6D5CE8);

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();

    super.dispose();
  }

  void afficherMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> inscrire() async {
    if (_chargement) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() => _chargement = true);

    try {
      await _auth.inscription(
        nom: _nomController.text,
        email: _emailController.text,
        motDePasse: _passwordController.text,
      );

      try {
        await _auth.verifierEmail();
        afficherMessage('Compte créé ! Vérifiez votre adresse e-mail.');
      } catch (_) {
        afficherMessage('Compte créé. Vérification e-mail à réessayer.');
      }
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
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: _chargement ? null : widget.onLogin,
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                    ),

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
                          Icons.person_add_alt_1_rounded,
                          color: Colors.white,
                          size: 45,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    Text(
                      'Créer un compte',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Organisez vos idées avec NotesApp',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),

                    const SizedBox(height: 35),

                    // NOM COMPLET
                    TextFormField(
                      controller: _nomController,
                      textCapitalization: TextCapitalization.words,
                      decoration: decoration(
                        'Nom complet',
                        Icons.person_outline,
                      ),

                      validator: (value) {
                        if (value == null || value.trim().length < 2) {
                          return 'Entrez votre nom complet';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // EMAIL
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],

                      decoration: decoration(
                        'Adresse e-mail',
                        Icons.email_outlined,
                      ),

                      validator: (value) {
                        if (value == null ||
                            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(value.trim())) {
                          return 'Entrez un e-mail valide';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // MOT DE PASSE
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _masquerMotDePasse,
                      autofillHints: const [AutofillHints.newPassword],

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
                        if (value == null || value.length < 8) {
                          return 'Minimum 8 caractères';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // CONFIRMATION DU MOT DE PASSE
                    TextFormField(
                      controller: _confirmationController,
                      obscureText: _masquerConfirmation,

                      decoration: decoration(
                        'Confirmer le mot de passe',
                        Icons.lock_reset,

                        suffix: IconButton(
                          icon: Icon(
                            _masquerConfirmation
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),

                          onPressed: () {
                            setState(() {
                              _masquerConfirmation = !_masquerConfirmation;
                            });
                          },
                        ),
                      ),

                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Confirmez votre mot de passe';
                        }

                        if (value != _passwordController.text) {
                          return 'Les mots de passe ne correspondent pas';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Utilisez au moins 8 caractères pour sécuriser votre compte.',
                      style: theme.textTheme.bodySmall,
                    ),

                    const SizedBox(height: 25),

                    // BOUTON INSCRIPTION
                    SizedBox(
                      height: 55,

                      child: ElevatedButton(
                        onPressed: _chargement ? null : inscrire,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: violet,
                          foregroundColor: Colors.white,

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),

                        child: _chargement
                            ? const SizedBox(
                                height: 24,
                                width: 24,

                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                "S'inscrire",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,

                      children: [
                        const Text('Déjà un compte ?'),

                        TextButton(
                          onPressed: _chargement ? null : widget.onLogin,

                          child: const Text(
                            'Se connecter',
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
