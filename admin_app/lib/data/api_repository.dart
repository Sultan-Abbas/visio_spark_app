import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../models.dart';
import 'campus_repository.dart';

/// Backend address. Override with
/// `--dart-define=API_URL=https://your-service.onrender.com`.
/// From an Android emulator, use `http://10.0.2.2:8000` for this computer.
const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://localhost:8000',
);

/// A failed backend call, kept for the debug log.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => 'ApiException: $message';
}

/// Talks to the FastAPI backend (see backend/README.md).
class ApiRepository implements CampusRepository {
  ApiRepository({
    String baseUrl = apiUrl,
    http.Client? client,
    this.token,
    this.onUnauthorized,
  }) : _base = Uri.parse(baseUrl.endsWith('/') ? baseUrl : '$baseUrl/'),
       _client = client ?? http.Client();

  final Uri _base;
  final http.Client _client;

  /// The signed-in admin's token, sent as `Authorization: Bearer ...`.
  final String? Function()? token;

  /// Called when the backend rejects the token (HTTP 401).
  final void Function()? onUnauthorized;

  /// Render's free plan can take a while to wake up.
  static const _timeout = Duration(seconds: 60);

  // ---- HTTP ---------------------------------------------------------------

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, Object?>? body,
  }) async {
    final request = http.Request(method, _base.resolve(path))
      ..headers['Accept'] = 'application/json';
    if (token?.call() case final t?) {
      request.headers['Authorization'] = 'Bearer $t';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _client.send(request).timeout(_timeout),
      );
    } catch (e) {
      throw ApiException('$method $path failed: $e');
    }
    if (response.statusCode == 401) onUnauthorized?.call();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        '$method $path returned ${response.statusCode}: ${response.body}',
      );
    }
    if (response.body.isEmpty) return null;
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<List<Map<String, Object?>>> _list(String path) async => [
    for (final item in await _send('GET', path) as List)
      item as Map<String, Object?>,
  ];

  // ---- JSON <-> models ----------------------------------------------------

  static String _str(Object? v) => v?.toString() ?? '';

  static double _num(Object? v) =>
      v is num ? v.toDouble() : double.parse(v.toString());

  static Section _section(Map<String, Object?> j) => Section(
    id: _str(j['id']),
    name: _str(j['name']),
    color: _str(j['color']),
    icon: _str(j['icon']),
    sortOrder: (j['sort_order'] as num?)?.toInt() ?? 0,
  );

  static Map<String, Object?> _sectionJson(Section s) => {
    'name': s.name,
    'color': s.color,
    'icon': s.icon,
    'sort_order': s.sortOrder,
  };

  static Location _location(Map<String, Object?> j) => Location(
    id: _str(j['id']),
    sectionId: _str(j['section_id']),
    name: _str(j['name']),
    position: LatLng(_num(j['lat']), _num(j['lng'])),
    building: _str(j['building']),
    floor: _str(j['floor']),
    roomNumber: _str(j['room_number']),
    teacherName: _str(j['teacher_name']),
    description: _str(j['description']),
    indoorSteps: [for (final s in (j['indoor_steps'] as List?) ?? []) '$s'],
    linkedNodeId: j['linked_node_id'] == null
        ? null
        : _str(j['linked_node_id']),
  );

  static Map<String, Object?> _locationJson(Location l) => {
    'section_id': l.sectionId,
    'name': l.name,
    'building': l.building,
    'floor': l.floor,
    'room_number': l.roomNumber,
    'teacher_name': l.teacherName,
    'description': l.description,
    'lat': l.position.latitude,
    'lng': l.position.longitude,
    'indoor_steps': l.indoorSteps,
    'linked_node_id': l.linkedNodeId,
  };

  static PathNode _node(Map<String, Object?> j) => PathNode(
    id: _str(j['id']),
    position: LatLng(_num(j['lat']), _num(j['lng'])),
    label: _str(j['label']),
  );

  static Map<String, Object?> _nodeJson(PathNode n) => {
    'lat': n.position.latitude,
    'lng': n.position.longitude,
    'label': n.label,
  };

  static String _id(String id) => Uri.encodeComponent(id);

  // ---- Sections -----------------------------------------------------------

  @override
  Future<List<Section>> getSections() async => [
    for (final j in await _list('sections')) _section(j),
  ];

  @override
  Future<void> addSection(Section section) =>
      _send('POST', 'sections', body: _sectionJson(section));

  /// The backend replaces every field, so send the others unchanged.
  @override
  Future<void> renameSection(String id, String name) async {
    final current = (await getSections()).firstWhere(
      (s) => s.id == id,
      orElse: () => throw ApiException('Section $id not found'),
    );
    await _send(
      'PUT',
      'sections/${_id(id)}',
      body: _sectionJson(current.copyWith(name: name)),
    );
  }

  @override
  Future<void> deleteSection(String id) =>
      _send('DELETE', 'sections/${_id(id)}');

  // ---- Locations ----------------------------------------------------------

  @override
  Future<List<Location>> getLocations() async => [
    for (final j in await _list('locations')) _location(j),
  ];

  @override
  Future<void> addLocation(Location location) =>
      _send('POST', 'locations', body: _locationJson(location));

  @override
  Future<void> updateLocation(Location location) => _send(
    'PUT',
    'locations/${_id(location.id)}',
    body: _locationJson(location),
  );

  @override
  Future<void> deleteLocation(String id) =>
      _send('DELETE', 'locations/${_id(id)}');

  // ---- Path network -------------------------------------------------------

  @override
  Future<PathNetwork> getPathNetwork() async {
    final j = await _send('GET', 'path-network') as Map<String, Object?>;
    return PathNetwork(
      nodes: [
        for (final n in j['nodes'] as List) _node(n as Map<String, Object?>),
      ],
      edges: [
        for (final e in (j['edges'] as List).cast<Map<String, Object?>>())
          PathEdge(
            id: _str(e['id']),
            fromNodeId: _str(e['from_node_id']),
            toNodeId: _str(e['to_node_id']),
          ),
      ],
    );
  }

  @override
  Future<String> addNode(PathNode node) async {
    final j = await _send('POST', 'path-nodes', body: _nodeJson(node));
    return _str((j as Map<String, Object?>)['id']);
  }

  @override
  Future<void> updateNode(PathNode node) =>
      _send('PUT', 'path-nodes/${_id(node.id)}', body: _nodeJson(node));

  @override
  Future<void> deleteNode(String id) =>
      _send('DELETE', 'path-nodes/${_id(id)}');

  @override
  Future<void> addEdge(String fromNodeId, String toNodeId) async {
    if (fromNodeId == toNodeId) return;
    await _send(
      'POST',
      'path-edges',
      body: {'from_node_id': fromNodeId, 'to_node_id': toNodeId},
    );
  }
}
