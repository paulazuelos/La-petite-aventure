import 'package:material_ui/material_ui.dart';

import '../../domain/games/question.dart';
import 'choice_game.dart';
import 'clock_game.dart';
import 'coins_game.dart';
import 'columns_game.dart';
import 'count_game.dart';
import 'drag_game.dart';
import 'game_host.dart';
import 'grid_game.dart';
import 'letters_game.dart';
import 'match_game.dart';
import 'number_line_game.dart';
import 'order_game.dart';
import 'pad_game.dart';
import 'rhythm_game.dart';
import 'text_game.dart';
import 'trace_game.dart';

/// Choisit l'interaction d'une question.
class GameView extends StatelessWidget {
  const GameView(this.question, this.host, {super.key});

  final Question question;
  final GameHost host;

  @override
  Widget build(BuildContext context) => switch (question) {
    final ChoiceQuestion q => ChoiceGame(q, host),
    final CountQuestion q => CountGame(q, host),
    final DragQuestion q => DragGame(q, host),
    final TraceQuestion q => TraceGame(q, host),
    final RhythmQuestion q => RhythmGame(q, host),
    final OrderQuestion q => OrderGame(q, host),
    final LettersQuestion q => LettersGame(q, host),
    final MatchQuestion q => MatchGame(q, host),
    final PadQuestion q => PadGame(q, host),
    final NumberLineQuestion q => NumberLineGame(q, host),
    final GridQuestion q => GridGame(q, host),
    final ClockQuestion q => ClockGame(q, host),
    final CoinsQuestion q => CoinsGame(q, host),
    final ColumnsQuestion q => ColumnsGame(q, host),
    final TextQuestion q => TextGame(q, host),
  };
}
