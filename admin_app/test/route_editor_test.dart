import 'package:campus_navigator_admin/auth/auth_controller.dart';
import 'package:campus_navigator_admin/data/campus_repository.dart';
import 'package:campus_navigator_admin/data/campus_store.dart';
import 'package:campus_navigator_admin/main.dart';
import 'package:campus_navigator_admin/models.dart';
import 'package:campus_navigator_admin/theme_controller.dart';
import 'package:campus_navigator_admin/widgets/campus_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

/// The live Fly data on 2026-11-28, including a route (waypoints 12-13-14)
/// that does not connect to the Main Gate.
class _LiveData implements CampusRepository {
  @override
  Future<List<Section>> getSections() async => [
    for (final (id, name) in [
      ('1', 'Lecture Rooms'),
      ('2', 'Labs'),
      ('3', "Teachers' Offices"),
      ('7', 'Facilities'),
      ('8', 'Examination Halls'),
      ('12', 'Test'),
    ])
      Section(
        id: id,
        name: name,
        color: '#1E88E5',
        icon: 'place',
        sortOrder: 0,
      ),
  ];

  @override
  Future<List<Location>> getLocations() async => [
    const Location(
      id: '13',
      sectionId: '12',
      name: 'Osbskdnd',
      position: LatLng(33.744347, 72.786548),
      indoorSteps: ['x'],
      linkedNodeId: '12',
    ),
    const Location(
      id: '11',
      sectionId: '7',
      name: 'Sultan',
      position: LatLng(33.744298, 72.786413),
      linkedNodeId: '1',
    ),
  ];

  @override
  Future<PathNetwork> getPathNetwork() async {
    final base = _base;
    return PathNetwork(
      nodes: base.nodes,
      edges: [...base.edges, ..._extraEdges],
    );
  }

  static const _base = PathNetwork(
    nodes: [
      PathNode(id: '1', position: LatLng(33.7431, 72.7856), label: 'Main Gate'),
      PathNode(id: '2', position: LatLng(33.7436, 72.786)),
      PathNode(id: '3', position: LatLng(33.744049, 72.786442)),
      PathNode(id: '12', position: LatLng(33.744256, 72.786425)),
      PathNode(id: '13', position: LatLng(33.742874, 72.786177)),
      PathNode(id: '14', position: LatLng(33.744082, 72.786026)),
    ],
    edges: [
      PathEdge(id: 'a', fromNodeId: '1', toNodeId: '2'),
      PathEdge(id: 'b', fromNodeId: '2', toNodeId: '3'),
      PathEdge(id: 'c', fromNodeId: '12', toNodeId: '13'),
      PathEdge(id: 'd', fromNodeId: '13', toNodeId: '14'),
    ],
  );

  final _extraEdges = <PathEdge>[];
  int addedNodes = 0;
  int updatedLocations = 0;

  @override
  Future<String> addNode(PathNode node) async => 'new${++addedNodes}';

  @override
  Future<void> updateLocation(Location location) async => updatedLocations++;

  @override
  Future<void> addEdge(String fromNodeId, String toNodeId) async =>
      _extraEdges.add(
        PathEdge(
          id: 'x${_extraEdges.length}',
          fromNodeId: fromNodeId,
          toNodeId: toNodeId,
        ),
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('Fix opens the route editor with the live data', (tester) async {
    CampusMap.loadTiles = false;
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    // Only the map credit overflows, and only in the test font.
    final errors = <FlutterErrorDetails>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (d) {
      if (!d.toString().contains('overflowed')) errors.add(d);
    };
    addTearDown(() => FlutterError.onError = previous);

    final store = CampusStore(_LiveData());
    await store.load();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: store),
          ChangeNotifierProvider(create: (_) => ThemeController()),
          ChangeNotifierProvider(create: (_) => AuthController.offline()),
        ],
        child: const AdminApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Osbskdnd'), findsOneWidget);
    await tester.ensureVisible(find.text('Fix').first);
    await tester.tap(find.text('Fix').first);
    await tester.pumpAndSettle();

    expect(errors.map((e) => e.exceptionAsString()).toList(), isEmpty);
    expect(find.text('Route to Osbskdnd'), findsOneWidget);
    expect(find.text('Save route'), findsOneWidget);

    // The route ends on waypoints 12-13-14, which don't reach the Main Gate.
    final connect = find.textContaining('Connect to Main Gate');
    expect(connect, findsOneWidget);
    await tester.tap(connect);
    await tester.pumpAndSettle();
    expect(connect, findsNothing);
    expect(find.textContaining('m from the start'), findsOneWidget);
  });

  testWidgets('tapping the map adds points and Save route stores them', (
    tester,
  ) async {
    CampusMap.loadTiles = false;
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final previous = FlutterError.onError;
    FlutterError.onError = (d) {
      if (!d.toString().contains('overflowed')) previous?.call(d);
    };
    addTearDown(() => FlutterError.onError = previous);

    final repo = _LiveData();
    final store = CampusStore(repo);
    await store.load();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: store),
          ChangeNotifierProvider(create: (_) => ThemeController()),
          ChangeNotifierProvider(create: (_) => AuthController.offline()),
        ],
        child: const AdminApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.route_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sultan'));
    await tester.pumpAndSettle();

    // Tap empty map twice, in the open area between the two panels.
    final size = tester.view.physicalSize / tester.view.devicePixelRatio;
    await tester.tapAt(Offset(size.width * 0.3, size.height * 0.40));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tapAt(Offset(size.width * 0.6, size.height * 0.45));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('2 waypoints'), findsOneWidget);

    await tester.tap(find.text('Save route'));
    await tester.pumpAndSettle();
    expect(repo.addedNodes, 2);
    expect(repo.updatedLocations, 1);
  });
}
