import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../domain/games/visual.dart';
import '../shared/game_button.dart';
import '../shared/texts.dart';
import '../theme/app_colors.dart';
import 'game_host.dart';
import 'statement_text.dart';
import 'visual_view.dart';

/// Énoncé et zone de réponse, l'un sous l'autre. Sur un petit écran, chacun
/// défile de son côté : la réponse reste toujours visible.
class GameLayout extends StatelessWidget {
  const GameLayout({
    super.key,
    required this.statement,
    this.answers,
    this.answersShare = .62,
    this.padding = const EdgeInsets.all(16),
    this.scrollable = true,
  });

  final Widget statement;
  final Widget? answers;

  /// Part maximale de la hauteur donnée aux réponses.
  final double answersShare;
  final EdgeInsets padding;

  /// Faux quand le jeu se joue au glisser dans la carte blanche.
  final bool scrollable;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: scrollable
                ? LayoutBuilder(
                    builder: (context, inner) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: inner.maxHeight,
                          minWidth: inner.maxWidth,
                        ),
                        child: Center(
                          child: Padding(padding: padding, child: statement),
                        ),
                      ),
                    ),
                  )
                : Padding(
                    padding: padding,
                    child: Center(child: statement),
                  ),
          ),
        ),
        if (answers case final answers?)
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: box.maxHeight * answersShare,
            ),
            child: SingleChildScrollView(child: answers),
          ),
      ],
    ),
  );
}

/// Texte à lire, énoncé et dessin d'une question.
class Statement extends StatelessWidget {
  const Statement({
    super.key,
    this.passage,
    this.text = '',
    this.visual,
    this.filled,
    this.maxVisualHeight = 230,
    this.hint = '',
  });

  final String? passage;
  final String text;
  final Visual? visual;
  final String? filled;
  final double maxVisualHeight;

  /// Aide affichée sous l'énoncé après deux erreurs.
  final String hint;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      if (passage case final passage?) PassageView(passage),
      if (visual case final visual?)
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxVisualHeight),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: VisualView(visual, fontSize: 40),
          ),
        ),
      if (text.isNotEmpty)
        StatementText(
          text,
          filled: filled,
          fontSize: text.length < 14
              ? 38
              : text.length < 60
              ? 28
              : 24,
        ),
      if (hint.isNotEmpty) HintBox(hint),
    ],
  );
}

class PassageView extends StatelessWidget {
  const PassageView(this.passage, {super.key});

  final String passage;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF8E8),
      borderRadius: BorderRadius.circular(18),
    ),
    child: StatementText(passage, fontSize: 24, align: TextAlign.start),
  );
}

/// Astuce ou étape intermédiaire, sur fond de sable.
class HintBox extends StatelessWidget {
  const HintBox(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.sand,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        const Icon(Icons.lightbulb_rounded, color: Color(0xFFA9500F)),
        Flexible(
          child: StatementText(text, fontSize: 20, align: TextAlign.start),
        ),
      ],
    ),
  );
}

enum TileLook { normal, chosen, right, faded, hinted }

/// Tuile blanche à toucher : un choix, une lettre, une touche.
class GameTile extends StatelessWidget {
  const GameTile({
    super.key,
    required this.child,
    this.onTap,
    this.look = TileLook.normal,
    this.minHeight = 56,
    this.minWidth = 48,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    this.semanticLabel,
    this.radius = 18,
    this.onCard = false,
  });

  static const _edge = 4.0;

  final Widget child;
  final VoidCallback? onTap;
  final TileLook look;
  final double minHeight;
  final double minWidth;
  final EdgeInsets padding;
  final String? semanticLabel;
  final double radius;

  /// Tuile posée sur une carte blanche : elle prend un fond bleuté.
  final bool onCard;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    final (fill, border, edge) = switch (look) {
      TileLook.normal => (
        onCard ? GameColors.tile : Colors.white,
        MediaQuery.highContrastOf(context) ? AppColors.ink : Colors.transparent,
        AppColors.whiteEdge,
      ),
      TileLook.chosen => (
        GameColors.chosenFill,
        GameColors.chosen,
        AppColors.whiteEdge,
      ),
      TileLook.right => (
        GameColors.rightFill,
        GameColors.right,
        GameColors.right,
      ),
      TileLook.hinted => (
        const Color(0xFFFFF3D6),
        AppColors.star,
        AppColors.star,
      ),
      TileLook.faded => (
        const Color(0xFFE4EEF6),
        Colors.transparent,
        Colors.transparent,
      ),
    };
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      selected: look == TileLook.chosen || look == TileLook.right,
      child: Padding(
        padding: const EdgeInsets.only(bottom: _edge),
        child: DecoratedBox(
          // La tranche se dessine hors de la tuile.
          decoration: BoxDecoration(
            borderRadius: shape,
            boxShadow: [BoxShadow(color: edge, offset: const Offset(0, _edge))],
          ),
          child: Material(
            color: fill,
            shape: RoundedRectangleBorder(
              borderRadius: shape,
              side: BorderSide(color: border, width: 3),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: shape,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: minHeight - 6,
                  minWidth: minWidth - 6,
                ),
                child: Padding(
                  padding: padding,
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Opacity(
                      opacity: look == TileLook.faded ? .4 : 1,
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bouton « Valider » des jeux où l'enfant peut corriger avant de répondre.
class ValidateButton extends StatelessWidget {
  const ValidateButton({super.key, required this.onPressed, this.label});

  final VoidCallback? onPressed;
  final String? label;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: GameButton(
      label: label ?? context.texts.validate,
      onPressed: onPressed,
    ),
  );
}

/// Montre [child] pendant [delay], puis le cache. Un bouton le remontre.
class BriefView extends StatefulWidget {
  const BriefView({
    super.key,
    required this.delay,
    required this.child,
    this.forceVisible = false,
    this.onHidden,
  });

  final Duration? delay;
  final Widget child;
  final bool forceVisible;
  final VoidCallback? onHidden;

  @override
  State<BriefView> createState() => _BriefViewState();
}

class _BriefViewState extends State<BriefView> {
  bool _visible = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _hideLater();
  }

  void _hideLater() {
    if (widget.delay case final delay?) {
      _timer = Timer(delay, () {
        if (!mounted) return;
        setState(() => _visible = false);
        widget.onHidden?.call();
      });
    }
  }

  void _show() {
    setState(() => _visible = true);
    _timer?.cancel();
    _hideLater();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.delay == null || _visible || widget.forceVisible) {
      return widget.child;
    }
    return SizedBox(
      width: 230,
      child: GameButton.white(label: context.texts.showAgain, onPressed: _show),
    );
  }
}
