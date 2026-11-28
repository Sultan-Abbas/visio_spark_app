import 'package:go_router/go_router.dart';

import 'screens/home_screen.dart';
import 'screens/location_details_screen.dart';
import 'screens/navigation_screen.dart';
import 'screens/section_screen.dart';
import 'widgets/double_back_to_exit.dart';
import 'widgets/error_view.dart';

/// App paths, so screens never build path strings by hand.
abstract final class AppRoutes {
  static const home = '/';

  static String section(String id) => '/sections/${Uri.encodeComponent(id)}';

  static String location(String id) => '/locations/${Uri.encodeComponent(id)}';

  static String navigate(String locationId) =>
      '/locations/${Uri.encodeComponent(locationId)}/navigate';
}

/// Screens read the campus data from Provider, so routes pass only ids.
GoRouter buildRouter() => GoRouter(
  routes: [
    GoRoute(
      path: AppRoutes.home,
      builder: (_, _) => DoubleBackToExit(child: const HomeScreen()),
      routes: [
        GoRoute(
          path: 'sections/:id',
          builder: (_, state) =>
              SectionScreen(sectionId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: 'locations/:id',
          builder: (_, state) =>
              LocationDetailsScreen(locationId: state.pathParameters['id']!),
          routes: [
            GoRoute(
              path: 'navigate',
              builder: (_, state) =>
                  NavigationScreen(locationId: state.pathParameters['id']!),
            ),
          ],
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) => ErrorScreen(
    kind: ErrorKind.notFound,
    actionLabel: 'Back to home',
    onAction: () => context.go(AppRoutes.home),
  ),
);
