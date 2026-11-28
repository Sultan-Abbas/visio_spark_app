import 'models.dart';

/// Locations whose name, room, teacher, building or section matches [query].
List<Location> searchLocations(
  List<Location> locations,
  List<Section> sections,
  String query,
) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return const [];
  final sectionNames = {for (final s in sections) s.id: s.name};
  return [
    for (final l in locations)
      if ([
        l.name,
        l.roomNumber,
        l.teacherName,
        l.building,
        sectionNames[l.sectionId] ?? '',
      ].any((text) => text.toLowerCase().contains(q)))
        l,
  ];
}
