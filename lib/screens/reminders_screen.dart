import 'package:flutter/material.dart';

import '../models/note.dart';
import '../models/reminder.dart';
import '../services/reminder_service.dart';
import '../services/note_service.dart';
import '../theme/app_theme.dart';

class RemindersScreen extends StatefulWidget {
  final ReminderService service;

  const RemindersScreen({
    super.key,
    required this.service,
  });

  @override
  State<RemindersScreen> createState() =>
      _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  List<Note> notes = [];

  int? noteId;

  DateTime? dateSelectionnee;
  TimeOfDay? heureSelectionnee;

  bool chargement = true;
  bool erreurChargement = false;
  bool enregistrement = false;

  @override
  void initState() {
    super.initState();
    chargerNotes();
  }

  Future<void> chargerNotes() async {
    try {
      final donnees = await NoteService().charger();

      if (!mounted) return;

      setState(() {
        notes = donnees?.notes ?? [];
        noteId = notes.isEmpty ? null : notes.first.id;
        chargement = false;
        erreurChargement = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        chargement = false;
        erreurChargement = true;
      });
    }
  }

  void message(String texte) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texte),
        backgroundColor: const Color(0xFF273152),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String formaterDate(DateTime date) {
    final jour = date.day.toString().padLeft(2, '0');
    final mois = date.month.toString().padLeft(2, '0');

    return '$jour/$mois/${date.year}';
  }

  String formaterDateHeure(DateTime date) {
    final heure = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '${formaterDate(date)} à $heure:$minute';
  }

  Future<void> choisirDate() async {
    final maintenant = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: dateSelectionnee ?? maintenant,
      firstDate: DateUtils.dateOnly(maintenant),
      lastDate: maintenant.add(
        const Duration(days: 3650),
      ),
    );

    if (!mounted || date == null) return;

    setState(() {
      dateSelectionnee = date;
    });
  }

  Future<void> choisirHeure() async {
    final heure = await showTimePicker(
      context: context,
      initialTime: heureSelectionnee ?? TimeOfDay.now(),
    );

    if (!mounted || heure == null) return;

    setState(() {
      heureSelectionnee = heure;
    });
  }

  Future<void> programmerRappel() async {
    if (noteId == null) {
      message('Veuillez sélectionner une note');
      return;
    }

    if (dateSelectionnee == null ||
        heureSelectionnee == null) {
      message('Veuillez choisir une date et une heure');
      return;
    }

    final date = DateTime(
      dateSelectionnee!.year,
      dateSelectionnee!.month,
      dateSelectionnee!.day,
      heureSelectionnee!.hour,
      heureSelectionnee!.minute,
    );

    if (!date.isAfter(DateTime.now())) {
      message('Choisissez une date et une heure futures');
      return;
    }

    final note = notes.firstWhere(
      (element) => element.id == noteId,
    );

    setState(() {
      enregistrement = true;
    });

    try {
      await widget.service.ajouter(
        Reminder(
          id: DateTime.now().microsecondsSinceEpoch,
          noteId: note.id,
          titre: note.titre,
          date: date,
        ),
      );

      if (!mounted) return;

      message('Rappel programmé avec succès');

      setState(() {
        dateSelectionnee = null;
        heureSelectionnee = null;
      });
    } catch (_) {
      if (mounted) {
        message('Impossible de sauvegarder le rappel');
      }
    } finally {
      if (mounted) {
        setState(() {
          enregistrement = false;
        });
      }
    }
  }

  Widget creerBandeau() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF5544D8),
            Color(0xFF9B7DF5),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x306D5CE8),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.alarm_rounded,
            color: Colors.white,
            size: 42,
          ),
          const SizedBox(height: 15),
          const Text(
            'Mes rappels',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'N’oublie plus tes notes importantes.',
            style: TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 18),
          Text(
            '${widget.service.nombreActifs} rappel(s) actif(s)',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget creerFormulaire() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nouveau rappel',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          if (notes.isEmpty)
            const Text(
              'Crée une note avant de programmer un rappel.',
            )
          else ...[
            const Text('Choisir une note'),
            const SizedBox(height: 8),

            DropdownButton<int>(
              value: noteId,
              isExpanded: true,
              items: notes.map((note) {
                return DropdownMenuItem<int>(
                  value: note.id,
                  child: Text(
                    note.titre,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (valeur) {
                setState(() {
                  noteId = valeur;
                });
              },
            ),

            const SizedBox(height: 18),

            ListTile(
              leading: const Icon(
                Icons.calendar_month_rounded,
                color: AppTheme.primary,
              ),
              title: const Text('Date du rappel'),
              subtitle: Text(
                dateSelectionnee == null
                    ? 'Choisir une date'
                    : formaterDate(dateSelectionnee!),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: choisirDate,
            ),

            const Divider(),

            ListTile(
              leading: const Icon(
                Icons.schedule_rounded,
                color: AppTheme.primary,
              ),
              title: const Text('Heure du rappel'),
              subtitle: Text(
                heureSelectionnee == null
                    ? 'Choisir une heure'
                    : heureSelectionnee!.format(context),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: choisirHeure,
            ),

            const SizedBox(height: 22),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: enregistrement ||
                        widget.service.verification
                    ? null
                    : programmerRappel,
                icon: const Icon(Icons.alarm_add_rounded),
                label: const Text('Programmer le rappel'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget creerCarte(Reminder rappel) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(15),

        leading: CircleAvatar(
          backgroundColor: rappel.termine
              ? const Color(0xFFDCFCE7)
              : const Color(0xFFECEAFF),
          child: Icon(
            rappel.termine
                ? Icons.check_rounded
                : Icons.alarm_rounded,
            color: rappel.termine
                ? Colors.green
                : AppTheme.primary,
          ),
        ),

        title: Text(
          rappel.titre,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            Text(formaterDateHeure(rappel.date)),
            const SizedBox(height: 5),
            Text(
              rappel.termine ? 'Terminé' : 'Programmé',
              style: TextStyle(
                color: rappel.termine
                    ? Colors.green
                    : AppTheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),

        trailing: IconButton(
          tooltip: 'Supprimer le rappel',
          icon: const Icon(
            Icons.delete_outline_rounded,
            color: Color(0xFFD95870),
          ),
          onPressed: widget.service.verification
              ? null
              : () async {
                  try {
                    await widget.service.supprimer(rappel.id);
                  } catch (_) {
                    if (mounted) {
                      message('Erreur de suppression');
                    }
                  }
                },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FC),

      appBar: AppBar(
        centerTitle: true,
        backgroundColor: const Color(0xFFF5F3FC),
        title: const Text(
          'Rappels',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: chargement
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : erreurChargement
              ? const Center(
                  child: Text('Erreur de chargement des notes'),
                )
              : ListenableBuilder(
                  listenable: widget.service,
                  builder: (context, child) {
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 760,
                        ),
                        child: ListView(
                          padding: const EdgeInsets.all(22),
                          children: [
                            creerBandeau(),
                            const SizedBox(height: 25),

                            if (widget.service.erreur)
                              const Text(
                                'Erreur de vérification des rappels',
                                style: TextStyle(color: Colors.red),
                              ),

                            creerFormulaire(),
                            const SizedBox(height: 28),

                            const Text(
                              'Rappels programmés',
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 15),

                            if (widget.service.rappels.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(30),
                                child: Center(
                                  child: Text('Aucun rappel'),
                                ),
                              )
                            else
                              ...widget.service.rappels.map(
                                creerCarte,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}