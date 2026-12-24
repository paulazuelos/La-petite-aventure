import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../domain/games/question.dart';
import '../../domain/games/visual.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'game_host.dart';
import 'game_parts.dart';
import 'shape_painters.dart';
import 'statement_text.dart';
import 'visual_view.dart';

/// Glisser des objets vers des zones : trier, remplir ou assembler. Toucher
/// l'objet puis la zone fait la même chose.
class DragGame extends StatefulWidget {
  const DragGame(this.question, this.host, {super.key});

  final DragQuestion question;
  final GameHost host;

  @override
  State<DragGame> createState() => _DragGameState();
}

class _DragGameState extends State<DragGame> {
  /// Zone où chaque objet est posé.
  final _placed = <int, int>{};
  int? _selected;

  DragQuestion get _question => widget.question;
  GameHost get _host => widget.host;
  List<DragItem> get _items => _question.items;

  /// Zones qui attendent quelque chose.
  late final _expected = {for (final item in _items) ?item.zone};

  Iterable<int> get _pool => [
    for (var i = 0; i < _items.length; i++)
      if (!_placed.containsKey(i)) i,
  ];

  Iterable<int> _inside(int zone) => [
    for (final MapEntry(:key, :value) in _placed.entries)
      if (value == zone) key,
  ];

  bool _accepts(int index, int zone) {
    final item = _items[index];
    if (item.zone == zone) return true;
    // Deux pièces identiques sont interchangeables.
    return _question.single &&
        _items.any(
          (other) => other.zone == zone && _same(other.visual, item.visual),
        );
  }

  bool _same(Visual a, Visual b) => switch ((a, b)) {
    (final ShapeVisual a, final ShapeVisual b) =>
      a.kind == b.kind && a.color == b.color,
    _ => a.runtimeType == b.runtimeType && a.label == b.label,
  };

  void _select(int index) {
    if (_host.solved) return;
    if (_question.fill && _question.zones.length == 1) return _drop(index, 0);
    setState(() => _selected = _selected == index ? null : index);
    final item = _items[index];
    final speech = item.speech ?? (_host.readAloud ? item.visual.label : null);
    if (speech != null && speech.isNotEmpty) {
      _host.speak(speech);
    } else {
      _host.effect(.tap);
    }
  }

  void _tapZone(int zone) {
    if (_host.solved) return;
    if (_selected case final selected?) {
      _drop(selected, zone);
    } else if (_question.fill && _pool.isNotEmpty) {
      _drop(_pool.first, zone);
    } else if (_question.zones[zone].speech case final speech?) {
      _host.speak(speech);
    }
  }

  void _drop(int index, int zone) {
    if (_host.solved) return;
    if (_question.fill) {
      setState(() {
        _placed[index] = zone;
        _selected = null;
      });
      _host.effect(.tap);
      return;
    }
    final item = _items[index];
    final better = _overlapping(index, zone);
    if (better != null) return _drop(index, better);
    if (_question.single && _inside(zone).isNotEmpty) return;
    if (!_accepts(index, zone)) {
      setState(() => _selected = null);
      final label = _question.zones[zone].label;
      _host.submit(
        correct: false,
        given: label.isEmpty
            ? context.texts.wrongPlace(item.visual.label)
            : '${item.visual.label} → $label',
      );
      return;
    }
    setState(() {
      _placed[index] = zone;
      _selected = null;
    });
    final done = _question.single
        ? _expected.every((zone) => _inside(zone).isNotEmpty)
        : _items.indexed.every(
            (entry) => entry.$2.zone == null || _placed.containsKey(entry.$1),
          );
    if (done) {
      _host.submit(correct: true, given: _question.solution);
    } else {
      _host.effect(.tap);
    }
  }

  /// Dans un puzzle, une petite pièce est posée sur une grande : le doigt vise
  /// l'une ou l'autre. On retient celle qui attend [index].
  int? _overlapping(int index, int zone) {
    bool free(int z) => _accepts(index, z) && _inside(z).isEmpty;
    final rect = _question.zones[zone].rect;
    if (rect == null || free(zone)) return null;
    Rect area((double, double, double, double) r) =>
        Rect.fromLTWH(r.$1, r.$2, r.$3, r.$4);
    for (final (other, data) in _question.zones.indexed) {
      if (free(other) && area(data.rect!).overlaps(area(rect))) return other;
    }
    return null;
  }

  void _validate() {
    final counts = [
      for (var z = 0; z < _question.zones.length; z++) _inside(z).length,
    ];
    final correct = _question.zones.indexed.every(
      (entry) => entry.$2.count == counts[entry.$1],
    );
    _host.submit(correct: correct, given: counts.join(', '));
  }

  /// Zone éclairée après deux erreurs.
  int? get _hintedZone {
    if (!_host.reveal || _host.solved || _question.fill) return null;
    final index = _selected ?? _nextItem;
    return index == null ? null : _items[index].zone;
  }

  int? get _nextItem =>
      _pool.where((index) => _items[index].zone != null).firstOrNull;

  @override
  Widget build(BuildContext context) {
    final question = _question;
    final scene = question.zones.any((zone) => zone.rect != null);
    return GameLayout(
      scrollable: false,
      padding: const EdgeInsets.all(12),
      statement: Column(
        spacing: 10,
        children: [
          if (question.passage != null ||
              question.text.isNotEmpty ||
              (question.visual != null && !scene))
            Flexible(
              child: SingleChildScrollView(
                child: Statement(
                  passage: question.passage,
                  text: question.text,
                  visual: scene ? null : question.visual,
                  maxVisualHeight: 100,
                ),
              ),
            ),
          if (scene)
            Expanded(flex: 5, child: Center(child: _scene()))
          else ...[
            Expanded(flex: 4, child: _poolView(context)),
            Expanded(flex: question.single ? 2 : 5, child: _zones(context)),
          ],
          if (scene) Expanded(flex: 2, child: _poolView(context)),
        ],
      ),
      answers: question.fill
          ? ValidateButton(
              onPressed: _placed.isEmpty || _host.solved ? null : _validate,
            )
          : null,
    );
  }

  double get _itemSize => _items.length > 10
      ? 56
      : _host.kindergarten
      ? 76
      : 68;

  Widget _poolView(BuildContext context) => LayoutBuilder(
    builder: (context, box) => FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: box.maxWidth,
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final index in _pool)
              _DragPiece(
                index: index,
                enabled: !_host.solved,
                feedback: _face(index, chosen: true),
                child: Semantics(
                  button: true,
                  label: _items[index].speech ?? _items[index].visual.label,
                  child: GestureDetector(
                    onTap: () => _select(index),
                    child: _face(
                      index,
                      chosen:
                          index == _selected ||
                          (_host.reveal &&
                              !_question.fill &&
                              _selected == null &&
                              index == _nextItem),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _face(int index, {bool chosen = false}) {
    final visual = _items[index].visual;
    final text = visual is TextVisual && !visual.cursive;
    return Container(
      constraints: BoxConstraints(
        minHeight: text ? _host.touch : _itemSize,
        minWidth: _itemSize,
        maxWidth: text ? 300 : _itemSize,
        maxHeight: text ? double.infinity : _itemSize,
      ),
      padding: EdgeInsets.symmetric(horizontal: text ? 12 : 8, vertical: 8),
      decoration: BoxDecoration(
        color: chosen ? GameColors.chosenFill : GameColors.tile,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: chosen ? GameColors.chosen : Colors.transparent,
          width: 3,
        ),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: text
            ? StatementText(visual.text, fontSize: 24)
            : FittedBox(child: VisualView(visual)),
      ),
    );
  }

  Widget _zones(BuildContext context) {
    final zones = _question.zones;
    if (_question.single) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          for (var z = 0; z < zones.length; z++)
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 170),
                child: _zone(z, showLabel: false),
              ),
            ),
        ],
      );
    }
    final columns = zones.length <= 3 ? zones.length : 2;
    final rows = (zones.length / columns).ceil();
    return Column(
      spacing: 8,
      children: [
        for (var row = 0; row < rows; row++)
          Expanded(
            child: Row(
              spacing: 8,
              children: [
                for (var column = 0; column < columns; column++)
                  Expanded(
                    child: row * columns + column < zones.length
                        ? _zone(row * columns + column)
                        : const SizedBox(),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  /// Un panier : son nom, son dessin et ce qu'il contient.
  Widget _zone(int zone, {bool showLabel = true}) {
    final data = _question.zones[zone];
    final inside = _inside(zone).toList();
    final hinted = _hintedZone == zone;
    final expected = _host.reveal && _question.fill ? data.count : null;
    return _target(
      zone,
      (hovering) => CustomPaint(
        foregroundPainter: DrawPainter((canvas, size) {
          final path = Path()
            ..addRRect(
              RRect.fromRectAndRadius(
                (Offset.zero & size).deflate(2),
                const Radius.circular(20),
              ),
            );
          final color = hinted
              ? AppColors.star
              : _host.solved || (_question.single && inside.isNotEmpty)
              ? GameColors.right
              : shapeColors[_zoneColors[zone % _zoneColors.length]];
          drawDashed(canvas, path, strokePaint(hinted ? 6 : 3, color));
        }),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          constraints: const BoxConstraints(minHeight: 56, minWidth: 56),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: hovering || hinted
                ? const Color(0xFFFFF3D6)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (data.visual case final visual?)
                Flexible(
                  flex: inside.isEmpty ? 3 : 1,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox.square(
                      dimension: 72,
                      child: FittedBox(child: VisualView(visual)),
                    ),
                  ),
                ),
              if (inside.isNotEmpty) Flexible(flex: 3, child: _content(inside)),
              if ((showLabel && data.label.isNotEmpty) || _question.fill)
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      spacing: 10,
                      children: [
                        if (showLabel && data.label.isNotEmpty)
                          Text(
                            expected == null
                                ? data.label
                                : context.texts.zoneExpected(
                                    data.label,
                                    expected,
                                  ),
                            style: readingStyle.copyWith(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        if (_question.fill)
                          Text(
                            '${inside.length}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static const _zoneColors = [5, 0, 1, 2];

  Widget _content(List<int> inside) => LayoutBuilder(
    builder: (context, box) => FittedBox(
      fit: BoxFit.scaleDown,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: max(box.maxWidth, 130)),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 4,
          runSpacing: 4,
          children: [
            for (final index in inside)
              GestureDetector(
                // En mode remplissage, toucher un objet posé le reprend, sauf si
                // un autre attend d'être posé là.
                onTap: _question.fill && !_host.solved && _selected == null
                    ? () => setState(() => _placed.remove(index))
                    : null,
                child: switch (_items[index].visual) {
                  TextVisual(cursive: false, :final text) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: GameColors.rightFill,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: StatementText(text, fontSize: 22),
                  ),
                  final visual => SizedBox.square(
                    dimension: 48,
                    child: FittedBox(child: VisualView(visual)),
                  ),
                },
              ),
          ],
        ),
      ),
    ),
  );

  /// Marge invisible autour d'une petite pièce, pour qu'un doigt la touche.
  static EdgeInsets _margin(
    (double, double, double, double) rect,
    double side,
  ) => EdgeInsets.symmetric(
    horizontal: max(0, 48 - rect.$3 * side) / 2,
    vertical: max(0, 48 - rect.$4 * side) / 2,
  );

  Widget _place(
    (double, double, double, double) rect,
    double side,
    Widget child,
  ) {
    final margin = _margin(rect, side);
    return Positioned(
      left: rect.$1 * side - margin.left,
      top: rect.$2 * side - margin.top,
      width: rect.$3 * side + margin.horizontal,
      height: rect.$4 * side + margin.vertical,
      child: child,
    );
  }

  Widget _target(
    int zone,
    Widget Function(bool hovering) builder, {
    EdgeInsets margin = EdgeInsets.zero,
  }) => DragTarget<int>(
    onAcceptWithDetails: (details) => _drop(details.data, zone),
    builder: (context, candidates, _) => Semantics(
      button: true,
      label: _question.zones[zone].label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _tapZone(zone),
        child: Padding(padding: margin, child: builder(candidates.isNotEmpty)),
      ),
    ),
  );

  /// Une scène où chaque zone a sa place : puzzle, position, tableau.
  Widget _scene() => LayoutBuilder(
    builder: (context, box) {
      final side = min(box.maxWidth, box.maxHeight);
      final visual = _question.visual;
      // Le modèle d'un puzzle reste visible, en petit, dans un coin.
      final puzzle = _question.zones.first.visual != null;
      return SizedBox.square(
        dimension: side,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (visual is SceneVisual && !puzzle) SceneView(visual, side: side),
            for (final (zone, data) in _question.zones.indexed)
              _place(
                data.rect!,
                side,
                _target(zone, margin: _margin(data.rect!, side), (hovering) {
                  final inside = _inside(zone).firstOrNull;
                  if (inside != null) {
                    return puzzle
                        ? PieceView(_items[inside].visual)
                        : Padding(
                            padding: const EdgeInsets.all(6),
                            child: PieceView(_items[inside].visual),
                          );
                  }
                  final glow = hovering || _hintedZone == zone;
                  if (data.visual case ShapeVisual(:final kind)) {
                    return CustomPaint(
                      painter: DrawPainter((canvas, size) {
                        drawShape(canvas, Offset.zero & size, kind, -1);
                        if (glow) {
                          canvas.drawPath(
                            shapePath(kind, (Offset.zero & size).deflate(2)),
                            fillPaint(const Color(0x99FFC53D)),
                          );
                        }
                      }),
                      child: const SizedBox.expand(),
                    );
                  }
                  return CustomPaint(
                    foregroundPainter: DrawPainter((canvas, size) {
                      final path = Path()
                        ..addRRect(
                          RRect.fromRectAndRadius(
                            (Offset.zero & size).deflate(3),
                            const Radius.circular(12),
                          ),
                        );
                      drawDashed(
                        canvas,
                        path,
                        strokePaint(
                          glow ? 5 : 2.5,
                          glow ? AppColors.star : GameColors.slot,
                        ),
                      );
                    }),
                    child: ColoredBox(
                      color: glow
                          ? const Color(0x66FFF3D6)
                          : Colors.transparent,
                      child: const SizedBox.expand(),
                    ),
                  );
                }),
              ),
            if (visual is SceneVisual && puzzle)
              Positioned(
                left: 0,
                top: 0,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: GameColors.slot),
                    ),
                    child: SceneView(visual, side: side * .17),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _DragPiece extends StatelessWidget {
  const _DragPiece({
    required this.index,
    required this.enabled,
    required this.child,
    required this.feedback,
  });

  final int index;
  final bool enabled;
  final Widget child;
  final Widget feedback;

  @override
  Widget build(BuildContext context) => enabled
      ? Draggable<int>(
          data: index,
          feedback: Material(color: Colors.transparent, child: feedback),
          childWhenDragging: Opacity(opacity: .25, child: child),
          child: child,
        )
      : child;
}
