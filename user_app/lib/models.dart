import 'package:latlong2/latlong.dart';

/// Centre of COMSATS University Islamabad, Wah Campus.
const campusCenter = LatLng(33.744049, 72.786442);

/// Section names suggested by the competition brief.
const suggestedSections = [
  'Lecture Rooms',
  'Examination Halls',
  "Teachers' Offices",
  'Labs',
  'Facilities',
];

class Section {
  const Section({
    required this.id,
    required this.name,
    required this.color,
    required this.icon,
    required this.sortOrder,
  });

  final String id;
  final String name;

  /// Hex colour such as `#1E88E5`.
  final String color;
  final String icon;
  final int sortOrder;

  Section copyWith({String? id, String? name}) => Section(
    id: id ?? this.id,
    name: name ?? this.name,
    color: color,
    icon: icon,
    sortOrder: sortOrder,
  );
}

class Location {
  const Location({
    required this.id,
    required this.sectionId,
    required this.name,
    required this.position,
    this.building = '',
    this.floor = '',
    this.roomNumber = '',
    this.teacherName = '',
    this.description = '',
    this.indoorSteps = const [],
    this.linkedNodeId,
  });

  final String id;
  final String sectionId;
  final String name;
  final LatLng position;
  final String building;
  final String floor;
  final String roomNumber;
  final String teacherName;
  final String description;
  final List<String> indoorSteps;

  /// Waypoint where this location's route ends. Null until a route is linked.
  final String? linkedNodeId;

  Location copyWith({String? id}) => _copy(id ?? this.id, linkedNodeId);

  Location withLinkedNode(String? nodeId) => _copy(id, nodeId);

  Location _copy(String newId, String? nodeId) => Location(
    id: newId,
    sectionId: sectionId,
    name: name,
    position: position,
    building: building,
    floor: floor,
    roomNumber: roomNumber,
    teacherName: teacherName,
    description: description,
    indoorSteps: indoorSteps,
    linkedNodeId: nodeId,
  );
}

class PathNode {
  const PathNode({required this.id, required this.position, this.label = ''});

  final String id;
  final LatLng position;
  final String label;
}

/// A two-way walkway between two waypoints.
class PathEdge {
  const PathEdge({
    required this.id,
    required this.fromNodeId,
    required this.toNodeId,
  });

  final String id;
  final String fromNodeId;
  final String toNodeId;

  bool connects(String a, String b) =>
      (fromNodeId == a && toNodeId == b) || (fromNodeId == b && toNodeId == a);
}

class PathNetwork {
  const PathNetwork({this.nodes = const [], this.edges = const []});

  final List<PathNode> nodes;
  final List<PathEdge> edges;

  PathNode? node(String? id) {
    for (final n in nodes) {
      if (n.id == id) return n;
    }
    return null;
  }
}
