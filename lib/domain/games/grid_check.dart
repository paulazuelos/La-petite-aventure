import 'question.dart';

/// Ordres donnés au robot.
enum RobotMove { up, right, down, left, forward, turnLeft, turnRight }

/// Déplacements selon la direction : 0 haut, 1 droite, 2 bas, 3 gauche.
const _steps = [(0, -1), (1, 0), (0, 1), (-1, 0)];

/// Chemin suivi par le robot : chaque case et sa direction. S'arrête avant un
/// rocher ou un bord, et [crashed] devient vrai.
({List<((int, int), int)> path, bool crashed}) runProgram(
  GridQuestion question,
  List<RobotMove> program,
) {
  var (x, y) = question.start!;
  var heading = question.heading;
  final path = [((x, y), heading)];
  for (final move in program) {
    switch (move) {
      case RobotMove.turnLeft:
        heading = (heading + 3) % 4;
        path.add(((x, y), heading));
        continue;
      case RobotMove.turnRight:
        heading = (heading + 1) % 4;
        path.add(((x, y), heading));
        continue;
      case RobotMove.forward:
        break;
      case RobotMove.up || RobotMove.right || RobotMove.down || RobotMove.left:
        heading = move.index;
    }
    final next = (x + _steps[heading].$1, y + _steps[heading].$2);
    final outside =
        next.$1 < 0 ||
        next.$2 < 0 ||
        next.$1 >= question.columns ||
        next.$2 >= question.rows;
    if (outside || question.obstacles.contains(next)) {
      return (path: path, crashed: true);
    }
    (x, y) = next;
    path.add((next, heading));
  }
  return (path: path, crashed: false);
}

/// Coupe chaque segment aux nœuds qu'il traverse : tracer un côté en une ou
/// deux fois revient au même.
Set<GridSegment> unitSegments(Iterable<GridSegment> segments) {
  final units = <GridSegment>{};
  for (final segment in segments) {
    final (dx, dy) = (segment.b.$1 - segment.a.$1, segment.b.$2 - segment.a.$2);
    final count = dx.abs().gcd(dy.abs());
    for (var i = 0; i < count; i++) {
      (int, int) at(int k) =>
          (segment.a.$1 + dx ~/ count * k, segment.a.$2 + dy ~/ count * k);
      units.add(GridSegment(at(i), at(i + 1)));
    }
  }
  return units;
}

/// La figure tracée est-elle celle du modèle ? Avec `anywhere`, elle peut être
/// décalée.
bool matchesModel(GridQuestion question, Set<GridSegment> drawn) {
  final given = unitSegments(drawn);
  final model = unitSegments(question.model);
  if (given.length != model.length) return false;
  if (!question.anywhere) return given.containsAll(model);
  (int, int) corner(Set<GridSegment> segments) {
    final nodes = [
      for (final s in segments) ...[s.a, s.b],
    ];
    return (
      nodes.map((n) => n.$1).reduce((a, b) => a < b ? a : b),
      nodes.map((n) => n.$2).reduce((a, b) => a < b ? a : b),
    );
  }

  final (gx, gy) = corner(given);
  final (mx, my) = corner(model);
  return given.containsAll(model.map((s) => s.shifted(gx - mx, gy - my)));
}
