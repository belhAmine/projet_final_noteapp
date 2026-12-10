import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../services/theme_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = AuthService.instance;
  final _theme = ThemeService.instance;

  static const violet = Color(0xFF6D5CE8);

  bool _chargement = false;

  void afficherMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> executer(Future<void> Function() action) async {
    if (_chargement) return;

    setState(() => _chargement = true);

    try {
      await action();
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

  // MODIFIER LE NOM
  Future<void> modifierNom() async {
    String nom = _auth.utilisateur?.displayName ?? '';

    final resultat = await showDialog<String>(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text('Modifier mon nom'),

          content: TextFormField(
            initialValue: nom,

            textCapitalization: TextCapitalization.words,

            decoration: const InputDecoration(
              labelText: 'Nom complet',
              prefixIcon: Icon(Icons.person_outline),
            ),

            onChanged: (value) => nom = value,
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),

            FilledButton(
              onPressed: () {
                if (nom.trim().length >= 2) {
                  Navigator.pop(context, nom.trim());
                }
              },

              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );

    if (!mounted || resultat == null) return;

    await executer(() async {
      await _auth.modifierNom(resultat);

      afficherMessage('Nom modifié avec succès.');
    });
  }

  // MODIFIER LA PHOTO
  Future<void> modifierPhoto() async {
    String url = _auth.utilisateur?.photoURL ?? '';

    final resultat = await showDialog<String>(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text('Photo de profil'),

          content: TextFormField(
            initialValue: url,

            keyboardType: TextInputType.url,

            decoration: const InputDecoration(
              labelText: 'URL HTTPS de votre image',
              prefixIcon: Icon(Icons.image_outlined),
            ),

            onChanged: (value) => url = value,
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),

            FilledButton(
              onPressed: () {
                final uri = Uri.tryParse(url.trim());

                if (uri != null &&
                    uri.scheme == 'https' &&
                    uri.host.isNotEmpty) {
                  Navigator.pop(context, url.trim());
                }
              },

              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );

    if (!mounted || resultat == null) return;

    await executer(() async {
      await _auth.modifierPhoto(resultat);

      afficherMessage('Photo de profil modifiée.');
    });
  }

  // MOT DE PASSE
  Future<void> modifierMotDePasse() async {
    final email = _auth.utilisateur?.email;

    if (email == null) return;

    await executer(() async {
      await _auth.reinitialiserMotDePasse(email);

      afficherMessage('Un lien de réinitialisation a été envoyé.');
    });
  }

  // VERIFICATION EMAIL
  Future<void> verifierEmail() async {
    await executer(() async {
      await _auth.utilisateur?.reload();

      if (_auth.utilisateur?.emailVerified == true) {
        afficherMessage('Votre adresse est vérifiée.');
      } else {
        await _auth.verifierEmail();

        afficherMessage('E-mail de vérification envoyé.');
      }
    });
  }

  // DECONNEXION
  Future<void> deconnecter() async {
    final confirmation = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text('Déconnexion'),

          content: const Text('Voulez-vous vraiment vous déconnecter ?'),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),

              child: const Text('Annuler'),
            ),

            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),

              onPressed: () => Navigator.pop(context, true),

              child: const Text('Se déconnecter'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmation != true) return;

    await executer(() async {
      await _auth.deconnexion();
    });
  }

  // INITIALES DU NOM
  String initiales(String nom) {
    final mots = nom
        .trim()
        .split(RegExp(r'\s+'))
        .where((mot) => mot.isNotEmpty)
        .toList();

    if (mots.isEmpty) return 'U';

    return mots.take(2).map((mot) => mot.characters.first.toUpperCase()).join();
  }

  // ELEMENT DU MENU
  Widget option({
    required IconData icone,
    required String titre,
    required String sousTitre,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),

      child: ListTile(
        contentPadding: const EdgeInsets.all(12),

        leading: Container(
          width: 45,
          height: 45,

          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,

            borderRadius: BorderRadius.circular(12),
          ),

          child: Icon(icone, color: theme.colorScheme.onPrimaryContainer),
        ),

        title: Text(titre, style: const TextStyle(fontWeight: FontWeight.w600)),

        subtitle: Text(sousTitre),

        trailing: const Icon(Icons.chevron_right),

        onTap: _chargement ? null : onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),

      builder: (context, snapshot) {
        final user = _auth.utilisateur;

        if (user == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final nom = user.displayName?.trim();

        final nomAffiche = nom == null || nom.isEmpty ? 'Utilisateur' : nom;

        final email = user.email ?? '';

        final photo = user.photoURL;

        final compteGoogle = user.providerData.any(
          (provider) => provider.providerId == 'google.com',
        );

        final comptePassword = user.providerData.any(
          (provider) => provider.providerId == 'password',
        );

        return Scaffold(
          appBar: AppBar(title: const Text('Mon profil')),

          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),

                child: ListView(
                  padding: const EdgeInsets.all(20),

                  children: [
                    // EN-TETE DU PROFIL
                    Container(
                      padding: const EdgeInsets.all(25),

                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF5142C4), Color(0xFF8B5CF6)],
                        ),

                        borderRadius: BorderRadius.circular(25),
                      ),

                      child: Column(
                        children: [
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 48,

                                backgroundColor: const Color(0xFFEDE9FE),

                                foregroundImage:
                                    photo != null && photo.isNotEmpty
                                    ? NetworkImage(photo)
                                    : null,

                                onForegroundImageError:
                                    photo != null && photo.isNotEmpty
                                    ? (error, stackTrace) {}
                                    : null,

                                child: Text(
                                  initiales(nomAffiche),

                                  style: const TextStyle(
                                    color: violet,
                                    fontSize: 30,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              Positioned(
                                bottom: 0,
                                right: 0,

                                child: Material(
                                  color: Colors.white,
                                  shape: const CircleBorder(),

                                  child: IconButton(
                                    tooltip: 'Modifier la photo',

                                    onPressed: _chargement
                                        ? null
                                        : modifierPhoto,

                                    icon: const Icon(
                                      Icons.camera_alt,
                                      color: violet,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          Text(
                            nomAffiche,

                            textAlign: TextAlign.center,

                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            email,

                            textAlign: TextAlign.center,

                            style: const TextStyle(
                              color: Color(0xFFEDE9FE),
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 15),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),

                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),

                              borderRadius: BorderRadius.circular(20),
                            ),

                            child: Row(
                              mainAxisSize: MainAxisSize.min,

                              children: [
                                Icon(
                                  user.emailVerified
                                      ? Icons.verified_user
                                      : Icons.info_outline,

                                  color: user.emailVerified
                                      ? Colors.lightGreenAccent
                                      : Colors.amberAccent,

                                  size: 18,
                                ),

                                const SizedBox(width: 7),

                                Text(
                                  user.emailVerified
                                      ? 'Compte vérifié'
                                      : 'E-mail non vérifié',

                                  style: const TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (_chargement) const LinearProgressIndicator(),

                    const SizedBox(height: 25),

                    Text(
                      'Informations personnelles',

                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    option(
                      icone: Icons.person_outline,
                      titre: 'Modifier mon nom',
                      sousTitre: nomAffiche,
                      onTap: modifierNom,
                    ),

                    option(
                      icone: Icons.image_outlined,
                      titre: 'Photo de profil',
                      sousTitre: 'Personnaliser mon avatar',
                      onTap: modifierPhoto,
                    ),

                    option(
                      icone: Icons.email_outlined,
                      titre: 'Adresse e-mail',
                      sousTitre: email,
                    ),

                    option(
                      icone: Icons.account_circle_outlined,
                      titre: 'Méthode de connexion',
                      sousTitre: compteGoogle && comptePassword
                          ? 'Google et mot de passe'
                          : compteGoogle
                          ? 'Compte Google'
                          : 'E-mail et mot de passe',
                    ),

                    const SizedBox(height: 15),

                    Text(
                      'Sécurité et préférences',

                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    if (comptePassword)
                      option(
                        icone: Icons.lock_outline,
                        titre: 'Mot de passe',
                        sousTitre: 'Réinitialiser mon mot de passe',
                        onTap: modifierMotDePasse,
                      ),

                    option(
                      icone: Icons.verified_user_outlined,
                      titre: 'Vérification du compte',

                      sousTitre: user.emailVerified
                          ? 'Votre adresse est vérifiée'
                          : 'Vérifier mon adresse e-mail',

                      onTap: verifierEmail,
                    ),

                    ListenableBuilder(
                      listenable: _theme,

                      builder: (context, child) {
                        return Card(
                          child: SwitchListTile(
                            secondary: Icon(
                              _theme.modeSombre
                                  ? Icons.dark_mode
                                  : Icons.light_mode,
                            ),

                            title: const Text('Mode sombre'),

                            subtitle: const Text('Personnaliser l’apparence'),

                            value: _theme.modeSombre,

                            onChanged: (value) async {
                              await executer(() => _theme.changerTheme(value));
                            },
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 25),

                    SizedBox(
                      height: 55,

                      child: OutlinedButton.icon(
                        onPressed: _chargement ? null : deconnecter,

                        icon: const Icon(Icons.logout),

                        label: const Text('Se déconnecter'),

                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,

                          side: const BorderSide(color: Colors.red),

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    Text(
                      'NotesApp • Version 2.0',

                      textAlign: TextAlign.center,

                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
