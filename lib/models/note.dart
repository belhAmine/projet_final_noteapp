class Note {
  int id;
  String titre;
  String contenu;
  String categorie;
  DateTime date;
  bool favori;

  Note({
    required this.id,
    required this.titre,
    required this.contenu,
    required this.categorie,
    required this.date,
    this.favori = false,
  });

  // Convertir une note en données JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titre': titre,
      'contenu': contenu,
      'categorie': categorie,
      'date': date.toIso8601String(),
      'favori': favori,
    };
  }

  // Recréer une note à partir des données JSON.
  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'] as int,
      titre: json['titre'] as String,
      contenu: json['contenu'] as String,
      categorie: json['categorie'] as String,
      date: DateTime.parse(json['date'] as String),
      favori: json['favori'] as bool,
    );
  }
}
