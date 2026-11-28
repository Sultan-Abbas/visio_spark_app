import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../coordinates.dart';
import '../data/campus_store.dart';
import '../models.dart';
import '../router.dart';
import '../theme.dart';
import '../widgets/campus_map.dart';
import '../widgets/common.dart';

/// Adds a location, or edits the one with [locationId] when given.
class LocationFormScreen extends StatefulWidget {
  const LocationFormScreen({super.key, this.locationId, this.sectionId});

  final String? locationId;

  /// Section preselected for a new location.
  final String? sectionId;

  @override
  State<LocationFormScreen> createState() => _LocationFormScreenState();
}

class _LocationFormScreenState extends State<LocationFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _old = context.read<CampusStore>().location(
    widget.locationId ?? '',
  );
  late String? _sectionId = _old?.sectionId ?? widget.sectionId;
  late final _name = TextEditingController(text: _old?.name);
  late final _building = TextEditingController(text: _old?.building);
  late final _floor = TextEditingController(
    text: _old?.floor ?? 'Ground floor',
  );
  late final _room = TextEditingController(text: _old?.roomNumber);
  late final _teacher = TextEditingController(text: _old?.teacherName);
  late final _description = TextEditingController(text: _old?.description);
  late final _coordinates = TextEditingController(
    text: _old == null ? '' : formatCoordinates(_old.position),
  );
  late final _steps = TextEditingController(text: _old?.indoorSteps.join('\n'));
  bool _saving = false;
  final _map = MapController();

  @override
  void dispose() {
    for (final c in [
      _name,
      _building,
      _floor,
      _room,
      _teacher,
      _description,
      _coordinates,
      _steps,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickOnMap() async {
    final picked = await context.push<LatLng>(
      AppRoutes.pickOnMap,
      extra: parseCoordinates(_coordinates.text),
    );
    if (picked == null) return;
    setState(() => _coordinates.text = formatCoordinates(picked));
    _map.move(picked, _map.camera.zoom);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) {
      showMessage(context, 'Check the highlighted fields.');
      return;
    }
    setState(() => _saving = true);
    final location = Location(
      id: _old?.id ?? '',
      sectionId: _sectionId!,
      name: _name.text.trim(),
      position: parseCoordinates(_coordinates.text)!,
      building: _building.text.trim(),
      floor: _floor.text.trim(),
      roomNumber: _room.text.trim(),
      teacherName: _teacher.text.trim(),
      description: _description.text.trim(),
      indoorSteps: [
        for (final line in _steps.text.split('\n'))
          if (line.trim().isNotEmpty) line.trim(),
      ],
      linkedNodeId: _old?.linkedNodeId,
    );
    final error = await context.read<CampusStore>().run(
      (repo) => _old == null
          ? repo.addLocation(location)
          : repo.updateLocation(location),
    );
    if (!mounted) return;
    showMessage(context, error ?? '"${location.name}" saved');
    if (error == null) {
      context.pop();
    } else {
      setState(() => _saving = false);
    }
  }

  String? _required(String? v) =>
      v == null || v.trim().isEmpty ? 'Required' : null;

  Widget _field(
    TextEditingController controller,
    String label, {
    String? hint,
    String? Function(String?)? validator,
    int lines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      validator: validator,
      minLines: lines,
      maxLines: lines == 1 ? 1 : lines + 3,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: lines > 1,
      ),
    ),
  );

  /// Small map: tap to drop or move the pin; opens full screen on request.
  Widget _mapPreview() {
    final pin = parseCoordinates(_coordinates.text);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 190,
              child: CampusMap(
                controller: _map,
                center: pin ?? campusCenter,
                onTap: (point) => setState(
                  () => _coordinates.text = formatCoordinates(point),
                ),
                layers: [
                  if (pin != null)
                    MarkerLayer(
                      markers: [
                        pinMarker(pin, AppColors.destination, Icons.place),
                      ],
                    ),
                ],
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  pin == null
                      ? 'Tap the map to drop the pin'
                      : '${formatCoordinates(pin)} · Tap map to move pin',
                  style: text.bodySmall?.copyWith(color: AppColors.muted),
                ),
              ),
              TextButton.icon(
                onPressed: _pickOnMap,
                icon: const Icon(Icons.open_in_full, size: 18),
                label: const Text('Full screen'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_old == null ? 'Add location' : 'Edit location'),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving…' : 'Save location'),
        ),
      ),
    ),
    body: Form(
      key: _form,
      // A Column keeps every field mounted, so validation covers all.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(_name, 'Name *', validator: _required),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DropdownButtonFormField<String>(
                initialValue: _sectionId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Section *'),
                items: [
                  for (final s in context.watch<CampusStore>().sections)
                    DropdownMenuItem(value: s.id, child: Text(s.name)),
                ],
                onChanged: (v) => _sectionId = v,
                validator: (v) => v == null ? 'Choose a section' : null,
              ),
            ),
            _field(_building, 'Building *', validator: _required),
            _field(_floor, 'Floor *', validator: _required),
            _field(
              _room,
              'Room number',
              validator: (v) =>
                  (v ?? '').trim().isEmpty && _description.text.trim().isEmpty
                  ? 'Enter a room number or a description'
                  : null,
            ),
            _field(_description, 'Description', lines: 2),
            _field(_teacher, 'Teacher name (for offices)'),
            _mapPreview(),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextFormField(
                controller: _coordinates,
                decoration: const InputDecoration(
                  labelText: 'Coordinates *',
                  hintText: '33.744049, 72.786442',
                  helperText: 'Or paste "latitude, longitude" from Google Maps',
                ),
                validator: (v) => parseCoordinates(v ?? '') == null
                    ? 'Tap the map, or paste "latitude, longitude"'
                    : null,
                onChanged: (v) {
                  final point = parseCoordinates(v);
                  setState(() {});
                  if (point != null) _map.move(point, _map.camera.zoom);
                },
              ),
            ),
            _field(_steps, 'Indoor steps (one per line)', lines: 3),
          ],
        ),
      ),
    ),
  );
}
