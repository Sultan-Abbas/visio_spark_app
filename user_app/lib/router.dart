import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'data/campus_store.dart';
import 'screens/home_screen.dart';
import 'screens/location_details_screen.dart';
import 'screens/navigation_screen.dart';
import 'screens/section_screen.dart';
import 'widgets/double_back_to_exit.dart';

/// App paths, so screens never build path strings by hand.
abstract final class AppRoutes {
  static const home = '/';

  static String section(String id) => '/sections/${Uri.encodeComponent(id)}';

  static String location(String id) => '/locations/${Uri.encodeComponent(id)}';

  static String navigate(String locationId) =>
      '/locations/${Uri.encodeComponent(locationId)}/navigate';
}

GoRouter buildRouter(CampusStore store) => GoRouter(
  routes: [
    GoRoute(
      path: AppRoutes.home,
      builder: (_, _) => DoubleBackToExit(child: HomeScreen(store: store)),
      routes: [
        GoRoute(
          path: 'sections/:id',
          builder: (_, state) => SectionScreen(
            store: store,
            sectionId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: 'locations/:id',
          builder: (_, state) => LocationDetailsScreen(
            store: store,
            locationId: state.pathParameters['id']!,
          ),
          routes: [
            GoRoute(
              path: 'navigate',
              builder: (_, state) => NavigationScreen(
                store: store,
                locationId: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Not found')),
    body: Center(
      child: FilledButton(
        onPressed: () => context.go(AppRoutes.home),
        child: const Text('Back to home'),
      ),
    ),
  ),
);
