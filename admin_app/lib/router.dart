import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import 'data/campus_store.dart';
import 'screens/dashboard_screen.dart';
import 'screens/home_screen.dart';
import 'screens/location_form_screen.dart';
import 'screens/locations_screen.dart';
import 'screens/map_picker_screen.dart';
import 'screens/route_editor_screen.dart';
import 'screens/routes_screen.dart';
import 'screens/sections_screen.dart';
import 'widgets/double_back_to_exit.dart';
import 'widgets/error_view.dart';

/// App paths, so screens never build path strings by hand.
abstract final class AppRoutes {
  static const home = '/home';
  static const sections = '/sections';
  static const routes = '/routes';
  static const pickOnMap = '/pick-on-map';

  static String locations({String? sectionId}) => sectionId == null
      ? '/locations'
      : '/locations?section=${Uri.encodeQueryComponent(sectionId)}';

  static String newLocation({String? sectionId}) => sectionId == null
      ? '/locations/new'
      : '/locations/new?section=${Uri.encodeQueryComponent(sectionId)}';

  static String editLocation(String id) =>
      '/locations/${Uri.encodeComponent(id)}/edit';

  static String routeEditor(String locationId) =>
      '/routes/${Uri.encodeComponent(locationId)}';
}

/// Screens read [CampusStore] from Provider, so routes pass only ids.
GoRouter buildRouter() => GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) =>
          DoubleBackToExit(child: HomeScreen(shell: shell)),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (_, _) => const DashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.sections,
              builder: (_, _) => const SectionsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/locations',
              builder: (_, state) => LocationsScreen(
                requestedSectionId: state.uri.queryParameters['section'],
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.routes,
              builder: (_, _) => const RoutesScreen(),
            ),
          ],
        ),
      ],
    ),
    // Full-screen pages open above the tabs.
    GoRoute(
      path: '/locations/new',
      builder: (_, state) =>
          LocationFormScreen(sectionId: state.uri.queryParameters['section']),
    ),
    GoRoute(
      path: '/locations/:id/edit',
      // A deleted or unknown location goes back to the list.
      redirect: (context, state) =>
          context.read<CampusStore>().location(state.pathParameters['id']!) ==
              null
          ? AppRoutes.locations()
          : null,
      builder: (_, state) =>
          LocationFormScreen(locationId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/routes/:id',
      builder: (_, state) =>
          RouteEditorScreen(locationId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: AppRoutes.pickOnMap,
      builder: (_, state) => MapPickerScreen(
        initial: state.extra is LatLng ? state.extra as LatLng : null,
      ),
    ),
  ],
  errorBuilder: (context, state) => ErrorScreen(
    kind: ErrorKind.notFound,
    actionLabel: 'Back to dashboard',
    onAction: () => context.go(AppRoutes.home),
  ),
);
