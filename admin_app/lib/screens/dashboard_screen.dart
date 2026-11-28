import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/campus_store.dart';
import '../models.dart';
import '../router.dart';
import '../routing.dart';
import '../theme.dart';
import '../theme_controller.dart';
import '../widgets/common.dart';
import 'sections_screen.dart';

/// The admin's start page: totals, quick actions and locations whose route
/// still needs work.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  void _addLocation(BuildContext context, CampusStore store) {
    if (store.sections.isEmpty) {
      showMessage(context, 'Create a section first.');
      return;
    }
    context.push(AppRoutes.newLocation());
  }

  void _recordRoute(BuildContext context, List<Location> needRoute) {
    if (needRoute.isNotEmpty) {
      context.push(AppRoutes.routeEditor(needRoute.first.id));
    } else {
      context.go(AppRoutes.routes);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CampusStore>();
    final text = Theme.of(context).textTheme;
    final needRoute = [
      for (final l in store.locations)
        if (routeTo(store.network, l).isEmpty) l,
    ];
    final routed = store.locations.length - needRoute.length;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: store.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Admin',
                          style: text.bodySmall?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                        Text(
                          'Dashboard',
                          style: text.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Set up COMSATS Wah\'s sections, places and walking '
                          'routes. Changes appear in the visitor app right away.',
                          style: text.bodySmall?.copyWith(
                            color: AppColors.muted,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const ThemeToggleButton(),
                  const AdminAvatar(),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      value: '${store.sections.length}',
                      label: 'Sections',
                      onTap: () => context.go(AppRoutes.sections),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      value: '${store.locations.length}',
                      label: 'Locations',
                      onTap: () => context.go(AppRoutes.locations()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _RoutesCard(
                routed: routed,
                total: store.locations.length,
                onTap: () => context.go(AppRoutes.routes),
              ),
              const SizedBox(height: 22),
              const _Heading('QUICK ACTIONS'),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _QuickAction(
                      label: '+ Section',
                      onTap: () => createSection(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickAction(
                      label: '+ Location',
                      onTap: () => _addLocation(context, store),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickAction(
                      label: 'Record route',
                      onTap: () => _recordRoute(context, needRoute),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const _Heading('NEEDS ATTENTION'),
              const SizedBox(height: 10),
              if (needRoute.isEmpty)
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.check_circle,
                      color: AppColors.primary,
                    ),
                    title: Text(
                      store.locations.isEmpty
                          ? 'No locations yet'
                          : 'Every location has a route',
                    ),
                  ),
                )
              else
                for (final location in needRoute)
                  _AttentionRow(
                    location: location,
                    reason: location.linkedNodeId == null
                        ? 'No route yet'
                        : 'Route not connected to the start',
                    onFix: () =>
                        context.push(AppRoutes.routeEditor(location.id)),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.labelMedium?.copyWith(
      color: AppColors.muted,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.8,
    ),
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label, this.onTap});

  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: text.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: text.bodySmall?.copyWith(color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoutesCard extends StatelessWidget {
  const _RoutesCard({required this.routed, required this.total, this.onTap});

  final int routed;
  final int total;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Routes recorded',
                style: text.bodySmall?.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    '$routed / $total',
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: total == 0 ? 0 : routed / total,
                        minHeight: 8,
                        backgroundColor: AppColors.mintTint,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onTap,
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 56),
      padding: const EdgeInsets.symmetric(horizontal: 8),
    ),
    child: Text(label, textAlign: TextAlign.center),
  );
}

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({
    required this.location,
    required this.reason,
    required this.onFix,
  });

  final Location location;
  final String reason;
  final VoidCallback onFix;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.dangerTint,
          borderRadius: BorderRadius.circular(11),
        ),
        child: const Center(
          child: Text(
            '!',
            style: TextStyle(
              color: AppColors.danger,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
        ),
      ),
      title: Text(location.name),
      subtitle: Text(reason),
      trailing: TextButton(onPressed: onFix, child: const Text('Fix')),
    ),
  );
}
