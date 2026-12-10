import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final VoidCallback onLogin;

  const ForgotPasswordScreen({super.key, required this.onLogin});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();

  final _auth = AuthService.instance;

  bool _chargement = false;
  bool _emailEnvoye = false;

  static const violet = Color(0xFF6D5CE8);

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> envoyerEmail() async {
    if (_chargement) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() => _chargement = true);

    try {
      await _auth.reinitialiserMotDePasse(_emailController.text);

      if (!mounted) return;

      setState(() => _emailEnvoye = true);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      if (e.code == 'user-not-found') {
        setState(() => _emailEnvoye = true);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(AuthService.messageErreur(e))));
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Une erreur est survenue.')));
    } finally {
      if (mounted) {
        setState(() => _chargement = false);
      }
    }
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
                        width: 90,
                        height: 90,

                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6D5CE8), Color(0xFFA78BFA)],
                          ),

                          borderRadius: BorderRadius.circular(25),
                        ),

                        child: Icon(
                          _emailEnvoye
                              ? Icons.mark_email_read_outlined
                              : Icons.lock_reset_rounded,

                          color: Colors.white,
                          size: 48,
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    Text(
                      _emailEnvoye
                          ? 'Vérifiez votre messagerie'
                          : 'Mot de passe oublié ?',

                      textAlign: TextAlign.center,

                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      _emailEnvoye
                          ? 'Si un compte existe avec cette adresse, vous recevrez un lien de réinitialisation.'
                          : 'Entrez votre adresse e-mail pour recevoir un lien de réinitialisation.',

                      textAlign: TextAlign.center,

                      style: theme.textTheme.bodyMedium,
                    ),

                    const SizedBox(height: 35),

                    if (!_emailEnvoye) ...[
                      TextFormField(
                        controller: _emailController,

                        keyboardType: TextInputType.emailAddress,

                        decoration: InputDecoration(
                          labelText: 'Adresse e-mail',

                          prefixIcon: const Icon(Icons.email_outlined),

                          filled: true,

                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),

                            borderSide: BorderSide.none,
                          ),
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

                      const SizedBox(height: 25),

                      SizedBox(
                        height: 55,

                        child: ElevatedButton(
                          onPressed: _chargement ? null : envoyerEmail,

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
                                  'Envoyer le lien',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],

                    if (_emailEnvoye) ...[
                      Container(
                        padding: const EdgeInsets.all(20),

                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,

                          borderRadius: BorderRadius.circular(16),
                        ),

                        child: Column(
                          children: [
                            const Icon(
                              Icons.mark_email_read,
                              color: Colors.green,
                              size: 45,
                            ),

                            const SizedBox(height: 12),

                            Text(
                              _emailController.text.trim(),

                              textAlign: TextAlign.center,

                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 8),

                            const Text(
                              'Pensez à vérifier vos courriers indésirables.',

                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 15),

                      TextButton(
                        onPressed: () {
                          setState(() {
                            _emailEnvoye = false;
                          });
                        },

                        child: const Text('Utiliser une autre adresse'),
                      ),
                    ],

                    const SizedBox(height: 20),

                    TextButton(
                      onPressed: _chargement ? null : widget.onLogin,

                      child: const Text('Retour à la connexion'),
                    ),

                    const SizedBox(height: 25),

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
