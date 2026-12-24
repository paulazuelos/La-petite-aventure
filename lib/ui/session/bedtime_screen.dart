import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/family/companion.dart';
import '../../state/family/settings_state.dart';
import '../../state/session/adventure_state.dart';
import '../../state/session/sound_state.dart';
import '../family/pin_dialog.dart';
import '../games/shape_painters.dart';
import '../shared/companion_view.dart';
import '../shared/game_button.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';

/// Barres du téléphone sur fond de nuit.
const _bars = SystemUiOverlayStyle(
  statusBarColor: Color(0x00000000),
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: AppColors.night,
  systemNavigationBarIconBrightness: Brightness.light,
);

/// Coucher (ECR-09) : le temps du jour est écoulé.
class BedtimeScreen extends StatefulWidget {
  const BedtimeScreen({
    super.key,
    required this.onNight,
    required this.onAlbum,
    required this.onExtended,
  });

  final VoidCallback onNight;
  final VoidCallback onAlbum;

  /// Un parent a accordé cinq minutes (EF-18).
  final VoidCallback onExtended;

  @override
  State<BedtimeScreen> createState() => _BedtimeScreenState();
}

class _BedtimeScreenState extends State<BedtimeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.read<SettingsState>()[.readAloud]) return;
      unawaited(context.read<SoundState>().speak(_text(context)));
    });
  }

  String _text(BuildContext context) {
    final adventure = context.read<AdventureState>();
    return context.texts.bedtimeText(
      adventure.playedToday,
      adventure.child!.name,
    );
  }

  Future<void> _extend() async {
    if (!await askPin(context) || !mounted) return;
    await context.read<AdventureState>().extendSession();
    if (mounted) widget.onExtended();
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final child = context.watch<AdventureState>().child!;
    final companion = child.companion ?? Companion.hulotte;
    final text = Theme.of(context).textTheme;
    return AnnotatedRegion(
      value: _bars,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: CustomPaint(
          painter: const DrawPainter(_sky),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [
                      const Spacer(flex: 3),
                      Center(
                        child: CompanionView(
                          companion: companion,
                          mood: CompanionMood.sleep,
                          width: 220,
                        ),
                      ),
                      Text(
                        texts.bedtimeTitle(texts.companionName(companion.name)),
                        textAlign: TextAlign.center,
                        style: text.headlineMedium!.copyWith(
                          color: AppColors.nightText,
                        ),
                      ),
                      Text(
                        _text(context),
                        textAlign: TextAlign.center,
                        style: text.bodyLarge!.copyWith(
                          color: AppColors.nightText,
                        ),
                      ),
                      const Spacer(),
                      GameButton.white(
                        label: texts.bedtimeNight,
                        onPressed: widget.onNight,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _link(texts.albumTitle, widget.onAlbum),
                          Flexible(child: _link(texts.bedtimeExtend, _extend)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _link(String label, VoidCallback onPressed) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: AppColors.nightText,
      minimumSize: const Size(56, 56),
      textStyle: Theme.of(context).textTheme.bodyLarge,
    ),
    child: Text(label),
  );

  static void _sky(Canvas canvas, Size size) {
    final random = Random(4);
    for (var i = 0; i < 26; i++) {
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height * .55,
        ),
        1 + random.nextDouble() * 1.6,
        fillPaint(Colors.white),
      );
    }
    final moon = Offset(size.width * .78, size.height * .12);
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: moon, radius: 38)),
      Path()..addOval(
        Rect.fromCircle(center: moon - const Offset(20, 10), radius: 34),
      ),
    );
    canvas.drawPath(crescent, fillPaint(AppColors.star));
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * .72)
        ..quadraticBezierTo(
          size.width * .3,
          size.height * .64,
          size.width * .55,
          size.height * .71,
        )
        ..quadraticBezierTo(
          size.width * .8,
          size.height * .78,
          size.width,
          size.height * .7,
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      fillPaint(const Color(0xFF1D3355)),
    );
  }
}
