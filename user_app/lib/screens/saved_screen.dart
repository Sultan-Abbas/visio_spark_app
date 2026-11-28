import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/campus_store.dart';
import '../saved_places.dart';
import '../widgets/common.dart';
import '../widgets/error_view.dart';
import '../widgets/location_tile.dart';

/// The Saved tab: places the visitor bookmarked from a details page.
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CampusStore>();
    if (dataNotReady(store) case final page?) return page;
    // A saved place the admin later deleted is simply left out.
    final places = [
      for (final id in context.watch<SavedPlaces>().ids) ?store.location(id),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Saved')),
      body: places.isEmpty
          ? const EmptyState(
              icon: Icons.bookmark_border_rounded,
              message:
                  'No saved places yet.\n'
                  'Tap the bookmark on any place to keep it here, '
                  'like your classroom or a teacher\'s office.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                for (final location in places) LocationTile(location: location),
              ],
            ),
    );
  }
}
