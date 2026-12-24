import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app_states.dart';
import 'l10n/app_localizations.dart';
import 'state/family/settings_state.dart';
import 'ui/router.dart';
import 'ui/theme/app_colors.dart';
import 'ui/theme/app_theme.dart';

class PetiteAventureApp extends StatefulWidget {
  const PetiteAventureApp({
    super.key,
    required this.states,
    this.initialLocation,
  });

  final AppStates states;

  /// Premier écran, choisi seulement par les tests et les captures.
  final String? initialLocation;

  @override
  State<PetiteAventureApp> createState() => _PetiteAventureAppState();
}

class _PetiteAventureAppState extends State<PetiteAventureApp> {
  late final AppStates _states = widget.states;
  late final _router = buildRouter(
    _states,
    initialLocation: widget.initialLocation,
  );
  bool _visible = true;
  String? _path;

  late final _lifecycle = AppLifecycleListener(
    onHide: () {
      _visible = false;
      _countTime();
      // Le téléphone peut passer à l'enfant : l'espace parents se referme.
      _states.family.lock();
      _states.sound.stop();
    },
    onResume: () {
      _visible = true;
      _states.adventure.checkDay();
      _countTime();
      _states.sound.checkVolume();
    },
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
    _router.routerDelegate.addListener(_onRoute);
  }

  /// La voix s'arrête ici, avant que l'écran suivant ne parle. L'arrêter à la
  /// fermeture de l'écran quitté couperait la consigne du suivant.
  void _onRoute() {
    final path = _router.routerDelegate.currentConfiguration.uri.path;
    if (path != _path) _states.sound.stop();
    _path = path;
    _countTime();
  }

  /// Le temps de jeu compte sur la carte et dans les jeux, application ouverte
  /// (EF-11).
  void _countTime() => _states.adventure.setPlaying(
    value:
        _visible &&
        Routes.isPlaying(_router.routerDelegate.currentConfiguration.uri.path),
  );

  @override
  void dispose() {
    _lifecycle.dispose();
    _router.routerDelegate.removeListener(_onRoute);
    _router.dispose();
    _states.adventure.setPlaying(value: false);
    _states.sound.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: _states.family),
      ChangeNotifierProvider.value(value: _states.settings),
      ChangeNotifierProvider.value(value: _states.sound),
      ChangeNotifierProvider.value(value: _states.adventure),
      ChangeNotifierProvider.value(value: _states.parent),
      Provider.value(value: _states.reports),
    ],
    child: Consumer<SettingsState>(
      builder: (context, settings, _) => MaterialApp.router(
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
        theme: buildTheme(
          contrast: settings[.contrast],
          spacing: settings[.spacing],
        ),
        routerConfig: _router,
        builder: (context, child) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              highContrast: media.highContrast || settings[.contrast],
              disableAnimations:
                  media.disableAnimations || !settings[.animations],
            ),
            child: AnnotatedRegion(
              value: _bars,
              child: _Orientation(child: child!),
            ),
          );
        },
      ),
    ),
  );
}

/// Barres du téléphone aux couleurs de l'application.
const _bars = SystemUiOverlayStyle(
  statusBarColor: Color(0x00000000),
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: AppColors.paleSea,
  systemNavigationBarIconBrightness: Brightness.dark,
);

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
