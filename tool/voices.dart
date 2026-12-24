import 'dart:convert';
import 'dart:io';

import 'package:la_petite_aventure/domain/content/game_node.dart';
import 'package:la_petite_aventure/domain/content/lexicon.dart';
import 'package:la_petite_aventure/domain/games/question.dart';
import 'package:la_petite_aventure/domain/games/series.dart';
import 'package:la_petite_aventure/domain/games/visual.dart';
import 'package:la_petite_aventure/domain/session/speech_line.dart';

/// Voix enregistrées, voir `docs/CONTENU.md`. [folder] contient les listes de
/// textes (`voix-fixes.csv`) et les sons encodés (`opus/`).
///
///     dart run tool/voices.dart textes DOSSIER   liste les phrases des questions
///     dart run tool/voices.dart ranger DOSSIER   copie les sons dans assets/voice
void main(List<String> arguments) {
  final run = switch (arguments) {
    ['textes', final folder] => () => _listTexts(folder),
    ['ranger', final folder] => () => _install(folder),
    _ => null,
  };
  if (run == null) {
    stderr.writeln('Usage : dart run tool/voices.dart textes|ranger DOSSIER');
    exitCode = 64;
    return;
  }
  run();
}

const _fixed = 'voix-fixes.csv';
const _questions = 'voix-questions.csv';
const _output = 'assets/voice';

/// Tirages par palier : assez pour voir passer toutes les banques.
const _series = 80;

/// Écrit les textes sans nombre que l'application peut dire et qui ne sont pas
/// dans [_fixed]. Un énoncé avec des nombres reste à la voix du téléphone.
void _listTexts(String folder) {
  final known = {
    for (final row in _readCsv(File('$folder/$_fixed'))) ..._keysOf(row),
  };
  final texts = <String, String>{};
  void add(String category, String line) {
    for (final part in parseSpeech(line)) {
      if (part case SpokenText(:final text)
          when !known.contains(text) && !text.contains(RegExp(r'\d|,\s*,'))) {
        texts.putIfAbsent(text, () => category);
      }
    }
  }

  _interfaceLines().forEach((line) => add('compagnon', line));
  final lexicon = Lexicon.fromJson(_json('assets/content/lexique.json'));
  final nodes = [
    for (final file in Directory('assets/content/nodes').listSync())
      GameNode.fromJson(_json(file.path)),
  ]..sort((a, b) => a.code.compareTo(b.code));
  for (final node in nodes) {
    for (var level = 1; level <= 3; level++) {
      for (var seed = 0; seed < _series; seed++) {
        for (final question in drawSeries(
          node,
          level,
          seed: seed,
          lexicon: lexicon,
        )) {
          add('question', question.instruction ?? '');
          add(
            'question',
            node.levels[level - 1].params['consigne'] as String? ?? '',
          );
          add('question', question.say);
          if (question is! ChoiceQuestion) continue;
          question.choiceSpeech?.forEach((line) => add('question', line));
          if (!node.grade.isKindergarten) continue;
          for (final choice in question.choices.whereType<TextVisual>()) {
            add('question', choice.label);
          }
        }
      }
    }
  }
  final ids = <String>{};
  final csv = StringBuffer('id,categorie,texte_affiche,texte_dit,a_relire\r\n');
  for (final MapEntry(key: text, value: category) in texts.entries) {
    final id = 'q_${_hash(text)}';
    if (!ids.add(id)) throw StateError('Deux textes ont le même code : $text');
    final field = '"${text.replaceAll('"', '""')}"';
    csv.write('$id,$category,$field,$field,\r\n');
  }
  File('$folder/$_questions').writeAsStringSync('$csv');
  final length = texts.keys.fold(0, (sum, text) => sum + text.length);
  stdout.writeln(
    '${texts.length} textes, $length caractères : $folder/$_questions',
  );
}

/// Phrases fixes de l'interface dites par le compagnon.
Iterable<String> _interfaceLines() sync* {
  final texts = _json('lib/l10n/app_fr.arb');
  for (final key in [
    'companionTitle', 'companionIntro', 'mapStart', 'mistyNode', //
    'feedbackRetry', 'resultNextLevel', 'resultChallenge', 'resultQuest',
  ]) {
    final text = texts[key]! as String;
    if (!text.startsWith('{')) {
      yield text;
      continue;
    }
    for (final match in RegExp(r'\w+\{([^{}]+)\}').allMatches(text)) {
      yield match[1]!;
    }
  }
}

/// Copie les sons encodés et écrit l'index lu par l'application.
void _install(String folder) {
  final output = Directory(_output);
  for (final old in output.listSync().whereType<File>()) {
    if (old.path.endsWith('.ogg')) old.deleteSync();
  }
  final index = <String, String>{};
  var missing = 0;
  var size = 0;
  for (final name in [_fixed, _questions]) {
    final list = File('$folder/$name');
    if (!list.existsSync()) continue;
    for (final row in _readCsv(list)) {
      final source = File('$folder/opus/${row.first}.ogg');
      if (!source.existsSync()) {
        missing++;
        continue;
      }
      final asset = '$_output/${row.first}.ogg';
      source.copySync(asset);
      size += source.lengthSync();
      _keysOf(row).forEach((key) => index.putIfAbsent(key, () => asset));
    }
  }
  File(
    '$_output/index.json',
  ).writeAsStringSync('${const JsonEncoder.withIndent(' ').convert(index)}\n');
  final megabytes = (size / 1e6).toStringAsFixed(1);
  stdout.writeln(
    '${index.length} textes enregistrés, $megabytes Mo, $missing sons absents.',
  );
}

/// Les textes que dit le son d'une ligne, comme les cherche `RecordedVoices`.
Set<String> _keysOf(List<String> row) {
  final [id, category, shown, spoken, ...] = row;
  final keys = switch (category) {
    // « 21 » finit la phrase, « 21, » annonce une suite.
    'nombre' => [
      '${shown.replaceAll('…', '')}'
          '${id.endsWith('_milieu') || id.endsWith('_suivie') ? ',' : ''}',
    ],
    'lettre' => [spoken],
    _ => [
      for (final part in parseSpeech(shown))
        if (part case SpokenText(:final text)) text,
    ],
  };
  // Une phrase coupée par un silence demanderait plusieurs sons.
  return {if (keys.length == 1) keys.single};
}

/// FNV-1a : le même texte garde le même code d'une fois sur l'autre.
String _hash(String text) {
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode(text)) {
    hash = ((hash ^ byte) * 0x01000193) & 0xffffffff;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}

Map<String, Object?> _json(String path) =>
    (jsonDecode(File(path).readAsStringSync()) as Map).cast<String, Object?>();

/// Lignes d'un CSV, sans l'en-tête.
List<List<String>> _readCsv(File file) {
  final field = RegExp(r'(?:"((?:[^"]|"")*)"|([^,\r\n]*))(,|\r?\n|$)');
  final rows = <List<String>>[];
  var row = <String>[];
  final text = file.readAsStringSync();
  var start = 0;
  while (start < text.length) {
    final match = field.matchAsPrefix(text, start)!;
    row.add(match[1]?.replaceAll('""', '"') ?? match[2]!);
    if (match[3] != ',') {
      rows.add(row);
      row = [];
    }
    start = match.end;
  }
  return rows.skip(1).toList();
}
