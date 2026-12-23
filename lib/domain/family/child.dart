import 'companion.dart';
import 'grade.dart';

/// Un enfant de la famille. Le nom peut être un surnom ; ni date de naissance
/// ni photo ne sont demandées.
class Child {
  const Child({
    this.id,
    required this.name,
    required this.grade,
    required this.dailyMinutes,
    this.companion,
  });

  /// `null` tant que l'enfant n'est pas enregistré.
  final int? id;
  final String name;
  final Grade grade;

  /// Temps de jeu maximal par jour.
  final int dailyMinutes;

  /// `null` tant que l'enfant n'a pas choisi.
  final Companion? companion;

  Child copyWith({
    int? id,
    String? name,
    Grade? grade,
    int? dailyMinutes,
    Companion? companion,
  }) => Child(
    id: id ?? this.id,
    name: name ?? this.name,
    grade: grade ?? this.grade,
    dailyMinutes: dailyMinutes ?? this.dailyMinutes,
    companion: companion ?? this.companion,
  );
}
