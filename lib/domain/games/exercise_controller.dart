import 'question.dart';

/// Ce que l'écran doit faire après une réponse.
enum Outcome {
  /// Bonne réponse : question suivante.
  right,

  /// Première erreur : l'enfant recommence.
  retry,

  /// Deuxième erreur : l'astuce s'ouvre et la bonne réponse est montrée, puis
  /// refaite.
  showAnswer,
}

/// Résultat d'une question terminée.
class QuestionResult {
  const QuestionResult({
    required this.question,
    required this.given,
    required this.attempts,
  });

  final Question question;

  /// Première réponse donnée : c'est elle qui renseigne le parent.
  final String given;
  final int attempts;
  bool get firstTry => attempts == 1;
}

/// Déroulé d'une série. Refuse toute réponse une fois la question réussie ou
/// la série finie.
class ExerciseController {
  ExerciseController(this.questions, {int? requiredScore})
    : assert(questions.isNotEmpty),
      requiredScore = requiredScore ?? (questions.length * .8).ceil();

  final List<Question> questions;

  /// Bonnes réponses du premier coup à obtenir : 4 sur 5.
  final int requiredScore;

  final List<QuestionResult> results = [];
  int _errors = 0;
  String? _firstGiven;
  bool _solved = false;

  int get index => results.length - (_solved ? 1 : 0);
  Question get current => questions[index];

  /// 0 au départ, 1 après une erreur, 2 quand la réponse est montrée.
  int get errors => _errors > 2 ? 2 : _errors;
  bool get solved => _solved;
  bool get finished => results.length == questions.length;
  int get score => results.where((result) => result.firstTry).length;
  bool get passed => finished && score >= requiredScore;

  Outcome answer({required bool correct, required String given}) {
    if (_solved) throw StateError('La question est déjà réussie.');
    _firstGiven ??= given;
    if (!correct) {
      _errors++;
      return _errors == 1 ? Outcome.retry : Outcome.showAnswer;
    }
    results.add(
      QuestionResult(
        question: current,
        given: _firstGiven!,
        attempts: _errors + 1,
      ),
    );
    _solved = true;
    return Outcome.right;
  }

  void next() {
    if (!_solved) throw StateError('La question n’est pas terminée.');
    if (finished) throw StateError('La série est finie.');
    _solved = false;
    _errors = 0;
    _firstGiven = null;
  }
}
