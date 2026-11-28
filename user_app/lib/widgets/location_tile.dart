import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../data/campus_store.dart';
import '../models.dart';
import '../router.dart';
import '../theme.dart';

/// A location in a list; opens its details.
class LocationTile extends StatelessWidget {
  const LocationTile({super.key, required this.location});

  final Location location;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CampusStore>();
    final section = store.section(location.sectionId);
    return Card(
      child: ListTile(
        leading: SectionBadge(section: section),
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
        onTap: () => context.push(AppRoutes.location(location.id)),
      ),
    );
  }
}
