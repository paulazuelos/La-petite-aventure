import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/family/child.dart';
import '../../domain/session/play.dart';
import '../../domain/shared/dates.dart';
import '../../domain/tracking/tracking.dart';
import '../../state/family/family_state.dart';
import '../../state/family/parent_state.dart';
import '../family/parent_parts.dart';
import '../shared/game_button.dart';
import '../shared/page_frame.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';

/// Suivi (ECR-12), premier écran de l'espace parents : minutes de la semaine,
/// puis exercices du jour touché.
class TrackingScreen extends StatefulWidget {
  const TrackingScreen({
    super.key,
    required this.onBack,
    required this.onSkills,
    required this.onSettings,
    required this.onNewChild,
  });

  final VoidCallback onBack;
  final VoidCallback onSkills;
  final VoidCallback onSettings;
  final VoidCallback onNewChild;

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  late DateTime _day = context.read<ParentState>().now;
  List<Child>? _loaded;

  /// Relit le suivi à l'ouverture, puis après chaque ajout ou changement
  /// d'enfant : cet écran reste ouvert sous les autres pages du parent.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final children = context.watch<FamilyState>().children;
    if (identical(children, _loaded)) return;
    _loaded = children;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final parent = context.read<ParentState>();
      parent.load(
        children.where((c) => c.id == parent.child?.id).firstOrNull ??
            children.firstOrNull,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final parent = context.watch<ParentState>();
    final children = context.watch<FamilyState>().children;
    final child = parent.child;
    return PageFrame(
      title: texts.screenTracking,
      onBack: widget.onBack,
      background: AppColors.paleSea,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Expanded(
            child: children.isEmpty
                ? Center(
                    child: Text(
                      texts.trackingNoChild,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  )
                : ListView(
                    children: [
                      if (children.length > 1) ...[
                        ChoicePills(
                          values: children,
                          perRow: children.length.clamp(2, 3),
                          selected: children
                              .where((c) => c.id == child?.id)
                              .firstOrNull,
                          label: (c) => '${c.name}, ${c.grade.code}',
                          onSelected: parent.load,
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (child != null) ...[
                        _WeekCard(
                          day: _day,
                          onDay: (day) => setState(() => _day = day),
                        ),
                        _DayCard(day: _day),
                        const _StruggleCard(),
                      ],
                    ],
                  ),
          ),
          if (children.isEmpty)
            GameButton(
              label: texts.screenNewChild,
              onPressed: widget.onNewChild,
            )
          else
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: GameButton.white(
                    label: texts.screenSkills,
                    height: 60,
                    labelStyle: Theme.of(context).textTheme.titleMedium,
                    onPressed: child == null ? null : widget.onSkills,
                  ),
                ),
                Expanded(
                  child: GameButton.white(
                    label: texts.screenSettings,
                    height: 60,
                    labelStyle: Theme.of(context).textTheme.titleMedium,
                    onPressed: widget.onSettings,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.day, required this.onDay});

  final DateTime day;
  final ValueChanged<DateTime> onDay;

  static const _letters = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
  static const _bar = Color(0xFF8ED0F5);
  static const _chosen = Color(0xFF1F6FD1);

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final parent = context.watch<ParentState>();
    final week = weekOf(day);
    final minutes = [for (final date in week) parent.minutesOn(date)];
    final highest = minutes.fold(10, (a, b) => a > b ? a : b);
    final chosen = day.weekday - 1;
    final thisWeek = dayKey(weekOf(parent.now).first) == dayKey(week.first);
    return ParentCard(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    texts.trackingMinutes,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    texts.trackingWeek(
                      DateFormat.MMMd('fr').format(week.first),
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: texts.trackingPreviousWeek,
              onPressed: () =>
                  onDay(DateTime(day.year, day.month, day.day - 7)),
              icon: const Icon(Icons.chevron_left_rounded, size: 30),
            ),
            IconButton(
              tooltip: texts.trackingNextWeek,
              onPressed: thisWeek
                  ? null
                  : () => onDay(DateTime(day.year, day.month, day.day + 7)),
              icon: const Icon(Icons.chevron_right_rounded, size: 30),
            ),
          ],
        ),
        SizedBox(
          height: 170,
          child: BarChart(
            duration: Duration.zero,
            BarChartData(
              maxY: highest * 1.2,
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                topTitles: const AxisTitles(),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (value, meta) => SideTitleWidget(
                      meta: meta,
                      child: Text(
                        _letters[value.toInt()],
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.ink,
                          fontWeight: value.toInt() == chosen
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                // Toute la colonne se touche, même quand la barre est basse.
                allowTouchBarBackDraw: true,
                touchExtraThreshold: const EdgeInsets.all(12),
                handleBuiltInTouches: false,
                touchCallback: (event, response) {
                  if (event is! FlTapUpEvent) return;
                  final index = response?.spot?.touchedBarGroupIndex;
                  if (index != null) onDay(week[index]);
                },
                // Le nombre de minutes s'écrit au-dessus de chaque barre.
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => Colors.transparent,
                  tooltipPadding: EdgeInsets.zero,
                  tooltipMargin: 2,
                  getTooltipItem: (_, index, _, _) => BarTooltipItem(
                    minutes[index] == 0 ? '' : '${minutes[index]}',
                    const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < 7; i++)
                  BarChartGroupData(
                    x: i,
                    showingTooltipIndicators: const [0],
                    barRods: [
                      BarChartRodData(
                        toY: minutes[i] == 0
                            ? highest * .012
                            : minutes[i].toDouble(),
                        width: 26,
                        color: minutes[i] == 0
                            ? const Color(0xFFC9D6E4)
                            : i == chosen
                            ? _chosen
                            : _bar,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(minutes[i] == 0 ? 1 : 8),
                        ),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: highest * 1.2,
                          color: Colors.transparent,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final parent = context.watch<ParentState>();
    final plays = parent.playsOn(day);
    final name = DateFormat('EEEE d MMMM', 'fr').format(day);
    return ParentCard(
      title: texts.trackingDay(
        '${name[0].toUpperCase()}${name.substring(1)}',
        plays.where((play) => play.finished).length,
      ),
      children: [
        if (plays.isEmpty) Text(texts.trackingDayEmpty),
        for (final play in plays) _play(context, parent, play),
      ],
    );
  }

  Widget _play(BuildContext context, ParentState parent, Play play) {
    final node = parent.catalogue[play.node];
    if (node == null) return const SizedBox.shrink();
    final spec = node.levels[(play.level - 1).clamp(0, node.levels.length - 1)];
    return Row(
      spacing: 12,
      children: [
        Container(
          width: 8,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.archipelago(node.archipelago),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(node.game, style: Theme.of(context).textTheme.titleMedium),
              Text(
                spec.description,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        Text(
          play.finished
              ? context.texts.trackingScore(play.score, spec.length)
              : context.texts.trackingUnfinished,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}

class _StruggleCard extends StatelessWidget {
  const _StruggleCard();

  @override
  Widget build(BuildContext context) {
    final struggles = context.watch<ParentState>().struggles;
    if (struggles.isEmpty) return const SizedBox.shrink();
    return ParentCard(
      title: context.texts.trackingHelp,
      children: [
        for (final struggle in struggles.take(5))
          Text(
            context.texts.trackingHelpItem(
              struggle.node.game,
              struggle.failures,
              struggle.node.tip,
            ),
          ),
      ],
    );
  }
}
