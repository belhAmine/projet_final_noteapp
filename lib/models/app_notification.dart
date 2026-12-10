class AppNotification {
  final String titre;
  final String message;
  final String type;
  final DateTime date;
  bool lue;

  AppNotification({
    required this.titre,
    required this.message,
    required this.type,
    required this.date,
    this.lue = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'titre': titre,
      'message': message,
      'type': type,
      'date': date.toIso8601String(),
      'lue': lue,
    };
  }

  factory AppNotification.fromJson(
    Map<String, dynamic> json,
  ) {
    return AppNotification(
      titre: json['titre'] as String,
      message: json['message'] as String,
      type: json['type'] as String,
      date: DateTime.parse(json['date'] as String),
      lue: json['lue'] as bool? ?? false,
    );
  }
}