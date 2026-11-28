import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../data/campus_store.dart';
import '../models.dart';
import '../router.dart';
import '../routing.dart';
import '../theme.dart';
import '../theme_controller.dart';
import '../widgets/common.dart';

/// Every destination and whether it has a working route.
class RoutesScreen extends StatelessWidget {
  const RoutesScreen({super.key});

  String _status(CampusStore store, Location location) {
    if (location.linkedNodeId == null) return 'No route yet';
    final route = routeTo(store.network, location);
    if (route.isEmpty) return 'Route not connected to the start';
    final start = startNode(store.network)!.label;
    return '${routeLength(route).round()} m from '
        '${start.isEmpty ? 'the start' : start}';
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CampusStore>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Routes'),
        actions: const [ThemeToggleButton(), AdminAvatar()],
      ),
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
                    leading: SectionBadge(section: section),
                    title: Text(location.name),
                    subtitle: Text(_status(store, location)),
                    trailing: Icon(
                      ready ? Icons.check_circle : Icons.add_road,
                      color: ready ? AppColors.primary : AppColors.destination,
                    ),
                    onTap: () =>
                        context.push(AppRoutes.routeEditor(location.id)),
                  ),
                );
              },
            ),
    );
  }
}
