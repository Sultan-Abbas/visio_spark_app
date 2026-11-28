import 'package:flutter/material.dart';

import '../models.dart';

const _custom = 'Custom name…';

/// Asks for a section name. When creating, the suggested names are offered in
/// a dropdown. Returns null if cancelled.
Future<String?> showSectionDialog(
  BuildContext context, {
  required List<Section> existing,
  Section? editing,
}) => showDialog<String>(
  context: context,
  builder: (_) => _SectionDialog(existing: existing, editing: editing),
);

class _SectionDialog extends StatefulWidget {
  const _SectionDialog({required this.existing, this.editing});

  final List<Section> existing;
  final Section? editing;

  @override
  State<_SectionDialog> createState() => _SectionDialogState();
}

class _SectionDialogState extends State<_SectionDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.editing?.name);
  late final List<String> _suggestions = [
    for (final s in suggestedSections)
      if (!_isTaken(s)) s,
  ];
  late String _choice = widget.editing == null && _suggestions.isNotEmpty
      ? _suggestions.first
      : _custom;

  bool _isTaken(String name) => widget.existing.any(
    (s) =>
        s.id != widget.editing?.id &&
        s.name.toLowerCase() == name.trim().toLowerCase(),
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, _choice == _custom ? _name.text.trim() : _choice);
  }

  @override
  Widget build(BuildContext context) {
    final creating = widget.editing == null;
    return AlertDialog(
      title: Text(creating ? 'New section' : 'Rename section'),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (creating && _suggestions.isNotEmpty) ...[
              DropdownButtonFormField<String>(
                initialValue: _choice,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Section type'),
                items: [
                  for (final s in [..._suggestions, _custom])
                    DropdownMenuItem(value: s, child: Text(s)),
                ],
                onChanged: (v) => setState(() => _choice = v!),
              ),
              const SizedBox(height: 12),
            ],
            if (_choice == _custom)
              TextFormField(
                controller: _name,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Section name'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Enter a name';
                  if (_isTaken(v)) return 'This section already exists';
                  return null;
                },
                onFieldSubmitted: (_) => _submit(),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(creating ? 'Create' : 'Save'),
        ),
      ],
    );
  }
}
