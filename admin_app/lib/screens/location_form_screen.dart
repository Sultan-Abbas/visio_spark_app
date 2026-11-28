import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../coordinates.dart';
import '../data/campus_store.dart';
import '../models.dart';
import '../router.dart';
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
    if (picked != null) _coordinates.text = formatCoordinates(picked);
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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_old == null ? 'Add location' : 'Edit location'),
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
            _field(
              _coordinates,
              'Coordinates *',
              hint: '33.744049, 72.786442',
              validator: (v) => parseCoordinates(v ?? '') == null
                  ? 'Paste "latitude, longitude" or pick on the map'
                  : null,
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OutlinedButton.icon(
                onPressed: _pickOnMap,
                icon: const Icon(Icons.map_outlined),
                label: const Text('Pick on map'),
              ),
            ),
            _field(_steps, 'Indoor steps (one per line)', lines: 3),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: const Text('Save location'),
            ),
          ],
        ),
      ),
    ),
  );
}
