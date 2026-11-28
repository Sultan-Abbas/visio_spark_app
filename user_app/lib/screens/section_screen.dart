import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/campus_store.dart';
import '../router.dart';
import '../widgets/common.dart';
import '../widgets/error_view.dart';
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
      if (dataNotReady(store) case final page?) return page;
      final section = store.section(sectionId);
      if (section == null) {
        return ErrorScreen(
          kind: ErrorKind.gone,
          actionLabel: 'Back to home',
          onAction: () => context.go(AppRoutes.home),
        );
      }
      final locations = store.locationsIn(sectionId);
      return Scaffold(
        appBar: AppBar(title: Text(section.name)),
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
