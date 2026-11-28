import 'package:flutter/material.dart';

import '../data/campus_store.dart';
import '../models.dart';
import '../screens/location_details_screen.dart';
import '../theme.dart';

/// A location in a list; opens its details.
class LocationTile extends StatelessWidget {
  const LocationTile({super.key, required this.store, required this.location});

  final CampusStore store;
  final Location location;

  @override
  Widget build(BuildContext context) {
    final section = store.section(location.sectionId);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: sectionColor(section),
          foregroundColor: Colors.white,
          child: Icon(sectionIcon(section)),
        ),
        title: Text(location.name),
        subtitle: Text(
          [
            section?.name ?? '',
            location.building,
            location.floor,
            location.roomNumber,
            location.teacherName,
          ].where((s) => s.isNotEmpty).join(' · '),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                LocationDetailsScreen(store: store, locationId: location.id),
          ),
        ),
      ),
    );
  }
}
