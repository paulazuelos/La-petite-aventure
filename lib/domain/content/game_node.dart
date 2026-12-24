import '../family/grade.dart';
import 'archipelago.dart';

/// Un nœud de la carte, lu dans son fichier `assets/content/nodes/<code>.json`.
class GameNode {
  const GameNode({
    required this.code,
    required this.archipelago,
    required this.branch,
    required this.grade,
    required this.rank,
    required this.notion,
    required this.game,
    required this.interaction,
    required this.instruction,
    required this.rule,
    required this.tip,
    required this.levels,
  });

  factory GameNode.fromJson(Map<String, Object?> json) => GameNode(
    code: json['code']! as String,
    archipelago: Archipelago.fromCode(json['archipel']! as String),
    branch: json['branche']! as String,
    grade: Grade.fromCode(json['classe']! as String),
    rank: json['rang']! as int,
    notion: json['notion']! as String,
    game: json['jeu']! as String,
    interaction: json['interaction']! as String,
    instruction: json['consigne']! as String,
    rule: json['regle']! as String,
    tip: json['astuce']! as String,
    levels: [
      for (final level in json['paliers']! as List)
        LevelSpec.fromJson((level as Map).cast<String, Object?>()),
    ],
  );

  final String code;
  final Archipelago archipelago;
  final String branch;
  final Grade grade;

  /// Place dans la branche, toutes classes confondues.
  final int rank;
  final String notion;
  final String game;
  final String interaction;
  final String instruction;
  final String rule;
  final String tip;
  final List<LevelSpec> levels;
}

/// Un palier : le générateur qui tire les questions et ses réglages.
class LevelSpec {
  const LevelSpec({
    required this.description,
    required this.generator,
    this.params = const {},
    this.questions = const [],
  });

  factory LevelSpec.fromJson(Map<String, Object?> json) => LevelSpec(
    description: json['description']! as String,
    generator: json['generateur']! as String,
    params: ((json['reglages'] as Map?) ?? const {}).cast<String, Object?>(),
    questions: (json['questions'] as List?)?.cast<Object>() ?? const [],
  );

  final String description;
  final String generator;
  final Map<String, Object?> params;

  /// Banque de questions, au format attendu par le générateur.
  final List<Object> questions;

  /// Longueur de la série et score demandé (« Contre la montre »).
  int get length => params['serie'] as int? ?? 5;
  int? get required => params['reussite'] as int?;
}
