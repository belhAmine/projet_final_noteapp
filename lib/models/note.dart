class Note {
  final int id;

  String titre;
  String contenu;
  String categorie;
  DateTime date;
  bool favori;

  // IDENTIFIANTS DES PHOTOS FIRESTORE
  List<String> photoIds;

  // CONSTRUCTEUR
  Note({
    required this.id,
    required this.titre,
    required this.contenu,
    required this.categorie,
    required this.date,
    this.favori = false,
    List<String>? photoIds,
  }) : photoIds = List<String>.of(photoIds ?? []);

  // CONVERTIR UNE NOTE EN JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titre': titre,
      'contenu': contenu,
      'categorie': categorie,
      'date': date.toIso8601String(),
      'favori': favori,
      'photoIds': photoIds,
    };
  }

  // RECONSTRUIRE UNE NOTE DEPUIS JSON
  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'] as int,
      titre: json['titre'] as String,
      contenu: json['contenu'] as String,
      categorie: json['categorie'] as String,
      date: DateTime.parse(json['date'] as String),
      favori: json['favori'] as bool? ?? false,
      photoIds: List<String>.from(json['photoIds'] ?? []),
    );
  }

  // VERIFIER SI LA NOTE CONTIENT DES PHOTOS
  bool get contientPhotos => photoIds.isNotEmpty;

  // NOMBRE DE PHOTOS
  int get nombrePhotos => photoIds.length;

  // AJOUTER UNE PHOTO
  void ajouterPhoto(String photoId) {
    if (!photoIds.contains(photoId)) {
      photoIds.add(photoId);
    }
  }

  // RETIRER UNE PHOTO DE LA NOTE
  void retirerPhoto(String photoId) {
    photoIds.remove(photoId);
  }
}
