import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_states.dart';
import '../domain/content/archipelago.dart';
import '../domain/content/catalogue.dart';
import '../domain/content/game_node.dart';
import '../domain/family/child.dart';
import '../state/session/adventure_state.dart';
import 'family/child_screen.dart';
import 'family/companion_screen.dart';
import 'family/parent_gate.dart';
import 'family/pin_setup_screen.dart';
import 'family/profiles_screen.dart';
import 'family/settings_screen.dart';
import 'family/welcome_screen.dart';
import 'map/album_screen.dart';
import 'map/archipelago_screen.dart';
import 'map/map_screen.dart';
import 'map/node_sheet.dart';
import 'map/notebook_screen.dart';
import 'session/bedtime_screen.dart';
import 'session/exercise_screen.dart';
import 'session/explanation_screen.dart';
import 'session/result_screen.dart';
import 'tracking/skills_screen.dart';
import 'tracking/tracking_screen.dart';

/// Adresses des écrans. Les codes ECR renvoient à la section 6 de la
/// spécification.
abstract final class Routes {
  static const welcome = '/bienvenue'; // ECR-01
  static const createPin = '/bienvenue/code'; // ECR-01
  static const profiles = '/'; // ECR-03
  static const parents = '/parents'; // ECR-11, puis ECR-12
  static const skills = '/parents/notions'; // ECR-13
  static const settings = '/parents/reglages'; // ECR-14
  static const newChild = '/parents/enfant'; // ECR-02

  static String editChild(int child) => '/parents/enfant/$child'; // ECR-02
  static String companion(int child) => '/enfant/$child/compagnon'; // ECR-04
  static String map(int child) => '/enfant/$child/carte'; // ECR-05
  static String archipelago(int child, String code) => // ECR-06
      '/enfant/$child/carte/${Uri.encodeComponent(code)}';
  static String exercise(int child, String node, {int? level}) => // ECR-07
      '/enfant/$child/noeud/$node${_level(level)}';
  static String result(int child, String node) => // ECR-08
      '/enfant/$child/noeud/$node/fin';
  static String explanation(int child, String node, {int? level}) => // ECR-15
      '/enfant/$child/noeud/$node/explication${_level(level)}';
  static String bedtime(int child) => '/enfant/$child/coucher'; // ECR-09
  static String album(int child) => '/enfant/$child/album'; // ECR-10
  static String notebook(int child) => '/enfant/$child/carnet'; // ECR-16

  static String _level(int? level) => level == null ? '' : '?palier=$level';

  /// Vrai sur la carte et dans les jeux, où le temps compte.
  static bool isPlaying(String path) =>
      RegExp(r'^/enfant/\d+/(carte|noeud)').hasMatch(path);
}

GoRouter buildRouter(AppStates states, {String? initialLocation}) => GoRouter(
  initialLocation: initialLocation ?? Routes.profiles,
  refreshListenable: Listenable.merge([states.family, states.adventure]),
  redirect: (context, state) => _redirect(states, state),
  // Une adresse inconnue ramène au choix du profil.
  onException: (_, _, router) => router.go(Routes.profiles),
  routes: [
    GoRoute(
      path: Routes.welcome,
      builder: (context, _) => WelcomeScreen(
        onCreatePin: () => context.go(Routes.createPin),
        onRestored: states.load,
      ),
      routes: [
        GoRoute(
          path: 'code',
          builder: (context, _) => PinSetupScreen(
            onBack: () => context.go(Routes.welcome),
            onDefined: states.family.definePin,
          ),
        ),
      ],
    ),
    GoRoute(
      path: Routes.profiles,
      builder: (context, _) => ProfilesScreen(
        onChild: (child) {
          // Un parent a pu ouvrir une notion ou désactiver un jeu : on relit.
          states.adventure.forget();
          context.go(
            child.companion == null
                ? Routes.companion(child.id!)
                : Routes.map(child.id!),
          );
        },
        onParents: () => context.go(Routes.parents),
      ),
    ),
    _parentRoutes(states),
    ..._childRoutes(states),
  ],
);

String? _redirect(AppStates states, GoRouterState state) {
  final AppStates(:family, :adventure) = states;
  final path = state.uri.path;
  final onWelcome = path.startsWith(Routes.welcome);
  if (!family.pinDefined) return onWelcome ? null : Routes.welcome;
  if (onWelcome) return Routes.profiles;
  final segments = state.uri.pathSegments;
  if (segments.isEmpty || segments.first != 'enfant') return null;
  // Un enfant supprimé, ou une adresse périmée, ramène au choix du profil.
  final id = segments.length < 2 ? null : int.tryParse(segments[1]);
  if (family.childById(id) == null) return Routes.profiles;
  if (segments.length == 2) return Routes.map(id!);
  if (adventure.child?.id != id) return null;
  // Le temps du jour est écoulé : la carte laisse place au coucher. Un exercice
  // commencé, lui, n'est jamais coupé (EF-11).
  if (segments[2] == 'carte' && adventure.timeIsUp) return Routes.bedtime(id!);
  if (segments[2] == 'coucher' && !adventure.timeIsUp) return Routes.map(id!);
  return null;
}

/// Espace parents : chaque écran est derrière le code, même ouvert directement.
GoRoute _parentRoutes(AppStates states) {
  final family = states.family;
  Widget gated(BuildContext context, Widget child) =>
      ParentGate(onBack: () => context.go(Routes.profiles), child: child);

  return GoRoute(
    path: Routes.parents,
    // Quitter l'espace parents le verrouille.
    onExit: (_, _) {
      family.lock();
      return true;
    },
    builder: (context, _) => _BackTo(
      onBack: () => context.go(Routes.profiles),
      child: gated(
        context,
        TrackingScreen(
          onBack: () => context.go(Routes.profiles),
          onSkills: () => context.go(Routes.skills),
          onSettings: () => context.go(Routes.settings),
          onNewChild: () => context.go(Routes.newChild),
        ),
      ),
    ),
    routes: [
      GoRoute(
        path: 'notions',
        builder: (context, _) => gated(
          context,
          SkillsScreen(onBack: () => context.go(Routes.parents)),
        ),
      ),
      GoRoute(
        path: 'reglages',
        builder: (context, _) => gated(
          context,
          SettingsScreen(
            onBack: () => context.go(Routes.parents),
            onNewChild: () => context.go(Routes.newChild),
            onEditChild: (child) => context.go(Routes.editChild(child.id!)),
            onRestored: () async {
              await states.load();
              await states.parent.load(family.children.firstOrNull);
            },
          ),
        ),
      ),
      GoRoute(
        path: 'enfant',
        builder: (context, _) => gated(
          context,
          ChildScreen(onBack: () => context.go(Routes.parents)),
        ),
      ),
      GoRoute(
        path: 'enfant/:enfant',
        redirect: (_, state) =>
            family.childById(int.tryParse(state.pathParameters['enfant']!)) ==
                null
            ? Routes.settings
            : null,
        builder: (context, state) => gated(
          context,
          ChildScreen(
            child: family.childById(int.parse(state.pathParameters['enfant']!)),
            onBack: () => context.go(Routes.settings),
          ),
        ),
      ),
    ],
  );
}

/// Écrans de l'enfant, côte à côte et non imbriqués : la carte ne doit pas
/// vivre, ni parler, sous un exercice.
List<GoRoute> _childRoutes(AppStates states) {
  final AppStates(:family, :adventure, :catalogue) = states;

  GoRoute route(
    String path,
    Widget Function(BuildContext context, Child child, GoRouterState state)
    build, {
    String Function(int child) back = Routes.map,
    String? Function(int child, GoRouterState state)? redirect,
  }) => GoRoute(
    path: '/enfant/:enfant/$path',
    redirect: redirect == null
        ? null
        : (_, state) =>
              redirect(int.parse(state.pathParameters['enfant']!), state),
    builder: (context, state) {
      final id = int.parse(state.pathParameters['enfant']!);
      final child = family.childById(id);
      if (child == null) return const Scaffold();
      return _BackTo(
        onBack: () => context.go(back(id)),
        child: _ChildLoader(
          child: child,
          builder: (context) => build(context, child, state),
        ),
      );
    },
  );

  // Un nœud s'ouvre sur son explication quand elle est utile (EF-29).
  void open(BuildContext context, GameNode node, {int? level}) {
    final id = adventure.child!.id!;
    if (adventure.timeIsUp) return context.go(Routes.bedtime(id));
    final explain =
        catalogue.questOf(node.code) == null && adventure.shouldExplain(node);
    context.go(
      explain
          ? Routes.explanation(id, node.code, level: level)
          : Routes.exercise(id, node.code, level: level),
    );
  }

  Future<void> openSheet(BuildContext context, GameNode node) async {
    final choice = await showNodeSheet(context, node);
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case PlayLevel(:final level):
        open(context, node, level: level);
      case ExplainNode():
        context.go(Routes.explanation(adventure.child!.id!, node.code));
    }
  }

  Future<void> openQuest(BuildContext context, Quest quest) async {
    if (await showQuestSheet(context, quest) && context.mounted) {
      open(context, quest.node);
    }
  }

  GameNode nodeOf(GoRouterState state) =>
      catalogue[state.pathParameters['noeud']!]!;
  int? levelOf(GoRouterState state) {
    final level = int.tryParse(state.uri.queryParameters['palier'] ?? '');
    return level == null || level < 1 || level > nodeOf(state).levels.length
        ? null
        : level;
  }

  String? knownNode(int child, GoRouterState state) =>
      catalogue[state.pathParameters['noeud']!] == null
      ? Routes.map(child)
      : null;

  return [
    route(
      'compagnon',
      back: (id) => family.childById(id)?.companion == null
          ? Routes.profiles
          : Routes.map(id),
      (context, child, _) => CompanionScreen(
        child: child,
        onBack: () => context.go(
          child.companion == null ? Routes.profiles : Routes.map(child.id!),
        ),
        onChosen: (companion) async {
          final saved = await family.saveChild(
            child.copyWith(companion: companion),
          );
          adventure.refreshChild(saved);
          if (context.mounted) context.go(Routes.map(child.id!));
        },
      ),
    ),
    route(
      'carte',
      back: (_) => Routes.profiles,
      (context, child, _) => MapScreen(
        onProfiles: () => context.go(Routes.profiles),
        onAlbum: () => context.go(Routes.album(child.id!)),
        onNotebook: () => context.go(Routes.notebook(child.id!)),
        onCompanion: () => context.go(Routes.companion(child.id!)),
        onArchipelago: (archipelago) =>
            context.go(Routes.archipelago(child.id!, archipelago.code)),
        onNode: (node) => open(context, node),
        onQuest: (quest) => openQuest(context, quest),
      ),
    ),
    route(
      'carte/:archipel',
      redirect: (id, state) =>
          Archipelago.values.any(
            (a) => a.code == state.pathParameters['archipel'],
          )
          ? null
          : Routes.map(id),
      (context, child, state) => ArchipelagoScreen(
        archipelago: Archipelago.fromCode(state.pathParameters['archipel']!),
        onBack: () => context.go(Routes.map(child.id!)),
        onNode: (node) => openSheet(context, node),
        onQuest: (quest) => openQuest(context, quest),
      ),
    ),
    // L'exercice demande lui-même s'il faut s'arrêter : il ne passe pas par
    // [route], dont le retour serait immédiat.
    GoRoute(
      path: '/enfant/:enfant/noeud/:noeud',
      redirect: (_, state) =>
          knownNode(int.parse(state.pathParameters['enfant']!), state),
      builder: (context, state) {
        final id = int.parse(state.pathParameters['enfant']!);
        final child = family.childById(id);
        if (child == null) return const Scaffold();
        final node = nodeOf(state);
        return _ChildLoader(
          child: child,
          builder: (context) => ExerciseScreen(
            key: ValueKey(state.uri),
            node: node,
            level: levelOf(state),
            onClose: () => context.go(Routes.map(id)),
            onFinished: () => context.go(Routes.result(id, node.code)),
          ),
        );
      },
    ),
    route(
      'noeud/:noeud/fin',
      redirect: (id, state) =>
          adventure.lastResult == null ? Routes.map(id) : null,
      (context, child, _) => ResultScreen(
        result: adventure.lastResult!,
        onMap: () => context.go(Routes.map(child.id!)),
        onPlay: (node, {level}) => open(context, node, level: level),
      ),
    ),
    route(
      'noeud/:noeud/explication',
      redirect: knownNode,
      (context, child, state) => ExplanationScreen(
        key: ValueKey(state.uri),
        node: nodeOf(state),
        onClose: () => context.go(Routes.map(child.id!)),
        onPlay: () => context.go(
          Routes.exercise(child.id!, nodeOf(state).code, level: levelOf(state)),
        ),
      ),
    ),
    route(
      'coucher',
      back: (_) => Routes.profiles,
      (context, child, _) => BedtimeScreen(
        onNight: () => context.go(Routes.profiles),
        onAlbum: () => context.go(Routes.album(child.id!)),
        onExtended: () => context.go(Routes.map(child.id!)),
      ),
    ),
    route(
      'album',
      (context, child, _) =>
          AlbumScreen(onBack: () => context.go(Routes.map(child.id!))),
    ),
    route(
      'carnet',
      (context, child, _) =>
          NotebookScreen(onBack: () => context.go(Routes.map(child.id!))),
    ),
  ];
}

/// Le retour du téléphone fait comme le bouton de l'écran.
class _BackTo extends StatelessWidget {
  const _BackTo({required this.onBack, required this.child});

  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) onBack();
    },
    child: child,
  );
}

/// Charge l'aventure de [child] avant d'afficher ses écrans.
class _ChildLoader extends StatefulWidget {
  const _ChildLoader({required this.child, required this.builder});

  final Child child;
  final WidgetBuilder builder;

  @override
  State<_ChildLoader> createState() => _ChildLoaderState();
}

class _ChildLoaderState extends State<_ChildLoader> {
  @override
  void initState() {
    super.initState();
    if (!_ready(context.read<AdventureState>())) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(context.read<AdventureState>().select(widget.child));
        }
      });
    }
  }

  bool _ready(AdventureState adventure) =>
      adventure.child?.id == widget.child.id;

  @override
  Widget build(BuildContext context) =>
      context.select<AdventureState, bool>(_ready)
      ? Builder(builder: widget.builder)
      : const Scaffold();
}
