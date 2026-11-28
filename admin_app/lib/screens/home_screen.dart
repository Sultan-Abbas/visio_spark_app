import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/campus_store.dart';
import '../widgets/error_view.dart';

/// The tab frame around Sections, Locations and Routes.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store, required this.shell});

  final CampusStore store;
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      if (dataNotReady(store) case final page?) return page;
      return Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          // Tapping the open tab again returns it to its first page.
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.category_outlined),
              selectedIcon: Icon(Icons.category),
              label: 'Sections',
            ),
            NavigationDestination(
              icon: Icon(Icons.place_outlined),
              selectedIcon: Icon(Icons.place),
              label: 'Locations',
            ),
            NavigationDestination(
              icon: Icon(Icons.route_outlined),
              selectedIcon: Icon(Icons.route),
              label: 'Routes',
            ),
          ],
        ),
      );
    },
  );
}
