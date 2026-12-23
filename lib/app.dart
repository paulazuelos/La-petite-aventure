import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'state/family/family_state.dart';
import 'state/session/sound_state.dart';
import 'ui/router.dart';
import 'ui/theme/app_theme.dart';

class PetiteAventureApp extends StatefulWidget {
  const PetiteAventureApp({
    super.key,
    required this.family,
    required this.sound,
    this.initialLocation,
  });

  final FamilyState family;
  final SoundState sound;

  /// Premier écran, choisi seulement par les tests et les captures.
  final String? initialLocation;

  @override
  State<PetiteAventureApp> createState() => _PetiteAventureAppState();
}

class _PetiteAventureAppState extends State<PetiteAventureApp> {
  late final _router = buildRouter(
    widget.family,
    initialLocation: widget.initialLocation,
  );

  late final _lifecycle = AppLifecycleListener(
    // Le téléphone peut passer à l'enfant : l'espace parents se referme.
    onHide: widget.family.lock,
    onResume: widget.sound.checkVolume,
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: widget.family),
      ChangeNotifierProvider.value(value: widget.sound),
    ],
    child: MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: const Locale('fr'),
      supportedLocales: AppLocalizations.supportedLocales,
      // Les traductions de Material viennent de material_ui, pas de
      // flutter_localizations : les deux paquets ne se mélangent pas.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: buildTheme(),
      routerConfig: _router,
      builder: (context, child) => _Orientation(child: child!),
    ),
  );
}

/// Téléphone en portrait ; tablette en portrait et en paysage (ENF-02).
class _Orientation extends StatefulWidget {
  const _Orientation({required this.child});

  final Widget child;

  @override
  State<_Orientation> createState() => _OrientationState();
}

class _OrientationState extends State<_Orientation> {
  /// Largeur à partir de laquelle Android considère un écran comme une tablette.
  static const _tabletWidth = 600;

  bool? _isTablet;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= _tabletWidth;
    if (isTablet == _isTablet) return;
    _isTablet = isTablet;
    SystemChrome.setPreferredOrientations(
      isTablet ? const [] : const [DeviceOrientation.portraitUp],
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
