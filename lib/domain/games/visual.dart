import 'image_names.dart';

/// Ce qu'une question montre : un texte, une image ou un dessin calculé.
///
/// Les règles métier ne connaissent que ces descriptions ; le dessin lui-même
/// est fait par `lib/ui/games/visual_view.dart`.
sealed class Visual {
  const Visual();

  /// Lit une écriture courte des fichiers de contenu : `img:chat`,
  /// `forme:carre`, `solide:cube`, `visage:joie`, ou un simple texte.
  factory Visual.parse(String source) {
    final colon = source.indexOf(':');
    if (colon > 0) {
      final value = source.substring(colon + 1);
      switch (source.substring(0, colon)) {
        case 'img':
          return ImageVisual(value);
        case 'forme':
          return ShapeVisual(value);
        case 'solide':
          return SolidVisual(value);
        case 'visage':
          return FaceVisual(value);
        case 'rang':
          return RowVisual([
            for (final part in value.split('+')) Visual.parse(part.trim()),
          ]);
      }
    }
    return TextVisual(source);
  }

  /// Nom lu par le lecteur d'écran et enregistré comme réponse donnée.
  String get label;
}

class TextVisual extends Visual {
  const TextVisual(this.text, {this.cursive = false});
  final String text;
  final bool cursive;
  @override
  String get label => text;
}

/// Dessin de `assets/images/`.
class ImageVisual extends Visual {
  const ImageVisual(this.name, {this.caption});
  final String name;

  /// Mot écrit sous l'image.
  final String? caption;
  @override
  String get label => caption ?? imageNames[name] ?? name;
}

/// [count] fois la même image, en rangées ou en désordre.
class ObjectsVisual extends Visual {
  const ObjectsVisual(
    this.image,
    this.count, {
    this.scattered = false,
    this.seed = 0,
    this.perRow = 5,
  });
  final String image;
  final int count;
  final bool scattered;
  final int seed;
  final int perRow;
  @override
  String get label => '$count dessins';
}

class DiceVisual extends Visual {
  const DiceVisual(this.count, {this.scattered = false, this.seed = 0});
  final int count;
  final bool scattered;
  final int seed;
  @override
  String get label => '$count points';
}

class FingersVisual extends Visual {
  const FingersVisual(this.count);
  final int count;
  @override
  String get label => '$count doigts';
}

/// Figure plane. [color] est un indice dans la palette des formes.
class ShapeVisual extends Visual {
  const ShapeVisual(
    this.kind, {
    this.color = 0,
    this.angle = 0,
    this.scale = 1,
  });
  final String kind;
  final int color;
  final double angle;
  final double scale;
  @override
  String get label => kind.replaceAll('-', ' ');
}

class SolidVisual extends Visual {
  const SolidVisual(this.kind);
  final String kind;
  @override
  String get label => kind;
}

/// Patron : cases (colonne, ligne), avec un signe facultatif par case.
class NetVisual extends Visual {
  const NetVisual(this.cells, {this.marks = const {}, this.name = 'patron'});
  final List<(int, int)> cells;
  final Map<int, String> marks;
  final String name;
  @override
  String get label => name;
}

/// Patron d'un solide autre que le cube, dessiné d'après son nom.
class SolidNetVisual extends Visual {
  const SolidNetVisual(this.kind);
  final String kind;
  @override
  String get label => 'patron $kind';
}

class FractionVisual extends Visual {
  const FractionVisual(this.numerator, this.denominator, {this.pie = false});
  final int numerator;
  final int denominator;
  final bool pie;
  @override
  String get label => '$numerator sur $denominator';
}

/// Angle de [degrees], tourné de [rotation]. Les côtés ont des longueurs
/// différentes : elles ne doivent pas influencer la réponse.
class AngleVisual extends Visual {
  const AngleVisual(
    this.degrees, {
    this.rotation = 0,
    this.lengthA = 1,
    this.lengthB = 1,
  });
  final double degrees;
  final double rotation;
  final double lengthA;
  final double lengthB;
  @override
  String get label => '${degrees.round()} degrés';
}

/// Deux droites, d'angles donnés en degrés, écartées de [gap] (0 : elles se
/// coupent au centre).
class LinesVisual extends Visual {
  const LinesVisual(this.angleA, this.angleB, {this.gap = 0});
  final double angleA;
  final double angleB;
  final double gap;
  @override
  String get label => 'deux droites';
}

/// Cercle avec un segment mis en valeur : `rayon`, `diametre` ou `corde`.
class CircleVisual extends Visual {
  const CircleVisual(this.segment);
  final String segment;
  @override
  String get label => segment;
}

class ClockVisual extends Visual {
  const ClockVisual(this.hour, this.minute);
  final int hour;
  final int minute;
  @override
  String get label => 'horloge';
}

/// Diagramme en barres, ou courbe si [curve].
class ChartVisual extends Visual {
  const ChartVisual(
    this.labels,
    this.values, {
    this.step = 1,
    this.curve = false,
    this.title = '',
  });
  final List<String> labels;
  final List<int> values;
  final int step;
  final bool curve;
  final String title;
  @override
  String get label => title;
}

/// Tableau. Une case vide s'écrit `''`, un trou `_`.
class TableVisual extends Visual {
  const TableVisual(this.rows, {this.header = false, this.pyramid = false});
  final List<List<String>> rows;
  final bool header;

  /// Les lignes sont centrées les unes au-dessus des autres.
  final bool pyramid;
  @override
  String get label => rows.map((row) => row.join(', ')).join(' ; ');
}

/// Plusieurs dessins à la suite, comme un motif ou un calcul illustré.
class RowVisual extends Visual {
  const RowVisual(this.children);
  final List<Visual> children;
  @override
  String get label => children.map((child) => child.label).join(', ');
}

/// Plusieurs dessins l'un sous l'autre.
class ColumnVisual extends Visual {
  const ColumnVisual(this.children);
  final List<Visual> children;
  @override
  String get label => children.map((child) => child.label).join(', ');
}

/// Pièces et billets, en centimes.
class MoneyVisual extends Visual {
  const MoneyVisual(this.cents);
  final List<int> cents;
  @override
  String get label => 'monnaie';
}

/// Matériel de numération : plaques, barres et cubes.
class BlocksVisual extends Visual {
  const BlocksVisual(this.hundreds, this.tens, this.units);
  final int hundreds;
  final int tens;
  final int units;
  @override
  String get label => '$hundreds centaines, $tens dizaines, $units unités';
}

/// Figure sur quadrillage : cases coloriées, et longueurs écrites autour.
class GridFigureVisual extends Visual {
  const GridFigureVisual(
    this.columns,
    this.rows,
    this.cells, {
    this.sides = const [],
  });
  final int columns;
  final int rows;
  final Set<(int, int)> cells;

  /// Longueurs écrites en haut, à droite, en bas, puis à gauche.
  final List<String> sides;
  @override
  String get label => 'figure de ${cells.length} cases';
}

/// Escargot de la course : [rank] vaut 1 pour le premier.
class SnailVisual extends Visual {
  const SnailVisual(this.rank, {this.toRight = true});
  final int rank;
  final bool toRight;
  @override
  String get label => 'escargot $rank';
}

/// Billes d'un sac : nombre de rouges et de bleues.
class MarblesVisual extends Visual {
  const MarblesVisual(this.red, this.blue, {this.name = ''});
  final int red;
  final int blue;
  final String name;
  @override
  String get label => name.isEmpty ? '$red rouges et $blue bleues' : name;
}

class CalendarVisual extends Visual {
  const CalendarVisual(this.year, this.month, {this.day});
  final int year;
  final int month;
  final int? day;
  @override
  String get label => 'calendrier';
}

/// Visage : `joie`, `tristesse`, `colere`, `peur`, `surprise`, `fierte`,
/// `honte`.
class FaceVisual extends Visual {
  const FaceVisual(this.emotion);
  final String emotion;
  @override
  String get label => emotion;
}

/// Serpent ou trait de longueur [length], entre 0 et 1.
class LengthVisual extends Visual {
  const LengthVisual(this.length, {this.color = 0, this.snake = false});
  final double length;
  final int color;
  final bool snake;
  @override
  String get label => 'longueur ${(length * 100).round()}';
}

/// Boîte où [inside] objets sont cachés et [visible] restent dehors.
class HiddenVisual extends Visual {
  const HiddenVisual(this.image, this.visible, {this.box = true});
  final String image;
  final int visible;
  final bool box;
  @override
  String get label => '$visible visibles';
}

/// Balance : [left] et [right] sont les masses, le plateau lourd descend.
class ScaleVisual extends Visual {
  const ScaleVisual(this.left, this.right, this.tilt);
  final Visual left;
  final Visual right;

  /// -1 : la gauche est plus lourde ; 1 : la droite.
  final int tilt;
  @override
  String get label => 'balance';
}

/// Assemblage de figures placées (x, y et taille entre 0 et 1).
class SceneVisual extends Visual {
  const SceneVisual(this.pieces, {this.name = ''});
  final List<PlacedVisual> pieces;
  final String name;
  @override
  String get label => name;
}

class PlacedVisual {
  const PlacedVisual(this.visual, this.x, this.y, this.width, this.height);
  final Visual visual;
  final double x;
  final double y;
  final double width;
  final double height;
}
