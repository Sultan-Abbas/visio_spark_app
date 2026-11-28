// End-to-end check against a running backend: what the Admin App writes,
// the User App can read, search and navigate to. Skipped unless API_URL is set:
//   API_URL=http://localhost:8000 flutter test test/backend_flow_test.dart
// It creates its own records and deletes them at the end.
@Tags(['backend'])
library;

import 'dart:io';

import 'package:campus_navigator_user/data/api_repository.dart';
import 'package:campus_navigator_user/data/campus_store.dart';
import 'package:campus_navigator_user/directions.dart';
import 'package:campus_navigator_user/models.dart';
import 'package:campus_navigator_user/routing.dart';
import 'package:campus_navigator_user/search.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

final _url = Platform.environment['API_URL'];
final _tag = 'Flow test ${DateTime.now().millisecondsSinceEpoch}';

void main() {
  late CampusStore admin;
  late CampusStore user;
  String? sectionId;
  final createdNodes = <String>[];

  setUpAll(() {
    admin = CampusStore(ApiRepository(baseUrl: _url ?? ''));
    user = CampusStore(ApiRepository(baseUrl: _url ?? ''));
  });

  tearDownAll(() async {
    if (_url == null) return;
    // Deleting the section also deletes its locations.
    if (sectionId != null) {
      await admin.run((repo) => repo.deleteSection(sectionId!));
    }
    for (final id in createdNodes) {
      await admin.run((repo) => repo.deleteNode(id));
    }
  });

  test(
    'admin creates a section, location and route; user finds and navigates',
    () async {
      await admin.load();
      expect(admin.loadError, isNull, reason: 'Admin could not load data');
      final start = startNode(admin.network);
      expect(start, isNotNull, reason: 'No start waypoint in the database');
      final sectionsBefore = admin.sections.length;

      // 1. Admin: create a section.
      expect(
        await admin.run(
          (repo) => repo.addSection(
            Section(
              id: '',
              name: _tag,
              color: '#11786C',
              icon: 'place',
              sortOrder: 99,
            ),
          ),
        ),
        isNull,
      );
      expect(admin.sections, hasLength(sectionsBefore + 1));
      sectionId = admin.sections.firstWhere((s) => s.name == _tag).id;

      // 2. Admin: draw a route from the start waypoint to a new one.
      final end = LatLng(
        start!.position.latitude + 0.0004,
        start.position.longitude + 0.0004,
      );
      expect(
        await admin.run((repo) async {
          final mid = await repo.addNode(
            PathNode(
              id: '',
              position: LatLng(
                start.position.latitude + 0.0004,
                start.position.longitude,
              ),
            ),
          );
          final last = await repo.addNode(PathNode(id: '', position: end));
          createdNodes.addAll([mid, last]);
          await repo.addEdge(start.id, mid);
          await repo.addEdge(mid, last);
        }),
        isNull,
      );

      // 3. Admin: add a location in the section, linked to the route's end.
      expect(
        await admin.run(
          (repo) => repo.addLocation(
            Location(
              id: '',
              sectionId: sectionId!,
              name: '$_tag Room',
              position: end,
              building: 'Test Block',
              floor: 'Ground floor',
              roomNumber: 'FT-1',
              teacherName: 'Flow Tester',
              indoorSteps: const ['Enter Test Block', 'Room FT-1 on the left'],
              linkedNodeId: createdNodes.last,
            ),
          ),
        ),
        isNull,
      );

      // 4. User: a fresh load sees the admin's work.
      await user.load();
      expect(user.loadError, isNull, reason: 'User could not load data');
      expect(user.section(sectionId!)?.name, _tag);
      final inSection = user.locationsIn(sectionId!);
      expect(inSection, hasLength(1));
      final room = inSection.single;
      expect(room.roomNumber, 'FT-1');
      expect(room.indoorSteps, hasLength(2));

      // 5. User: search by room, teacher and name.
      for (final q in ['FT-1', 'flow tester', '$_tag Room']) {
        expect(
          searchLocations(user.locations, user.sections, q).map((l) => l.id),
          contains(room.id),
          reason: 'Search "$q" missed the room',
        );
      }

      // 6. User: a route from the start waypoint, with written steps.
      final line = navigationLine(
        user.network,
        room,
        fromNodeId: startNode(user.network)!.id,
      );
      expect(line, isNotEmpty, reason: 'No route to the new room');
      expect(line.last, room.position);
      final steps = directionSteps(user.network, line, room);
      expect(steps, contains('Room FT-1 on the left'));
      expect(routeLength(line), greaterThan(50));

      // 7. Admin renames; user sees the new name.
      await admin.run(
        (repo) => repo.renameSection(sectionId!, '$_tag (renamed)'),
      );
      await user.load();
      expect(user.section(sectionId!)?.name, '$_tag (renamed)');

      // 8. Admin deletes the route's end waypoint; the room is unlinked.
      await admin.run((repo) => repo.deleteNode(createdNodes.removeLast()));
      await user.load();
      expect(user.location(room.id)?.linkedNodeId, isNull);
      expect(routeTo(user.network, user.location(room.id)!), isEmpty);
    },
    skip: _url == null ? 'Set API_URL to run against a backend' : false,
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
