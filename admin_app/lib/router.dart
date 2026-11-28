import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import 'data/campus_store.dart';
import 'screens/home_screen.dart';
import 'screens/location_form_screen.dart';
import 'screens/locations_screen.dart';
import 'screens/map_picker_screen.dart';
import 'screens/route_editor_screen.dart';
import 'screens/routes_screen.dart';
import 'screens/sections_screen.dart';
import 'widgets/double_back_to_exit.dart';

/// App paths, so screens never build path strings by hand.
abstract final class AppRoutes {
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

GoRouter buildRouter(CampusStore store) => GoRouter(
  initialLocation: AppRoutes.sections,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => DoubleBackToExit(
        child: HomeScreen(store: store, shell: shell),
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.sections,
              builder: (_, _) =>
                  _live(store, () => SectionsScreen(store: store)),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/locations',
              builder: (_, state) => _live(
                store,
                () => LocationsScreen(
                  store: store,
                  requestedSectionId: state.uri.queryParameters['section'],
                ),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.routes,
              builder: (_, _) => _live(store, () => RoutesScreen(store: store)),
            ),
          ],
        ),
      ],
    ),
    // Full-screen pages open above the tabs.
    GoRoute(
      path: '/locations/new',
      builder: (_, state) => LocationFormScreen(
        store: store,
        sectionId: state.uri.queryParameters['section'],
      ),
    ),
    GoRoute(
      path: '/locations/:id/edit',
      // A deleted or unknown location goes back to the list.
      redirect: (_, state) =>
          store.location(state.pathParameters['id']!) == null
          ? AppRoutes.locations()
          : null,
      builder: (_, state) => LocationFormScreen(
        store: store,
        location: store.location(state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '/routes/:id',
      builder: (_, state) => RouteEditorScreen(
        store: store,
        locationId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: AppRoutes.pickOnMap,
      builder: (_, state) => MapPickerScreen(
        initial: state.extra is LatLng ? state.extra as LatLng : null,
      ),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Not found')),
    body: Center(
      child: FilledButton(
        onPressed: () => context.go(AppRoutes.sections),
        child: const Text('Back to sections'),
      ),
    ),
  ),
);

/// Rebuilds a tab page whenever the campus data changes.
Widget _live(CampusStore store, Widget Function() page) =>
    ListenableBuilder(listenable: store, builder: (_, _) => page());
