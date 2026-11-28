import 'package:flutter/material.dart';

import '../data/campus_store.dart';
import '../widgets/common.dart';
import '../widgets/location_tile.dart';

/// The locations assigned to one section.
class SectionScreen extends StatelessWidget {
  const SectionScreen({
    super.key,
    required this.store,
    required this.sectionId,
  });

  final CampusStore store;
  final String sectionId;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final locations = store.locationsIn(sectionId);
      return Scaffold(
        appBar: AppBar(
          title: Text(store.section(sectionId)?.name ?? 'Section'),
        ),
        body: locations.isEmpty
            ? const EmptyState(
                icon: Icons.wrong_location_outlined,
                message: 'This section has no locations yet.',
              )
            : ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  for (final location in locations)
                    LocationTile(store: store, location: location),
                ],
              ),
      );
    },
  );
}
