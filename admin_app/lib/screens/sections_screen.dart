import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/campus_store.dart';
import '../models.dart';
import '../router.dart';
import '../theme.dart';
import '../theme_controller.dart';
import '../widgets/common.dart';
import 'section_dialog.dart';

/// Asks for a name and creates a section. Used here and on the Dashboard.
Future<void> createSection(BuildContext context) async {
  final store = context.read<CampusStore>();
  final name = await showSectionDialog(context, existing: store.sections);
  if (name == null) return;
  final order = store.sections.isEmpty ? 1 : store.sections.last.sortOrder + 1;
  final style = sectionStyle(name, order);
  final error = await store.run(
    (repo) => repo.addSection(
      Section(
        id: '',
        name: name,
        color: style.color,
        icon: style.icon,
        sortOrder: order,
      ),
    ),
  );
  if (context.mounted) showMessage(context, error ?? '"$name" created');
}

class SectionsScreen extends StatelessWidget {
  const SectionsScreen({super.key});

  Future<void> _rename(BuildContext context, Section section) async {
    final store = context.read<CampusStore>();
    final name = await showSectionDialog(
      context,
      existing: store.sections,
      editing: section,
    );
    if (name == null || name == section.name) return;
    final error = await store.run(
      (repo) => repo.renameSection(section.id, name),
    );
    if (context.mounted) showMessage(context, error ?? 'Section renamed');
  }

  Future<void> _delete(BuildContext context, Section section) async {
    final store = context.read<CampusStore>();
    final count = store.locationsIn(section.id).length;
    final confirmed = await confirmDelete(
      context,
      title: 'Delete "${section.name}"?',
      message: switch (count) {
        0 => 'This section has no locations.',
        1 => 'Its location and route will be removed.',
        _ => 'Its $count locations and routes will be removed.',
      },
    );
    if (!confirmed) return;
    final error = await store.run((repo) => repo.deleteSection(section.id));
    if (context.mounted) showMessage(context, error ?? 'Section deleted');
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CampusStore>();
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sections'),
        actions: const [ThemeToggleButton(), AdminAvatar()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-section',
        onPressed: () => createSection(context),
        icon: const Icon(Icons.add),
        label: const Text('Section'),
      ),
      body: store.sections.isEmpty
          ? const EmptyState(
              icon: Icons.category_outlined,
              message: 'No sections yet. Create your first section.',
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              itemCount: store.sections.length,
              itemBuilder: (context, i) {
                final section = store.sections[i];
                final count = store.locationsIn(section.id).length;
                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () =>
                        context.go(AppRoutes.locations(sectionId: section.id)),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
                      child: Row(
                        children: [
                          SectionBadge(section: section, size: 42),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  section.name,
                                  style: text.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '$count location${count == 1 ? '' : 's'}',
                                  style: text.bodySmall?.copyWith(
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => _rename(context, section),
                            child: const Text('Rename'),
                          ),
                          IconButton(
                            tooltip: 'Delete section',
                            icon: const Icon(Icons.delete_outline),
                            color: AppColors.muted,
                            onPressed: () => _delete(context, section),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
