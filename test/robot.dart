import 'dart:collection';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:la_petite_aventure/domain/games/grid_check.dart';
import 'package:la_petite_aventure/domain/games/question.dart';
import 'package:la_petite_aventure/ui/games/clock_game.dart';
import 'package:la_petite_aventure/ui/games/coins_game.dart';
import 'package:la_petite_aventure/ui/games/drag_game.dart';
import 'package:la_petite_aventure/ui/games/game_parts.dart';
import 'package:la_petite_aventure/ui/games/game_view.dart';
import 'package:la_petite_aventure/ui/games/match_game.dart';
import 'package:la_petite_aventure/ui/games/number_line_game.dart';
import 'package:la_petite_aventure/ui/games/number_pad.dart';
import 'package:la_petite_aventure/ui/games/rhythm_game.dart';
import 'package:la_petite_aventure/ui/games/svg_path.dart';
import 'package:la_petite_aventure/ui/games/text_game.dart';
import 'package:la_petite_aventure/ui/games/trace_game.dart';
import 'package:material_ui/material_ui.dart';

/// Répond à une question en touchant l'écran, comme un enfant.
class Robot {
  Robot(this.tester);

  final WidgetTester tester;

  Finder _in(Type game, Finder matching) =>
      find.descendant(of: find.byType(game), matching: matching);
  Finder get _tiles => _in(GameView, find.byType(GameTile));

  Future<void> _tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump();
  }

  Future<void> _tapAt(Offset at) async {
    await tester.tapAt(at);
    await tester.pump(const Duration(milliseconds: 20));
  }

  Future<void> validate() => _tap(find.byType(ValidateButton));

  Future<void> _type(String text) async {
    for (final key in text.split('')) {
      await _tap(_in(NumberPad, find.text(key)));
    }
  }

  /// Donne la bonne réponse.
  Future<void> solve(Question question) async {
    switch (question) {
      case ChoiceQuestion q:
        for (final index in q.answers) {
          await _tap(_tiles.at(index));
        }
        if (q.multiple) await validate();
      case CountQuestion q:
        await _tap(_tiles.at(q.choices.indexOf(q.objects.count)));
      case DragQuestion q:
        await _drag(q);
      case TraceQuestion q:
        await _trace(q);
      case RhythmQuestion q:
        await _drum(q.beats);
      case OrderQuestion q:
        final left = [for (var i = 0; i < q.items.length; i++) i];
        for (final index in q.orders.first) {
          await _tap(_tiles.at(left.indexOf(index)));
          left.remove(index);
        }
      case LettersQuestion q:
        final used = <int>{};
        for (final letters in q.answer) {
          final tile = [
            for (final (i, text) in q.tiles.indexed)
              if (text == letters && !used.contains(i)) i,
          ].first;
          used.add(tile);
          await _tap(_tiles.at(tile));
        }
      case MatchQuestion q:
        await (q.memory ? _memory(q) : _match(q));
      case PadQuestion q:
        for (final answer in q.answers) {
          await _type(_french(answer));
          // Valider conduit à la case vide suivante, puis contrôle le tout.
          await validate();
        }
      case NumberLineQuestion q:
        final tick = ((q.target - q.min) / q.step).round();
        final last = ((q.max - q.min) / q.step).round();
        final line = _in(
          NumberLineGame,
          find.byWidgetPredicate((w) => w is SizedBox && w.height == 124),
        );
        await tester.ensureVisible(line);
        final box = tester.getRect(line);
        await _tapAt(
          Offset(box.left + 22 + (box.width - 44) * tick / last, box.center.dy),
        );
        await validate();
      case GridQuestion q:
        await _grid(q);
      case ClockQuestion q:
        final arrows = _in(ClockGame, find.byType(GameTile));
        for (var i = 0; i < q.hour % 12; i++) {
          await _tap(arrows.at(1));
        }
        if (!q.lockMinute) {
          for (var i = 0; i < q.minute ~/ q.minuteStep; i++) {
            await _tap(arrows.at(3));
          }
        }
        await validate();
      case CoinsQuestion q:
        await _pay(q);
      case ColumnsQuestion q:
        for (final step in q.steps) {
          await _type(step.digit.replaceAll(',', ''));
        }
      case TextQuestion q:
        final words = _in(
          TextGame,
          find.descendant(
            of: find.byType(Wrap),
            matching: find.byType(GestureDetector),
          ),
        );
        for (final index in q.target) {
          await _tap(words.at(index));
        }
        await validate();
    }
  }

  /// Donne une mauvaise réponse. Faux si ce jeu n'en a pas.
  Future<bool> fail(Question question) async {
    switch (question) {
      case ChoiceQuestion q:
        final wrong = [
          for (var i = 0; i < q.choices.length; i++)
            if (!q.answers.contains(i)) i,
        ];
        await _tap(_tiles.at(wrong.first));
        if (q.multiple) await validate();
      case CountQuestion q:
        await _tap(
          _tiles.at(q.choices.indexWhere((c) => c != q.objects.count)),
        );
      case DragQuestion q when !q.fill && q.zones.length > 1:
        final index = q.items.indexWhere((item) => item.zone != null);
        await _tap(_pieces.at(index));
        final other = q.zones.indexed.firstWhere(
          (z) => z.$1 != q.items[index].zone,
        );
        await _tap(_in(DragGame, find.byType(DragTarget<int>)).at(other.$1));
      case RhythmQuestion q:
        await _drum(q.beats + 1);
      case PadQuestion q:
        for (final answer in q.answers) {
          await _type(_french(answer + 1));
          await validate();
        }
      case NumberLineQuestion q:
        if ((q.target - q.min).abs() <= q.step) return false;
        await validate();
      case GridQuestion(mode: GridMode.program):
        await _tap(_tiles.at(1));
        await validate();
        await tester.pump(const Duration(seconds: 2));
      case ClockQuestion():
        await _tap(_in(ClockGame, find.byType(GameTile)).at(0));
        await validate();
      case ColumnsQuestion q:
        final right = q.steps.first.digit.replaceAll(',', '');
        await _type(right.startsWith('9') ? '8' : '9');
      default:
        return false;
    }
    return true;
  }

  String _french(double value) => value
      .toStringAsFixed(6)
      .replaceAll(RegExp(r'\.?0+$'), '')
      .replaceAll('.', ',');

  Finder get _pieces => _in(
    DragGame,
    find.byWidgetPredicate((w) => '${w.runtimeType}' == '_DragPiece'),
  );

  Future<void> _drag(DragQuestion q) async {
    final zones = _in(DragGame, find.byType(DragTarget<int>));
    if (q.fill) {
      for (final (zone, data) in q.zones.indexed) {
        for (var i = 0; i < (data.count ?? 0); i++) {
          await _tap(_pieces.first);
          if (q.zones.length > 1) await _tap(zones.at(zone));
        }
      }
      return validate();
    }
    final pool = [for (var i = 0; i < q.items.length; i++) i];
    for (final (index, item) in q.items.indexed) {
      if (item.zone case final zone?) {
        await _tap(_pieces.at(pool.indexOf(index)));
        await _tap(zones.at(zone));
        pool.remove(index);
      }
    }
  }

  Future<void> _trace(TraceQuestion q) async {
    final area = tester.getRect(
      _in(
        TraceGame,
        find.descendant(
          of: find.byType(GestureDetector),
          matching: find.byType(CustomPaint),
        ),
      ).first,
    );
    final scale = (area.width - 52) / q.width;
    Offset at(Offset p) => area.topLeft + const Offset(26, 26) + p * scale;
    for (final stroke in q.strokes) {
      final points = samplePath(parseSvgPath(stroke), step: 6);
      final finger = await tester.startGesture(at(points.first));
      for (final point in [...points.skip(1), points.last]) {
        await finger.moveTo(at(point));
        await tester.pump(const Duration(milliseconds: 8));
      }
      await finger.up();
      await tester.pump();
    }
  }

  Future<void> _drum(int beats) async {
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 6));
    final drum = _in(RhythmGame, find.byType(AnimatedScale));
    await tester.ensureVisible(drum);
    for (var i = 0; i < beats; i++) {
      await tester.tap(drum);
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.pump(RhythmGame.silence);
  }

  Future<void> _match(MatchQuestion q) async {
    final order = q.rightOrder.isEmpty
        ? [for (var i = 0; i < q.pairs.length; i++) i]
        : q.rightOrder;
    for (var i = 0; i < q.pairs.length; i++) {
      await _tap(_tiles.at(2 * i));
      await _tap(_tiles.at(2 * order.indexOf(i) + 1));
    }
  }

  Future<void> _memory(MatchQuestion q) async {
    final cards = _in(MatchGame, find.byType(GestureDetector));
    for (var pair = 0; pair < q.pairs.length; pair++) {
      for (final card in [2 * pair, 2 * pair + 1]) {
        await _tap(cards.at(q.rightOrder.indexOf(card)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }
  }

  Future<void> _pay(CoinsQuestion q) async {
    final pieces = _in(
      CoinsGame,
      find.byWidgetPredicate(
        (w) => w is GestureDetector && w.behavior == HitTestBehavior.opaque,
      ),
    );
    // Le moins de pièces possible, ou le nombre demandé.
    var ways = <int, List<int>>{0: []};
    for (var count = 1; count <= 20; count++) {
      final next = <int, List<int>>{};
      for (final MapEntry(key: sum, value: way) in ways.entries) {
        for (final value in q.offered) {
          if (sum + value <= q.target) next[sum + value] ??= [...way, value];
        }
      }
      ways = next;
      final way = ways[q.target];
      if (way == null || (q.exactCount ?? count) != count) continue;
      for (final value in way) {
        await _tap(pieces.at(q.offered.indexOf(value)));
      }
      return validate();
    }
    fail_('${q.target} centimes : aucune façon de payer');
  }

  Never fail_(String message) => throw TestFailure(message);

  Future<void> _grid(GridQuestion q) async {
    final nodes = q.mode == GridMode.segments || q.points.isNotEmpty;
    Future<void> tap((int, int) place) {
      final board = tester.getRect(
        _in(
          GameView,
          find.byWidgetPredicate(
            (w) =>
                w is Semantics &&
                (w.properties.label ?? '').startsWith('Quadrillage'),
          ),
        ),
      );
      final side = board.width / (q.columns + (nodes ? 1 : 0));
      return _tapAt(
        board.topLeft + Offset(place.$1 + .5, place.$2 + .5) * side,
      );
    }

    switch (q.mode) {
      case GridMode.cells:
        for (final cell in q.expected) {
          await tap(cell);
        }
        await validate();
      case GridMode.pick:
        await tap(q.expected.first);
      case GridMode.segments:
        for (final segment in q.model) {
          await tap(segment.a);
          await tap(segment.b);
        }
        await validate();
      case GridMode.program:
        final moves = q.turtle
            ? [RobotMove.turnLeft, RobotMove.forward, RobotMove.turnRight]
            : [RobotMove.left, RobotMove.up, RobotMove.down, RobotMove.right];
        final program = shortestProgram(q, moves);
        if (program == null) fail_('aucun programme de ${q.maxSteps} ordres');
        for (final move in program) {
          await _tap(_tiles.at(moves.indexOf(move)));
        }
        await validate();
        for (var i = 0; i <= program.length + 1; i++) {
          await tester.pump(const Duration(milliseconds: 330));
        }
    }
  }
}

/// Le plus court programme qui mène à l'arrivée, ou `null`.
List<RobotMove>? shortestProgram(GridQuestion q, List<RobotMove> moves) {
  final queue = Queue<List<RobotMove>>()..add([]);
  final seen = <Object>{};
  while (queue.isNotEmpty) {
    final program = queue.removeFirst();
    final run = runProgram(q, program);
    if (run.crashed || !seen.add(run.path.last)) continue;
    if (run.path.last.$1 == q.goal) return program;
    if (program.length == max(1, q.maxSteps)) continue;
    for (final move in moves) {
      queue.add([...program, move]);
    }
  }
  return null;
}
