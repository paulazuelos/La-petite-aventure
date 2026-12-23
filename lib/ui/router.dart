import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/family/family_state.dart';
import 'family/parent_gate.dart';
import 'family/pin_setup_screen.dart';
import 'family/profiles_screen.dart';
import 'family/welcome_screen.dart';
import 'shared/pending_screen.dart';
import 'shared/texts.dart';
import 'theme/app_colors.dart';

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

  static String companion(int child) => '/enfant/$child/compagnon'; // ECR-04
  static String map(int child) => '/enfant/$child/carte'; // ECR-05
  static String archipelago(int child, String code) => // ECR-06
      '/enfant/$child/carte/${Uri.encodeComponent(code)}';
  static String exercise(int child, String node) => // ECR-07
      '/enfant/$child/noeud/$node';
  static String result(int child, String node) => // ECR-08
      '/enfant/$child/noeud/$node/fin';
  static String explanation(int child, String node) => // ECR-15
      '/enfant/$child/noeud/$node/explication';
  static String bedtime(int child) => '/enfant/$child/coucher'; // ECR-09
  static String album(int child) => '/enfant/$child/album'; // ECR-10
  static String notebook(int child) => '/enfant/$child/carnet'; // ECR-16
}

GoRouter buildRouter(FamilyState family, {String? initialLocation}) => GoRouter(
  initialLocation: initialLocation ?? Routes.profiles,
  refreshListenable: family,
  redirect: (context, state) => _redirect(family, state),
  // Une adresse inconnue ramène au choix du profil.
  onException: (_, _, router) => router.go(Routes.profiles),
  routes: [
    GoRoute(
      path: Routes.welcome,
      builder: (context, _) =>
          WelcomeScreen(onCreatePin: () => context.go(Routes.createPin)),
      routes: [
        GoRoute(
          path: 'code',
          builder: (context, _) =>
              PinSetupScreen(onBack: () => context.go(Routes.welcome)),
        ),
      ],
    ),
    GoRoute(
      path: Routes.profiles,
      builder: (context, _) => ProfilesScreen(
        onChild: (child) => context.go(
          child.companion == null
              ? Routes.companion(child.id!)
              : Routes.map(child.id!),
        ),
        onParents: () => context.go(Routes.parents),
      ),
      routes: [_parentRoutes(family), _childRoutes()],
    ),
  ],
);

String? _redirect(FamilyState family, GoRouterState state) {
  final onWelcome = state.matchedLocation.startsWith(Routes.welcome);
  if (!family.pinDefined) return onWelcome ? null : Routes.welcome;
  if (onWelcome) return Routes.profiles;
  // Un enfant supprimé, ou une adresse périmée, ramène au choix du profil.
  final child = state.pathParameters['enfant'];
  if (child != null && family.childById(int.tryParse(child)) == null) {
    return Routes.profiles;
  }
  return null;
}

/// Espace parents : chaque écran est derrière le code, même ouvert directement.
GoRoute _parentRoutes(FamilyState family) {
  Widget gated(BuildContext context, Widget child) =>
      ParentGate(onBack: () => context.go(Routes.profiles), child: child);

  GoRoute pending(String path, String Function(BuildContext) title) => GoRoute(
    path: path,
    builder: (context, _) => gated(
      context,
      PendingScreen(
        title: title(context),
        background: AppColors.paleSea,
        onBack: () => context.go(Routes.parents),
      ),
    ),
  );

  return GoRoute(
    path: 'parents',
    // Quitter l'espace parents le verrouille.
    onExit: (_, _) {
      family.lock();
      return true;
    },
    builder: (context, _) => gated(
      context,
      PendingScreen(
        title: context.texts.parentArea,
        background: AppColors.paleSea,
        onBack: () => context.go(Routes.profiles),
        links: {
          context.texts.screenNewChild: () => context.go(Routes.newChild),
          context.texts.screenSkills: () => context.go(Routes.skills),
          context.texts.screenSettings: () => context.go(Routes.settings),
        },
      ),
    ),
    routes: [
      pending('notions', (context) => context.texts.screenSkills),
      pending('reglages', (context) => context.texts.screenSettings),
      pending('enfant', (context) => context.texts.screenNewChild),
    ],
  );
}

GoRoute _childRoutes() {
  int childOf(GoRouterState state) =>
      int.parse(state.pathParameters['enfant']!);

  GoRoute pending(
    String path,
    String Function(BuildContext) title, {
    required String Function(int child) back,
    List<RouteBase> routes = const [],
  }) => GoRoute(
    path: path,
    builder: (context, state) => PendingScreen(
      title: title(context),
      onBack: () => context.go(back(childOf(state))),
    ),
    routes: routes,
  );

  return GoRoute(
    path: 'enfant/:enfant',
    redirect: (_, state) =>
        state.uri.pathSegments.length == 2 ? Routes.map(childOf(state)) : null,
    routes: [
      pending(
        'compagnon',
        (context) => context.texts.screenCompanion,
        back: (_) => Routes.profiles,
      ),
      pending(
        'carte',
        (context) => context.texts.screenMap,
        back: (_) => Routes.profiles,
        routes: [
          pending(
            ':archipel',
            (context) => context.texts.screenArchipelago,
            back: Routes.map,
          ),
        ],
      ),
      pending(
        'noeud/:noeud',
        (context) => context.texts.screenExercise,
        back: Routes.map,
        routes: [
          pending(
            'fin',
            (context) => context.texts.screenResult,
            back: Routes.map,
          ),
          pending(
            'explication',
            (context) => context.texts.screenExplanation,
            back: Routes.map,
          ),
        ],
      ),
      pending(
        'coucher',
        (context) => context.texts.screenBedtime,
        back: (_) => Routes.profiles,
      ),
      pending(
        'album',
        (context) => context.texts.screenAlbum,
        back: Routes.map,
      ),
      pending(
        'carnet',
        (context) => context.texts.screenNotebook,
        back: Routes.map,
      ),
    ],
  );
}
