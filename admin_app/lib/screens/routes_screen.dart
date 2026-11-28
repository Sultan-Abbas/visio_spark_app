import 'package:flutter/material.dart';

import '../data/campus_store.dart';
import '../models.dart';
import '../routing.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'route_editor_screen.dart';

/// Every destination and whether it has a working route.
class RoutesScreen extends StatelessWidget {
  const RoutesScreen({super.key, required this.store});

  final CampusStore store;

  String _status(Location location) {
    if (location.linkedNodeId == null) return 'No route yet';
    final route = routeTo(store.network, location);
    if (route.isEmpty) return 'Route not connected to the start';
    final start = startNode(store.network)!.label;
    return '${routeLength(route).round()} m from '
        '${start.isEmpty ? 'the start' : start}';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Routes')),
    body: store.locations.isEmpty
        ? const EmptyState(
            icon: Icons.route_outlined,
            message: 'Add a location first, then create its route.',
          )
        : ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: store.locations.length,
            itemBuilder: (context, i) {
              final location = store.locations[i];
              final section = store.section(location.sectionId);
              final ready = routeTo(store.network, location).isNotEmpty;
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: sectionColor(section),
                    foregroundColor: Colors.white,
                    child: Icon(sectionIcon(section)),
                  ),
                  title: Text(location.name),
                  subtitle: Text(_status(location)),
                  trailing: Icon(
                    ready ? Icons.check_circle : Icons.add_road,
                    color: ready ? Colors.green : Colors.orange,
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RouteEditorScreen(
                        store: store,
                        locationId: location.id,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
  );
}
