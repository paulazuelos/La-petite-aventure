import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/map/reward.dart';
import '../../state/session/adventure_state.dart';
import '../shared/page_frame.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';

/// Album et île (ECR-10) : autocollants gagnés, décors à placer.
class AlbumScreen extends StatelessWidget {
  const AlbumScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final adventure = context.watch<AdventureState>();
    final decors = adventure.rewards
        .where((reward) => reward.kind == RewardKind.decor)
        .toList();
    final owned = {
      for (final reward in adventure.rewards)
        if (reward.kind == RewardKind.sticker) reward.code,
    };
    final stored = decors.where((reward) => reward.place == null).toList();
    final text = Theme.of(context).textTheme;
    return PageFrame(
      title: texts.albumTitle,
      onBack: onBack,
      // L'île ne défile pas : y glisser un décor ne doit pas bouger la page.
      child: Column(
        spacing: 10,
        children: [
          Flexible(
            flex: 6,
            child: _Island(
              decors: decors.where((reward) => reward.place != null).toList(),
            ),
          ),
          Expanded(
            flex: 7,
            child: ListView(
              children: [
                if (decors.isNotEmpty) ...[
                  _card([
                    Text(texts.albumDecors, style: text.titleMedium),
                    Text(
                      stored.isEmpty ? texts.albumHint : texts.albumPlace,
                      style: text.bodySmall,
                    ),
                    if (stored.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final (index, reward) in stored.indexed)
                            IconButton(
                              onPressed: () => adventure.placeDecor(reward, (
                                .3 + .2 * (index % 3),
                                .45,
                              )),
                              icon: SvgPicture.asset(
                                reward.asset,
                                width: 56,
                                height: 56,
                              ),
                            ),
                        ],
                      ),
                  ]),
                  const SizedBox(height: 10),
                ],
                _card([
                  Text(
                    texts.albumStickers(owned.length, stickers.length),
                    style: text.titleMedium,
                  ),
                  if (owned.isEmpty)
                    Text(texts.albumEmpty, style: text.bodySmall),
                  GridView.count(
                    crossAxisCount: 6,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      for (final code in stickers)
                        owned.contains(code)
                            ? SvgPicture.asset('assets/stickers/$code.svg')
                            : Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFFA9BBD0),
                                    width: 2,
                                  ),
                                ),
                              ),
                    ],
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(List<Widget> children) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(26),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: children,
    ),
  );
}

/// L'île de l'enfant. Un décor se glisse, ou se range en le touchant.
class _Island extends StatefulWidget {
  const _Island({required this.decors});

  final List<Reward> decors;

  @override
  State<_Island> createState() => _IslandState();
}

class _IslandState extends State<_Island> {
  static const _size = 74.0;

  /// Décor en cours de déplacement, et sa place provisoire.
  int? _moving;
  Offset _at = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final adventure = context.read<AdventureState>();
    return AspectRatio(
      aspectRatio: 1.15,
      child: LayoutBuilder(
        builder: (context, box) {
          final area = Size(box.maxWidth - _size, box.maxHeight - _size);
          Offset placeOf(Reward reward) => reward.id == _moving
              ? _at
              : Offset(
                  reward.place!.$1 * area.width,
                  reward.place!.$2 * area.height,
                );
          // Le plus bas passe devant les autres.
          final sorted = [...widget.decors]
            ..sort((a, b) => placeOf(a).dy.compareTo(placeOf(b).dy));
          return Stack(
            children: [
              Positioned.fill(
                child: Container(
                  margin: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.sand,
                    borderRadius: BorderRadius.circular(110),
                    border: Border.all(
                      color: const Color(0xFF8ED0F5),
                      width: 9,
                    ),
                  ),
                ),
              ),
              for (final reward in sorted)
                Positioned(
                  key: ValueKey(reward.id),
                  left: placeOf(reward).dx,
                  top: placeOf(reward).dy,
                  child: GestureDetector(
                    onTap: () => adventure.placeDecor(reward, null),
                    onPanStart: (_) => setState(() {
                      _at = placeOf(reward);
                      _moving = reward.id;
                    }),
                    onPanUpdate: (d) => setState(
                      () => _at = Offset(
                        (_at.dx + d.delta.dx).clamp(0, area.width),
                        (_at.dy + d.delta.dy).clamp(0, area.height),
                      ),
                    ),
                    onPanEnd: (_) {
                      adventure.placeDecor(reward, (
                        _at.dx / area.width,
                        _at.dy / area.height,
                      ));
                      setState(() => _moving = null);
                    },
                    child: SvgPicture.asset(
                      reward.asset,
                      width: _size,
                      height: _size,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
