import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';

import '../data/campus_store.dart';
import '../recent_places.dart';
import '../router.dart';
import '../theme.dart';
import '../widgets/campus_map.dart';
import '../widgets/error_view.dart';

class LocationDetailsScreen extends StatelessWidget {
  const LocationDetailsScreen({super.key, required this.locationId});

  final String locationId;

  @override
  Widget build(BuildContext context) => Builder(
    builder: (context) {
      final store = context.watch<CampusStore>();
      if (dataNotReady(store) case final page?) return page;
      final location = store.location(locationId);
      if (location == null) {
        return ErrorScreen(
          kind: ErrorKind.gone,
          actionLabel: 'Back to home',
          onAction: () => context.go(AppRoutes.home),
        );
      }
      // Remember it for the Recent list on Home.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<RecentPlaces>().add(location.id),
      );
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
              onPressed: () => context.push(AppRoutes.navigate(location.id)),
              icon: const Icon(Icons.navigation),
              label: const Text('Start navigation'),
            ),
          ),
        ),
      );
    },
  );
}
