/// Les quatre compagnons. [name] sert aussi de code dans la base et de début
/// de nom de fichier dans `assets/companions/`.
enum Companion { coco, hulotte, filou, nino }

/// Les cinq attitudes dessinées pour chaque compagnon.
enum CompanionMood {
  welcome('accueil'),
  encouragement('encouragement'),
  joy('joie'),
  yawn('baillement'),
  sleep('sommeil');

  const CompanionMood(this.fileCode);

  final String fileCode;
}
