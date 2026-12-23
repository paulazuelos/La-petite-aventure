import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'texts.dart';

/// Cadre commun des écrans : bouton de retour, titre et contenu centré, limité
/// en largeur pour rester lisible sur tablette.
class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    this.title,
    this.onBack,
    this.background,
    required this.child,
  });

  final String? title;

  /// Sans fonction de retour, le bouton n'est pas affiché.
  final VoidCallback? onBack;
  final Color? background;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final header = [
      if (onBack != null)
        IconButton.filled(
          tooltip: context.texts.back,
          onPressed: onBack,
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Theme.of(context).colorScheme.onSurface,
            fixedSize: const Size.square(TouchSize.standard),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          icon: const Icon(Icons.arrow_back_rounded, size: 28),
        ),
      if (title case final title?)
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ),
    ];
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  if (header.isNotEmpty) Row(spacing: 12, children: header),
                  Expanded(child: child),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Colonne qui occupe toute la hauteur disponible et défile si elle manque de
/// place : petit téléphone, texte agrandi ou tablette en paysage.
class FillingColumn extends StatelessWidget {
  const FillingColumn({super.key, required this.children, this.spacing = 16});

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverFillRemaining(
        hasScrollBody: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: spacing,
          children: children,
        ),
      ),
    ],
  );
}
