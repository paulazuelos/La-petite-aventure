import 'dart:math';

/// Une journée de jeu d'un enfant.
class DayLog {
  const DayLog({
    required this.day,
    this.seconds = 0,
    this.extensions = 0,
    this.endAnnounced = false,
  });

  /// Durée d'une prolongation accordée par le parent (EF-18).
  static const extension = Duration(minutes: 5);

  /// Durée supposée d'un exercice, tant que l'enfant n'en a pas joué.
  static const defaultExercise = Duration(seconds: 90);

  final String day;
  final int seconds;
  final int extensions;
  final bool endAnnounced;

  DayLog copyWith({int? seconds, int? extensions, bool? endAnnounced}) =>
      DayLog(
        day: day,
        seconds: seconds ?? this.seconds,
        extensions: extensions ?? this.extensions,
        endAnnounced: endAnnounced ?? this.endAnnounced,
      );

  int remaining(int dailyMinutes) =>
      dailyMinutes * 60 + extensions * extension.inSeconds - seconds;

  /// La prolongation compte à partir de maintenant : cinq vraies minutes, même
  /// si le dernier exercice a dépassé la limite.
  DayLog extended(int dailyMinutes) {
    final late = max(0, -remaining(dailyMinutes));
    return copyWith(
      seconds: seconds - late,
      extensions: extensions + 1,
      endAnnounced: false,
    );
  }

  /// Nombre d'exercices annoncé avant la fin, ou `null` si la fin est loin
  /// (EF-11). Au moins 1.
  int? exercisesLeft(int dailyMinutes, Duration average) {
    final left = remaining(dailyMinutes);
    final one = max(20, average.inSeconds);
    if (left <= 0 || left > one * 2) return null;
    return max(1, left ~/ one);
  }
}

/// Reculer l'horloge ne rend pas de temps de jeu : le jour ne revient jamais en
/// arrière.
String effectiveDay(String today, String? lastDay) =>
    lastDay != null && lastDay.compareTo(today) > 0 ? lastDay : today;

/// Durée moyenne des derniers exercices.
Duration averageDuration(Iterable<Duration> durations) {
  final known = durations.where((d) => d > Duration.zero).toList();
  if (known.isEmpty) return DayLog.defaultExercise;
  final recent = known.sublist(max(0, known.length - 20));
  final total = recent.fold(Duration.zero, (sum, d) => sum + d);
  return total ~/ recent.length;
}
