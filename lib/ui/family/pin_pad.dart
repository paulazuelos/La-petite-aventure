import 'package:material_ui/material_ui.dart';

import '../../services/family/pin_service.dart';
import '../shared/game_button.dart';
import '../shared/page_frame.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Pavé de saisie du code parent (ECR-11). [onCompleted] est appelé au dernier
/// chiffre et renvoie un message d'erreur, ou `null` si le code est accepté.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.title,
    this.help,
    required this.onCompleted,
  });

  final String title;
  final String? help;
  final Future<String?> Function(String pin) onCompleted;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  static const _eraseKey = '<';

  String _pin = '';
  String? _error;

  Future<void> _addDigit(String digit) async {
    // Le code complet est en cours de vérification.
    if (_pin.length == PinService.length) return;
    setState(() {
      _pin += digit;
      _error = null;
    });
    if (_pin.length < PinService.length) return;
    final error = await widget.onCompleted(_pin);
    if (!mounted) return;
    setState(() {
      _pin = '';
      _error = error;
    });
  }

  void _erase() {
    if (_pin.isEmpty || _pin.length == PinService.length) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return FillingColumn(
      children: [
        const Spacer(),
        Text(
          widget.title,
          textAlign: TextAlign.center,
          style: textTheme.titleLarge,
        ),
        if (widget.help case final help?)
          Text(help, textAlign: TextAlign.center),
        Semantics(
          label: context.texts.pinDigits(_pin.length),
          liveRegion: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 18,
            children: [
              for (var i = 0; i < PinService.length; i++)
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < _pin.length ? AppColors.ink : null,
                    border: Border.all(color: AppColors.ink, width: 3),
                  ),
                ),
            ],
          ),
        ),
        // Place réservée : le pavé ne doit pas bouger quand l'erreur apparaît.
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 28),
          child: Semantics(
            liveRegion: true,
            child: Text(_error ?? '', textAlign: TextAlign.center),
          ),
        ),
        Center(
          child: SizedBox(
            width: 270,
            child: Column(
              spacing: 7,
              children: [
                for (final row in const [
                  ['1', '2', '3'],
                  ['4', '5', '6'],
                  ['7', '8', '9'],
                  ['', '0', _eraseKey],
                ])
                  Row(
                    spacing: 12,
                    children: [
                      for (final key in row) Expanded(child: _key(key)),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _key(String key) {
    if (key.isEmpty) return const SizedBox.shrink();
    final isErase = key == _eraseKey;
    return GameButton.white(
      label: isErase ? context.texts.erase : key,
      icon: isErase ? Icons.backspace_outlined : null,
      height: 68,
      radius: 18,
      labelStyle: readingStyle.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
      ),
      onPressed: isErase ? _erase : () => _addDigit(key),
    );
  }
}
