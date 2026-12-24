/// Remplace les espaces ordinaires par des espaces insécables avant la
/// ponctuation double, dans les guillemets et entre un nombre et son unité, pour
/// qu'aucun signe ne se retrouve seul en début de ligne.
String frenchSpaces(String text) => text
    .replaceAllMapped(RegExp(' ([?!;:»%€])'), (m) => '\u00A0${m[1]}')
    .replaceAll('« ', '«\u00A0')
    .replaceAllMapped(RegExp(r'(\d) (?=\d{3}(\D|$))'), (m) => '${m[1]}\u00A0');
