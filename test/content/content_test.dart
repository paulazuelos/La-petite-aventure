import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:la_petite_aventure/domain/content/archipelago.dart';
import 'package:la_petite_aventure/domain/content/game_node.dart';
import 'package:la_petite_aventure/domain/content/lexicon.dart';
import 'package:la_petite_aventure/domain/games/generators/registry.dart';
import 'package:la_petite_aventure/domain/games/question.dart';
import 'package:la_petite_aventure/domain/games/series.dart';
import 'package:la_petite_aventure/domain/games/visual.dart';

/// Contrôle de tous les fichiers de contenu : c'est ce qui permet d'ajouter un
/// nœud sans toucher au code.
void main() {
  final nodes = [
    for (final file in Directory('assets/content/nodes').listSync())
      GameNode.fromJson(
        (jsonDecode(File(file.path).readAsStringSync()) as Map)
            .cast<String, Object?>(),
      ),
  ]..sort((a, b) => a.code.compareTo(b.code));
  final lexicon = Lexicon.fromJson(
    (jsonDecode(File('assets/content/lexique.json').readAsStringSync()) as Map)
        .cast<String, Object?>(),
  );
  final images = {
    for (final file in Directory('assets/images').listSync())
      file.uri.pathSegments.last.replaceAll('.svg', ''),
  };

  test('les 261 nœuds sont complets', () {
    expect(nodes, hasLength(261));
    expect(nodes.map((n) => n.code).toSet(), hasLength(261));
    for (final node in nodes) {
      expect(node.levels, hasLength(3), reason: node.code);
      for (final text in [node.rule, node.tip, node.instruction, node.game]) {
        expect(text.trim(), isNotEmpty, reason: node.code);
      }
      for (final level in node.levels) {
        expect(generators, contains(level.generator), reason: node.code);
      }
    }
  });

  test('chaque branche se suit sans trou, dans l’ordre des classes', () {
    for (final archipelago in Archipelago.values) {
      final branches = nodes.where((n) => n.archipelago == archipelago);
      for (final name in {for (final n in branches) n.branch}) {
        final branch = branches.where((n) => n.branch == name).toList()
          ..sort((a, b) => a.rank.compareTo(b.rank));
        expect(branch.map((n) => n.rank), [
          for (var i = 1; i <= branch.length; i++) i,
        ], reason: name);
        final grades = branch.map((n) => n.grade.index).toList();
        expect(grades, [...grades]..sort(), reason: name);
      }
    }
  });

  // Tirages par palier : `--dart-define=TIRAGES=200` pour un contrôle poussé.
  const series = int.fromEnvironment('TIRAGES', defaultValue: 12);

  test('chaque palier tire des questions justes et différentes', () {
    final problems = <String>{};
    for (final node in nodes) {
      for (var level = 1; level <= 3; level++) {
        final where = '${node.code} palier $level';
        for (var seed = 0; seed < series; seed++) {
          final List<Question> questions;
          try {
            questions = drawSeries(node, level, seed: seed, lexicon: lexicon);
          } on Object catch (error, stack) {
            problems.add(
              '$where : $error ${'$stack'.split('\n').take(3).join(' ')}',
            );
            break;
          }
          for (var i = 1; i < questions.length; i++) {
            if (questions[i].key == questions[i - 1].key) {
              problems.add('$where : même question deux fois de suite');
            }
          }
          for (final question in questions) {
            for (final problem in check(question, images)) {
              problems.add('$where : $problem');
            }
          }
        }
      }
    }
    expect(problems.toList()..sort(), isEmpty, reason: problems.join('\n'));
  });
}

Iterable<String> check(Question question, Set<String> images) sync* {
  if (question.solution.trim().isEmpty) yield 'solution vide';
  for (final visual in visualsOf(question)) {
    if (visual is ImageVisual && !images.contains(visual.name)) {
      yield 'image absente ${visual.name}';
    }
  }
  switch (question) {
    case ChoiceQuestion(:final choices, :final answers, :final multiple):
      if (choices.length < 2) yield 'moins de deux choix';
      if (answers.isEmpty || answers.any((a) => a < 0 || a >= choices.length)) {
        yield 'bonne réponse absente (${question.key})';
      }
      if (!multiple && answers.length != 1) yield 'plusieurs bonnes réponses';
      final texts = [
        for (final c in choices)
          if (c is TextVisual) c.text,
      ];
      if (texts.toSet().length != texts.length) {
        yield 'deux choix pareils : $texts';
      }
    case OrderQuestion(:final items, :final orders):
      if (orders.isEmpty) yield 'aucun ordre juste (${question.key})';
      if (items.length < 2) yield 'rien à ranger';
      for (final order in orders) {
        if (order.toSet().length != order.length || order.contains(-1)) {
          yield 'ordre mal formé (${question.key})';
        }
      }
    case PadQuestion(:final answers, :final labels, :final decimal):
      if (answers.isEmpty) yield 'aucune réponse attendue';
      if (labels.isNotEmpty && labels.length != answers.length) {
        yield 'étiquettes et réponses ne vont pas ensemble';
      }
      for (final a in answers) {
        if (a < 0) yield 'réponse négative (${question.text})';
        if (!decimal && a != a.roundToDouble()) {
          yield 'réponse décimale sans virgule (${question.text})';
        }
      }
    case DragQuestion(:final items, :final zones, :final fill):
      if (zones.isEmpty || items.isEmpty) yield 'rien à déplacer';
      for (final item in items) {
        if (item.zone case final z? when z >= zones.length) {
          yield 'zone absente';
        }
      }
      if (fill) {
        final wanted = zones.fold(0, (s, z) => s + (z.count ?? 0));
        if (wanted > items.length) yield 'pas assez d’objets (${question.key})';
      }
    case LettersQuestion(:final answer, :final tiles):
      final left = [...tiles];
      if (!answer.every(left.remove)) yield 'lettres manquantes';
    case TextQuestion(:final target, :final words):
      if (target.isEmpty || target.any((t) => t >= words.length)) {
        yield 'réponse absente du texte (${question.key})';
      }
    case GridQuestion(:final expected, :final model, :final mode):
      if (mode == GridMode.segments && model.isEmpty) yield 'figure vide';
      if ((mode == GridMode.cells || mode == GridMode.pick) &&
          expected.isEmpty) {
        yield 'aucune case attendue';
      }
    case MatchQuestion(:final pairs):
      if (pairs.length < 2) yield 'pas assez de paires';
    case ColumnsQuestion(:final steps, :final grid):
      for (final step in steps) {
        if (step.row >= grid.length || step.column >= grid[step.row].length) {
          yield 'case hors de l’opération (${question.key})';
        }
      }
    case NumberLineQuestion(:final target, :final min, :final max):
      if (target < min || target > max) yield 'nombre hors de la ligne';
    case CountQuestion(:final choices, :final objects):
      if (!choices.contains(objects.count)) yield 'bon nombre absent';
    case TraceQuestion(:final strokes):
      if (strokes.isEmpty) yield 'aucun trait';
    case RhythmQuestion(:final beats):
      if (beats < 1) yield 'aucune syllabe';
    case CoinsQuestion(:final target):
      if (target <= 0) yield 'somme nulle';
    case ClockQuestion():
  }
}

Iterable<Visual> visualsOf(Question question) sync* {
  Iterable<Visual> inside(Visual? visual) sync* {
    if (visual == null) return;
    yield visual;
    switch (visual) {
      case RowVisual(:final children) || ColumnVisual(:final children):
        for (final child in children) {
          yield* inside(child);
        }
      case SceneVisual(:final pieces):
        for (final piece in pieces) {
          yield* inside(piece.visual);
        }
      default:
    }
  }

  yield* inside(question.visual);
  switch (question) {
    case ChoiceQuestion(:final choices):
      for (final choice in choices) {
        yield* inside(choice);
      }
    case OrderQuestion(:final items):
      for (final item in items) {
        yield* inside(item);
      }
    case DragQuestion(:final items):
      for (final item in items) {
        yield* inside(item.visual);
      }
    case MatchQuestion(:final pairs):
      for (final (a, b) in pairs) {
        yield* inside(a);
        yield* inside(b);
      }
    default:
  }
}
