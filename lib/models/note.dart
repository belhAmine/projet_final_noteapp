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
}