import 'visual.dart';

/// Une question d'une série. Chaque sous-classe correspond à l'une des
/// interactions de la charte.
///
/// [say] est lu après la consigne. Il peut contenir `<son:ch>` pour un son
/// isolé enregistré et `<pause:600>` pour un silence en millisecondes.
sealed class Question {
  const Question({
    required this.key,
    this.instruction,
    this.text = '',
    this.visual,
    this.say = '',
    required this.solution,
    this.passage,
  });

  /// Identifie la question : jamais deux fois la même dans une série.
  final String key;

  /// Remplace la consigne du nœud.
  final String? instruction;

  /// Énoncé écrit.
  final String text;
  final Visual? visual;
  final String say;

  /// Bonne réponse, écrite et dite dans la correction.
  final String solution;

  /// Texte à lire, affiché au-dessus de l'énoncé.
  final String? passage;
}

/// Choisir une réponse, ou plusieurs quand [answers] en compte plus d'une.
class ChoiceQuestion extends Question {
  const ChoiceQuestion({
    required super.key,
    super.instruction,
    super.text,
    super.visual,
    super.say,
    super.passage,
    required super.solution,
    required this.choices,
    required this.answers,
    this.multiple = false,
    this.choiceSpeech,
    this.hideAfter,
    this.stacked = false,
  });

  final List<Visual> choices;
  final Set<int> answers;
  final bool multiple;

  /// Ce qui est dit quand un choix est touché, pour les non-lecteurs.
  final List<String>? choiceSpeech;

  /// Le modèle disparaît après ce délai ; un bouton permet de le revoir.
  final Duration? hideAfter;

  /// Un choix par ligne : réponses longues, serpents à comparer.
  final bool stacked;
}

/// Toucher chaque objet, puis dire combien il y en a.
class CountQuestion extends Question {
  const CountQuestion({
    required super.key,
    super.say,
    required super.solution,
    required this.objects,
    required this.choices,
    this.countAloud = true,
  });

  final ObjectsVisual objects;
  final List<int> choices;
  final bool countAloud;
}

/// Un objet à déplacer. [zone] est la zone attendue ; `null` pour un intrus.
class DragItem {
  const DragItem(this.visual, this.zone, {this.speech});
  final Visual visual;
  final int? zone;
  final String? speech;
}

/// Une zone. En mode remplissage, [count] objets y sont attendus.
class DragZone {
  const DragZone(this.label, {this.count, this.visual, this.rect, this.speech});
  final String label;
  final int? count;
  final Visual? visual;

  /// Place dans la scène (x, y, largeur, hauteur entre 0 et 1).
  final (double, double, double, double)? rect;
  final String? speech;
}

/// Glisser des objets vers des zones. Toucher l'objet puis la zone marche
/// aussi.
class DragQuestion extends Question {
  const DragQuestion({
    required super.key,
    super.instruction,
    super.text,
    super.visual,
    super.say,
    super.passage,
    required super.solution,
    required this.items,
    required this.zones,
    this.fill = false,
    this.single = false,
  });

  final List<DragItem> items;
  final List<DragZone> zones;

  /// Remplir : seul le nombre d'objets par zone compte, vérifié au bouton.
  final bool fill;

  /// Une seule pièce par zone : mots à construire, puzzles.
  final bool single;
}

/// Suivre des traits au doigt. Les tracés sont écrits comme en SVG, dans une
/// boîte de [width] × [height].
class TraceQuestion extends Question {
  const TraceQuestion({
    required super.key,
    super.instruction,
    super.say,
    required super.solution,
    required this.strokes,
    this.width = 100,
    this.height = 120,
    this.corridor = 48,
    this.showModel = true,
    this.lines = false,
  });

  final List<String> strokes;
  final double width;
  final double height;

  /// Largeur du couloir, en dp.
  final double corridor;
  final bool showModel;

  /// Lignes d'écriture.
  final bool lines;
}

/// Frapper le tambour une fois par syllabe.
class RhythmQuestion extends Question {
  const RhythmQuestion({
    required super.key,
    super.say,
    super.visual,
    required super.solution,
    required this.beats,
    this.demo = false,
  });

  final int beats;

  /// Le compagnon frappe d'abord.
  final bool demo;
}

/// Remettre des éléments dans l'ordre. [orders] liste les ordres acceptés,
/// comme suites d'indices ; un élément absent d'un ordre est en trop.
class OrderQuestion extends Question {
  const OrderQuestion({
    required super.key,
    super.instruction,
    super.text,
    super.visual,
    super.say,
    super.passage,
    required super.solution,
    required this.items,
    required this.orders,
    this.itemSpeech,
    this.hideAfter,
  });

  final List<Visual> items;
  final List<List<int>> orders;
  final List<String>? itemSpeech;

  /// Délai avant que [passage] ne se cache (copie fantôme).
  final Duration? hideAfter;
}

enum WordModel { visible, brief, hidden }

/// Écrire un mot avec des tuiles. Une tuile peut porter plusieurs lettres.
class LettersQuestion extends Question {
  const LettersQuestion({
    required super.key,
    super.instruction,
    super.text,
    super.visual,
    super.say,
    required super.solution,
    required this.answer,
    required this.tiles,
    this.model = WordModel.hidden,
  });

  final List<String> answer;
  final List<String> tiles;
  final WordModel model;
}

/// Relier des paires, en deux colonnes ou en cartes retournées.
class MatchQuestion extends Question {
  const MatchQuestion({
    required super.key,
    super.instruction,
    super.say,
    required super.solution,
    required this.pairs,
    this.rightOrder = const [],
    this.memory = false,
  });

  final List<(Visual, Visual)> pairs;

  /// Ordre d'affichage de la colonne de droite, ou des cartes du mémory.
  final List<int> rightOrder;
  final bool memory;
}

/// Taper un nombre. [text] peut contenir `_` à la place du nombre cherché.
class PadQuestion extends Question {
  const PadQuestion({
    required super.key,
    super.instruction,
    super.text,
    super.visual,
    super.say,
    super.passage,
    required super.solution,
    required this.answers,
    this.labels = const [],
    this.decimal = false,
    this.unit = '',
    this.help = '',
  });

  /// Un nombre par case à remplir, le plus souvent une seule.
  final List<double> answers;
  final List<String> labels;
  final bool decimal;
  final String unit;

  /// Étape intermédiaire montrée après deux erreurs.
  final String help;
}

/// Placer un nombre sur une droite graduée.
class NumberLineQuestion extends Question {
  const NumberLineQuestion({
    required super.key,
    super.instruction,
    super.text,
    super.say,
    required super.solution,
    required this.min,
    required this.max,
    required this.step,
    required this.target,
    this.labels = const {},
  });

  final double min;
  final double max;

  /// Écart entre deux traits. La tolérance est d'un demi-écart.
  final double step;
  final double target;

  /// Traits numérotés : position et texte.
  final Map<double, String> labels;
}

enum GridMode {
  /// Colorier des cases : symétrie.
  cells,

  /// Toucher une seule case ou un seul nœud : arrivée, point non aligné.
  pick,

  /// Relier des nœuds pour refaire une figure.
  segments,

  /// Écrire un programme de flèches.
  program,
}

/// Quadrillage.
class GridQuestion extends Question {
  const GridQuestion({
    required super.key,
    super.instruction,
    super.text,
    super.say,
    required super.solution,
    required this.columns,
    required this.rows,
    required this.mode,
    this.given = const {},
    this.expected = const {},
    this.obstacles = const {},
    this.points = const {},
    this.axis,
    this.start,
    this.goal,
    this.heading = 0,
    this.model = const {},
    this.turtle = false,
    this.maxSteps = 12,
    this.anywhere = false,
  });

  final int columns;
  final int rows;
  final GridMode mode;

  /// Cases déjà coloriées.
  final Set<(int, int)> given;

  /// Cases ou nœuds attendus.
  final Set<(int, int)> expected;
  final Set<(int, int)> obstacles;

  /// Points dessinés aux nœuds.
  final Set<(int, int)> points;

  /// Miroir : `v` vertical, `h` horizontal, `d` diagonale.
  final String? axis;
  final (int, int)? start;
  final (int, int)? goal;

  /// Direction du robot au départ : 0 haut, 1 droite, 2 bas, 3 gauche.
  final int heading;

  /// Segments de la figure modèle.
  final Set<GridSegment> model;

  /// Avancer et tourner sont deux ordres distincts.
  final bool turtle;
  final int maxSteps;

  /// La figure peut être dessinée ailleurs sur la grille.
  final bool anywhere;
}

/// Segment entre deux nœuds, sans sens.
class GridSegment {
  factory GridSegment((int, int) a, (int, int) b) =>
      a.$1 < b.$1 || (a.$1 == b.$1 && a.$2 <= b.$2)
      ? GridSegment._(a, b)
      : GridSegment._(b, a);
  const GridSegment._(this.a, this.b);
  final (int, int) a;
  final (int, int) b;

  GridSegment shifted(int dx, int dy) =>
      GridSegment._((a.$1 + dx, a.$2 + dy), (b.$1 + dx, b.$2 + dy));

  @override
  bool operator ==(Object other) =>
      other is GridSegment && other.a == a && other.b == b;
  @override
  int get hashCode => Object.hash(a, b);
}

/// Placer les aiguilles.
class ClockQuestion extends Question {
  const ClockQuestion({
    required super.key,
    super.instruction,
    super.text,
    super.say,
    required super.solution,
    required this.hour,
    required this.minute,
    this.minuteStep = 5,
    this.lockMinute = false,
  });

  final int hour;
  final int minute;
  final int minuteStep;

  /// Seule l'aiguille des heures se place.
  final bool lockMinute;
}

/// Donner une somme avec des pièces et des billets, en centimes.
class CoinsQuestion extends Question {
  const CoinsQuestion({
    required super.key,
    super.instruction,
    super.text,
    super.say,
    required super.solution,
    required this.target,
    required this.offered,
    this.exactCount,
  });

  final int target;
  final List<int> offered;

  /// Nombre de pièces imposé, au palier qui le demande.
  final int? exactCount;
}

/// Une case à remplir d'une opération posée.
class ColumnStep {
  const ColumnStep(this.row, this.column, this.digit, this.hint);
  final int row;
  final int column;
  final String digit;
  final String hint;
}

/// Opération posée : [grid] contient les signes déjà écrits, [steps] les cases
/// à remplir, dans l'ordre.
class ColumnsQuestion extends Question {
  const ColumnsQuestion({
    required super.key,
    super.text,
    super.say,
    required super.solution,
    required this.grid,
    required this.steps,
    this.lines = const {},
    this.smallRows = const {},
    this.divider,
  });

  final List<List<String>> grid;
  final List<ColumnStep> steps;

  /// Lignes sous lesquelles un trait est tiré.
  final Set<int> lines;

  /// Lignes de retenues, écrites en petit.
  final Set<int> smallRows;

  /// Colonne à gauche de laquelle passe la potence d'une division.
  final int? divider;
}

/// Toucher dans un texte les mots qui répondent.
class TextQuestion extends Question {
  const TextQuestion({
    required super.key,
    super.instruction,
    required super.text,
    super.say,
    required super.solution,
    required this.words,
    required this.target,
    this.tolerance = 1,
  });

  /// Mots du texte, ponctuation comprise.
  final List<String> words;

  /// Rangs des mots attendus.
  final Set<int> target;

  /// Nombre de mots en trop acceptés autour de la réponse.
  final int tolerance;
}
