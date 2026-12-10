class Reminder {
  final int id;
  final int noteId;
  final String titre;
  final DateTime date;
  bool termine;

  Reminder({
    required this.id,
    required this.noteId,
    required this.titre,
    required this.date,
    this.termine = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'noteId': noteId,
      'titre': titre,
      'date': date.toIso8601String(),
      'termine': termine,
    };
  }

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'] as int,
      noteId: json['noteId'] as int,
      titre: json['titre'] as String,
      date: DateTime.parse(json['date'] as String),
      termine: json['termine'] as bool? ?? false,
    );
  }
}
