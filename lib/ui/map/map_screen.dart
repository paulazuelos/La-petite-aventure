import 'dart:math';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/content/archipelago.dart';
import '../../domain/content/catalogue.dart';
import '../../domain/content/game_node.dart';
import '../../domain/family/companion.dart';
import '../../domain/map/map_rules.dart';
import '../../domain/map/recommendations.dart';
import '../../state/family/settings_state.dart';
import '../../state/session/adventure_state.dart';
import '../../state/session/sound_state.dart';
import '../games/shape_painters.dart';
import '../session/exercise_screen.dart' show SquareButton;
import '../shared/companion_view.dart';
import '../shared/muted_warning.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';

/// Carte des archipels (ECR-05).
class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    required this.onProfiles,
    required this.onAlbum,
    required this.onNotebook,
    required this.onCompanion,
    required this.onArchipelago,
    required this.onNode,
    required this.onQuest,
  });

  final VoidCallback onProfiles;
  final VoidCallback onAlbum;
  final VoidCallback onNotebook;

  /// Change de compagnon (EF-09).
  final VoidCallback onCompanion;
  final ValueChanged<Archipelago> onArchipelago;

  /// Joue un nœud recommandé.
  final ValueChanged<GameNode> onNode;
  final ValueChanged<Quest> onQuest;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.read<SettingsState>()[.readAloud]) return;
      unawaited(context.read<SoundState>().speak(context.texts.mapStart));
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final adventure = context.watch<AdventureState>();
    final child = adventure.child!;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              child: Row(
                spacing: 8,
                children: [
                  SquareButton(
                    icon: Icons.people_alt_rounded,
                    label: texts.changeProfile,
                    onPressed: widget.onProfiles,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          child.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Semantics(
                          label: texts.mapStars(adventure.stars),
                          child: ExcludeSemantics(
                            child: Row(
                              spacing: 4,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: Color(0xFFE09B00),
                                  size: 22,
                                ),
                                Text(
                                  '${adventure.stars}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SquareButton(
                    icon: Icons.beach_access_rounded,
                    label: texts.albumTitle,
                    onPressed: widget.onAlbum,
                    color: AppColors.action,
                  ),
                  SquareButton(
                    icon: Icons.menu_book_rounded,
                    label: texts.notebookTitle,
                    onPressed: widget.onNotebook,
                    color: const Color(0xFFA9500F),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: MutedWarning(),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => InteractiveViewer(
                  maxScale: 2.5,
                  child: SizedBox.fromSize(
                    size: box.biggest,
                    child: Center(
                      child: FittedBox(
                        child: _Islands(
                          rules: adventure.rules,
                          onArchipelago: widget.onArchipelago,
                          onQuest: widget.onQuest,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Petit écran et texte agrandi : la carte garde sa place.
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .45,
              ),
              child: SingleChildScrollView(
                child: _Suggestions(
                  companion: child.companion ?? Companion.hulotte,
                  recommendations: adventure.recommendations,
                  onNode: widget.onNode,
                  onCompanion: widget.onCompanion,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Les six îles et leurs ponts, dans un plan de 390 × 500.
class _Islands extends StatelessWidget {
  const _Islands({
    required this.rules,
    required this.onArchipelago,
    required this.onQuest,
  });

  static const _size = Size(390, 500);
  static const _centers = {
    Archipelago.reading: Offset(98, 74),
    Archipelago.writing: Offset(292, 92),
    Archipelago.language: Offset(98, 246),
    Archipelago.numbers: Offset(292, 264),
    Archipelago.calculation: Offset(98, 414),
    Archipelago.shapes: Offset(292, 430),
  };

  final MapRules rules;
  final ValueChanged<Archipelago> onArchipelago;
  final ValueChanged<Quest> onQuest;

  Archipelago _end(Quest quest, int i) =>
      rules.catalogue[quest.requires[i]]!.archipelago;

  /// Place de chaque quête sur son pont : au milieu, ou plus loin quand une
  /// autre s'y trouve déjà.
  List<Offset> _places(List<Quest> quests) {
    final places = <Offset>[];
    for (final quest in quests) {
      final (a, b) = (_centers[_end(quest, 0)]!, _centers[_end(quest, 1)]!);
      double room(Offset at) => places.fold(
        double.infinity,
        (least, other) => min(least, (at - other).distance),
      );
      final spots = [
        for (final slide in const [.5, .4, .6, .32, .68, .25, .75])
          Offset.lerp(a, b, slide)!,
      ];
      places.add(
        spots.firstWhere(
          (spot) => room(spot) >= 56,
          orElse: () => spots.reduce((x, y) => room(y) > room(x) ? y : x),
        ),
      );
    }
    return places;
  }

  @override
  Widget build(BuildContext context) {
    final quests = rules.quests.toList();
    final places = _places(quests);
    return SizedBox.fromSize(
      size: _size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CustomPaint(
            size: _size,
            painter: DrawPainter((canvas, _) {
              for (final quest in quests) {
                final open = rules.questOpen(quest);
                final path = Path()
                  ..addPolygon([
                    _centers[_end(quest, 0)]!,
                    _centers[_end(quest, 1)]!,
                  ], false);
                drawDashed(
                  canvas,
                  path,
                  strokePaint(
                    9,
                    open ? const Color(0xFF8A5A2B) : const Color(0xFFA5B4C6),
                  )..strokeCap = StrokeCap.butt,
                );
              }
            }),
          ),
          for (final archipelago in Archipelago.values) _island(archipelago),
          for (final (index, quest) in quests.indexed)
            _bridge(context, quest, places[index]),
        ],
      ),
    );
  }

  Widget _bridge(BuildContext context, Quest quest, Offset at) {
    final open = rules.questOpen(quest);
    final done = rules.questDone(quest);
    return Positioned(
      left: at.dx - 28,
      top: at.dy - 28,
      child: Semantics(
        button: true,
        label: context.texts.quest(quest.name),
        child: GestureDetector(
          onTap: () => onQuest(quest),
          child: Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: open ? AppColors.star : const Color(0xFFDDE6F0),
                border: Border.all(
                  width: 3,
                  color: open
                      ? const Color(0xFF8A5A2B)
                      : const Color(0xFF8193AD),
                ),
              ),
              child: Icon(
                done
                    ? Icons.star_rounded
                    : open
                    ? Icons.explore_rounded
                    : Icons.lock_rounded,
                size: 26,
                color: open ? const Color(0xFF6B4218) : const Color(0xFF5B6B84),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _island(Archipelago archipelago) {
    final center = _centers[archipelago]!;
    final color = AppColors.archipelago(archipelago);
    // Progression : part des nœuds de la classe déjà validés.
    final own = [
      for (final branch in rules.catalogue.of(archipelago))
        for (final node in rules.visibleIn(branch))
          if (node.grade == rules.grade) node,
    ];
    final done = own.where((n) => rules.of(n.code).validated).length;
    return Positioned(
      left: center.dx - 92,
      top: center.dy - 66,
      child: Semantics(
        button: true,
        label: '${archipelago.code}, $done / ${own.length}',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onArchipelago(archipelago),
          child: SizedBox(
            width: 184,
            height: 142,
            child: Stack(
              children: [
                CustomPaint(
                  size: const Size(184, 106),
                  painter: DrawPainter(
                    (canvas, size) => _paintIsland(
                      canvas,
                      size,
                      color,
                      own.isEmpty ? 0 : done / own.length,
                      own.isNotEmpty,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ExcludeSemantics(
                      child: Text(
                        archipelago.code,
                        softWrap: false,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void _paintIsland(
    Canvas canvas,
    Size size,
    Color color,
    double share,
    bool active,
  ) {
    Path blob(double inset) {
      final box = (Offset.zero & size).deflate(inset);
      return Path()
        ..moveTo(box.left, box.center.dy)
        ..cubicTo(
          box.left,
          box.top - 4,
          box.left + box.width * .3,
          box.top + 2,
          box.center.dx,
          box.top + 4,
        )
        ..cubicTo(
          box.right - box.width * .16,
          box.top + 4,
          box.right + 3,
          box.top + box.height * .22,
          box.right,
          box.center.dy + 6,
        )
        ..cubicTo(
          box.right - 2,
          box.bottom + 5,
          box.center.dx + box.width * .2,
          box.bottom - 2,
          box.center.dx,
          box.bottom - 3,
        )
        ..cubicTo(
          box.left + box.width * .2,
          box.bottom + 2,
          box.left,
          box.bottom - 4,
          box.left,
          box.center.dy,
        );
    }

    canvas.drawPath(blob(0), fillPaint(const Color(0xFF8ED0F5)));
    canvas.drawPath(blob(9), fillPaint(AppColors.sand));
    const dots = [
      Offset(38, 60), Offset(74, 44), Offset(110, 62), Offset(146, 44), //
    ];
    for (var i = 0; i + 1 < dots.length; i++) {
      canvas.drawLine(
        dots[i],
        dots[i + 1],
        strokePaint(4, color.withValues(alpha: active ? .7 : .25)),
      );
    }
    for (final (i, dot) in dots.indexed) {
      final filled = share >= (i + 1) / dots.length - 1e-9;
      canvas.drawCircle(dot, 11, fillPaint(filled ? color : Colors.white));
      canvas.drawCircle(
        dot,
        11,
        strokePaint(4, active ? color : color.withValues(alpha: .35)),
      );
      if (filled) drawStar(canvas, dot, 7, AppColors.star);
    }
  }
}

/// Les trois exercices proposés par le compagnon (EF-10).
class _Suggestions extends StatelessWidget {
  const _Suggestions({
    required this.companion,
    required this.recommendations,
    required this.onNode,
    required this.onCompanion,
  });

  final Companion companion;
  final List<Recommendation> recommendations;
  final ValueChanged<GameNode> onNode;
  final VoidCallback onCompanion;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Row(
              spacing: 10,
              children: [
                Tooltip(
                  message: context.texts.companionChange,
                  child: InkWell(
                    onTap: onCompanion,
                    customBorder: const CircleBorder(),
                    child: CompanionView(companion: companion, width: 70),
                  ),
                ),
                Expanded(
                  child: Text(
                    context.texts.mapStart,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  for (final item in recommendations)
                    Expanded(child: _suggestion(context, item)),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _suggestion(BuildContext context, Recommendation item) {
    final color = AppColors.archipelago(item.node.archipelago);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.edgeOf(color),
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => onNode(item.node),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 82),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.node.game,
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        height: 1.15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      context.texts.reason(item.reason.name),
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
