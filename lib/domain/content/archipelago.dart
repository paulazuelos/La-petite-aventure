/// Les six archipels de la carte (DEC-08), dans leur ordre d'affichage.
enum Archipelago {
  reading('Lecture'),
  writing('Écriture'),
  language('Langue'),
  numbers('Nombres'),
  calculation('Calcul'),
  shapes('Formes et mesures');

  const Archipelago(this.code);

  /// Nom utilisé dans le catalogue des exercices. Il ne change jamais.
  final String code;

  static Archipelago fromCode(String code) =>
      values.firstWhere((archipelago) => archipelago.code == code);
}
