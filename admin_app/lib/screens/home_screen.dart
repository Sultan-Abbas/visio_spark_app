import 'package:flutter/material.dart';

import '../data/campus_store.dart';
import 'locations_screen.dart';
import 'routes_screen.dart';
import 'sections_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final CampusStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  String? _sectionId;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.store,
    builder: (context, _) {
      final store = widget.store;
      if (store.loading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (store.loadError != null) {
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(store.loadError!),
                const SizedBox(height: 12),
                FilledButton(onPressed: store.load, child: const Text('Retry')),
              ],
            ),
          ),
        );
      }
      // The filtered section may have been deleted.
      if (_sectionId != null && store.section(_sectionId!) == null) {
        _sectionId = null;
      }
      return Scaffold(
        body: IndexedStack(
          index: _tab,
          children: [
            SectionsScreen(
              store: store,
              onOpen: (section) => setState(() {
                _sectionId = section.id;
                _tab = 1;
              }),
            ),
            LocationsScreen(
              store: store,
              sectionId: _sectionId,
              onSectionChanged: (id) => setState(() => _sectionId = id),
            ),
            RoutesScreen(store: store),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.category_outlined),
              label: 'Sections',
            ),
            NavigationDestination(
              icon: Icon(Icons.place_outlined),
              label: 'Locations',
            ),
            NavigationDestination(
              icon: Icon(Icons.route_outlined),
              label: 'Routes',
            ),
          ],
        ),
      );
    },
  );
}
