import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../data/campus_store.dart';
import '../theme.dart';
import '../widgets/campus_map.dart';
import '../widgets/common.dart';
import 'navigation_screen.dart';

class LocationDetailsScreen extends StatelessWidget {
  const LocationDetailsScreen({
    super.key,
    required this.store,
    required this.locationId,
  });

  final CampusStore store;
  final String locationId;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final location = store.location(locationId);
      if (location == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Location')),
          body: const EmptyState(
            icon: Icons.wrong_location_outlined,
            message: 'This location is no longer available.',
          ),
        );
      }
      final section = store.section(location.sectionId);
      final details = [
        (Icons.category_outlined, 'Section', section?.name ?? ''),
        (Icons.apartment, 'Building', location.building),
        (Icons.layers_outlined, 'Floor', location.floor),
        (Icons.meeting_room_outlined, 'Room', location.roomNumber),
        (Icons.person_outline, 'Teacher', location.teacherName),
        (Icons.info_outline, 'Description', location.description),
      ];
      return Scaffold(
        appBar: AppBar(title: Text(location.name)),
        body: ListView(
          children: [
            SizedBox(
              height: 200,
              child: CampusMap(
                key: ValueKey(location.position),
                center: location.position,
                layers: [
                  MarkerLayer(
                    markers: [
                      pinMarker(
                        location.position,
                        sectionColor(section),
                        sectionIcon(section),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                location.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            for (final (icon, label, value) in details)
              if (value.isNotEmpty)
                ListTile(
                  leading: Icon(icon),
                  title: Text(value),
                  subtitle: Text(label),
                ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      NavigationScreen(store: store, locationId: location.id),
                ),
              ),
              icon: const Icon(Icons.navigation),
              label: const Text('Start navigation'),
            ),
          ),
        ),
      );
    },
  );
}
