import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Places the visitor bookmarked, kept on the device between visits.
class SavedPlaces extends ChangeNotifier {
  SavedPlaces() {
    _load();
  }

  static const _key = 'saved_location_ids';

  final _ids = <String>[];

  /// Newest first.
  List<String> get ids => List.unmodifiable(_ids);

  bool contains(String locationId) => _ids.contains(locationId);

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _ids
        ..clear()
        ..addAll(prefs.getStringList(_key) ?? const []);
      notifyListeners();
    } catch (e) {
      debugPrint('Could not load saved places: $e');
    }
  }

  /// Saves the place, or removes it if already saved. Returns true if saved.
  bool toggle(String locationId) {
    final saved = !_ids.remove(locationId);
    if (saved) _ids.insert(0, locationId);
    notifyListeners();
    SharedPreferences.getInstance()
        .then((prefs) => prefs.setStringList(_key, _ids))
        .catchError((Object e) {
          debugPrint('Could not store saved places: $e');
          return false;
        });
    return saved;
  }
}
