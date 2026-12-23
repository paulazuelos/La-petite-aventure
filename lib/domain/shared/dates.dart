/// Jour au format `AAAA-MM-JJ`, à l'heure du téléphone : la journée de jeu
/// change à minuit pour l'enfant, pas en temps universel.
String dayKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
