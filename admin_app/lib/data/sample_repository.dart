import 'package:latlong2/latlong.dart';

import '../models.dart';
import 'campus_repository.dart';

/// In-memory data used until the backend is connected. Changes are lost when
/// the app restarts. Sample coordinates are placeholders around the campus
/// centre, not surveyed positions.
class SampleRepository implements CampusRepository {
  SampleRepository() {
    _seed();
  }

  final _sections = <Section>[];
  final _locations = <Location>[];
  final _nodes = <PathNode>[];
  final _edges = <PathEdge>[];
  var _nextId = 1;

  String _newId(String prefix) => '$prefix${_nextId++}';

  @override
  Future<List<Section>> getSections() async =>
      List.of(_sections)..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  @override
  Future<void> addSection(Section section) async {
    _sections.add(section.copyWith(id: _newId('s')));
  }

  @override
  Future<void> renameSection(String id, String name) async {
    final i = _sections.indexWhere((s) => s.id == id);
    _sections[i] = _sections[i].copyWith(name: name);
  }

  @override
  Future<void> deleteSection(String id) async {
    _sections.removeWhere((s) => s.id == id);
    _locations.removeWhere((l) => l.sectionId == id);
  }

  @override
  Future<List<Location>> getLocations() async => List.of(_locations);

  @override
  Future<void> addLocation(Location location) async {
    _locations.add(location.copyWith(id: _newId('l')));
  }

  @override
  Future<void> updateLocation(Location location) async {
    final i = _locations.indexWhere((l) => l.id == location.id);
    _locations[i] = location;
  }

  @override
  Future<void> deleteLocation(String id) async {
    _locations.removeWhere((l) => l.id == id);
  }

  @override
  Future<PathNetwork> getPathNetwork() async =>
      PathNetwork(nodes: List.of(_nodes), edges: List.of(_edges));

  @override
  Future<String> addNode(PathNode node) async {
    final id = _newId('n');
    _nodes.add(PathNode(id: id, position: node.position, label: node.label));
    return id;
  }

  @override
  Future<void> updateNode(PathNode node) async {
    final i = _nodes.indexWhere((n) => n.id == node.id);
    _nodes[i] = node;
  }

  @override
  Future<void> deleteNode(String id) async {
    _nodes.removeWhere((n) => n.id == id);
    _edges.removeWhere((e) => e.fromNodeId == id || e.toNodeId == id);
    for (var i = 0; i < _locations.length; i++) {
      if (_locations[i].linkedNodeId == id) {
        _locations[i] = _locations[i].withLinkedNode(null);
      }
    }
  }

  @override
  Future<void> addEdge(String fromNodeId, String toNodeId) async {
    if (fromNodeId == toNodeId) return;
    if (_edges.any((e) => e.connects(fromNodeId, toNodeId))) return;
    _edges.add(
      PathEdge(id: _newId('e'), fromNodeId: fromNodeId, toNodeId: toNodeId),
    );
  }

  void _seed() {
    _sections.addAll(const [
      Section(
        id: 'lecture',
        name: 'Lecture Rooms',
        color: '#1E88E5',
        icon: 'school',
        sortOrder: 1,
      ),
      Section(
        id: 'labs',
        name: 'Labs',
        color: '#2E7D32',
        icon: 'science',
        sortOrder: 2,
      ),
      Section(
        id: 'offices',
        name: "Teachers' Offices",
        color: '#EF6C00',
        icon: 'person',
        sortOrder: 3,
      ),
    ]);

    _nodes.addAll(const [
      PathNode(
        id: 'gate',
        position: LatLng(33.743300, 72.786750),
        label: 'Main Gate',
      ),
      PathNode(id: 'junction', position: LatLng(33.743650, 72.786700)),
      PathNode(id: 'corner', position: LatLng(33.743670, 72.786420)),
      PathNode(id: 'central', position: LatLng(33.744050, 72.786380)),
      PathNode(id: 'north', position: LatLng(33.744420, 72.786360)),
    ]);

    var edge = 0;
    for (final (a, b) in const [
      ('gate', 'junction'),
      ('junction', 'corner'),
      ('corner', 'central'),
      ('central', 'north'),
    ]) {
      _edges.add(PathEdge(id: 'edge${edge++}', fromNodeId: a, toNodeId: b));
    }

    void add(
      String id,
      String section,
      String name,
      String room,
      LatLng at,
      String node, {
      String teacher = '',
    }) {
      _locations.add(
        Location(
          id: id,
          sectionId: section,
          name: name,
          position: at,
          building: 'Academic Block',
          floor: 'Ground floor',
          roomNumber: room,
          teacherName: teacher,
          description: 'Sample location. Edit with real details.',
          indoorSteps: ['Enter the Academic Block', 'Follow signs to $room'],
          linkedNodeId: node,
        ),
      );
    }

    add(
      'lr1',
      'lecture',
      'Lecture Room 1',
      'G-01',
      const LatLng(33.744070, 72.786250),
      'central',
    );
    add(
      'lr2',
      'lecture',
      'Lecture Room 2',
      'G-02',
      const LatLng(33.744450, 72.786240),
      'north',
    );
    add(
      'lab1',
      'labs',
      'Computer Lab 1',
      'L-01',
      const LatLng(33.743700, 72.786300),
      'corner',
    );
    add(
      'lab2',
      'labs',
      'Physics Lab',
      'L-02',
      const LatLng(33.744080, 72.786520),
      'central',
    );
    add(
      'of1',
      'offices',
      'Faculty Office 1',
      'F-01',
      const LatLng(33.744430, 72.786480),
      'north',
      teacher: 'Sample Teacher A',
    );
    add(
      'of2',
      'offices',
      'Faculty Office 2',
      'F-02',
      const LatLng(33.743630, 72.786820),
      'junction',
      teacher: 'Sample Teacher B',
    );
  }
}
