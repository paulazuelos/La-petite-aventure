/// Espace insécable fine entre les milliers.
const _thousands = '\u202f';

/// « 1 305 », « 2,35 ».
String formatNumber(num value) {
  final negative = value < 0;
  var text = value.abs() is int || value == value.roundToDouble()
      ? value.abs().round().toString()
      : value.abs().toStringAsFixed(6).replaceFirst(RegExp(r'0+$'), '');
  final [whole, ...rest] = text.split('.');
  final groups = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) groups.write(_thousands);
    groups.write(whole[i]);
  }
  text = rest.isEmpty || rest.first.isEmpty
      ? '$groups'
      : '$groups,${rest.first}';
  return negative ? '−$text' : text;
}

/// « 5,75 € », « 80 c » ; toujours deux chiffres pour les centimes.
String formatEuros(int cents) {
  if (cents % 100 == 0) return '${formatNumber(cents ~/ 100)} €';
  return '${formatNumber(cents ~/ 100)},${'${cents % 100}'.padLeft(2, '0')} €';
}

const _units = [
  'zéro', 'un', 'deux', 'trois', 'quatre', 'cinq', 'six', 'sept', 'huit', //
  'neuf', 'dix', 'onze', 'douze', 'treize', 'quatorze', 'quinze', 'seize',
  'dix-sept', 'dix-huit', 'dix-neuf',
];
const _tens = ['', '', 'vingt', 'trente', 'quarante', 'cinquante', 'soixante'];

/// Nombre en lettres, avec les traits d'union de l'orthographe de 1990.
String numberInWords(int n) {
  if (n < 20) return _units[n];
  if (n < 70) return _joinTens(_tens[n ~/ 10], n % 10);
  if (n < 80) {
    return n == 71 ? 'soixante-et-onze' : 'soixante-${_units[n - 60]}';
  }
  if (n < 100) {
    return n == 80 ? 'quatre-vingts' : 'quatre-vingt-${_units[n - 80]}';
  }
  if (n < 1000) return _joinGroup(n, 100, 'cent', plural: true);
  if (n < 1000000) return _joinGroup(n, 1000, 'mille');
  final millions = n ~/ 1000000;
  final head = '${numberInWords(millions)}-million${millions > 1 ? 's' : ''}';
  final rest = n % 1000000;
  return rest == 0 ? head : '$head-${numberInWords(rest)}';
}

String _joinTens(String ten, int unit) => switch (unit) {
  0 => ten,
  1 => '$ten-et-un',
  _ => '$ten-${_units[unit]}',
};

String _joinGroup(int n, int size, String name, {bool plural = false}) {
  final count = n ~/ size;
  final rest = n % size;
  // « quatre-vingt-mille », « deux-cent-mille » : pas de s devant mille.
  final prefix = count == 1
      ? ''
      : '${numberInWords(count).replaceFirst(RegExp(r'(?<=vingt|cent)s$'), '')}-';
  if (rest == 0) return '$prefix$name${plural && count > 1 ? 's' : ''}';
  return '$prefix$name-${numberInWords(rest)}';
}

/// « 1er », « 2e ».
String ordinal(int n) => n == 1 ? '1er' : '${n}e';

String ordinalInWords(int n) => const [
  '', 'premier', 'deuxième', 'troisième', 'quatrième', 'cinquième', //
  'sixième', 'septième', 'huitième', 'neuvième', 'dixième',
][n];
