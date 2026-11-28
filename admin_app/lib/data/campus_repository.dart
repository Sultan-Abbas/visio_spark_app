import '../models.dart';

/// Everything the app needs from storage.
///
/// The backend integration implements this class; screens never change.
/// Pass an empty `id` to the `add` methods; the repository assigns it.
abstract class CampusRepository {
  Future<List<Section>> getSections();
  Future<void> addSection(Section section);
  Future<void> renameSection(String id, String name);

  /// Also deletes the section's locations.
  Future<void> deleteSection(String id);

  Future<List<Location>> getLocations();
  Future<void> addLocation(Location location);
  Future<void> updateLocation(Location location);
  Future<void> deleteLocation(String id);

  Future<PathNetwork> getPathNetwork();

  /// Returns the new waypoint's id.
  Future<String> addNode(PathNode node);
  Future<void> updateNode(PathNode node);

  /// Also deletes connected walkways and unlinks locations ending here.
  Future<void> deleteNode(String id);

  /// Ignores a pair that is already connected.
  Future<void> addEdge(String fromNodeId, String toNodeId);
}
