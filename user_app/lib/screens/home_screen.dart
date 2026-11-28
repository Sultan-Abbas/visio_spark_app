import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../data/campus_store.dart';
import '../models.dart';
import '../recent_places.dart';
import '../router.dart';
import '../search.dart';
import '../theme.dart';
import '../theme_controller.dart';
import '../widgets/common.dart';
import '../widgets/error_view.dart';
import '../widgets/location_tile.dart';

/// Section tiles and recent places, with a search bar that replaces them
/// with results.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();

  CampusStore get _store => context.read<CampusStore>();
  bool get _searching => _search.text.trim().isNotEmpty;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Builder(
        builder: (context) {
          context.watch<CampusStore>();
          context.watch<RecentPlaces>();
          if (_store.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (_store.loadError != null) {
            return ErrorView(kind: ErrorKind.connection, onAction: _store.load);
          }
          return RefreshIndicator(
            onRefresh: _store.load,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  sliver: SliverList.list(
                    children: [
                      const _Header(),
                      const SizedBox(height: 20),
                      Text(
                        'Find any room in seconds',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Lecture rooms, labs, exam halls and teachers\' '
                        'offices at COMSATS Wah, with walking directions '
                        'from the Main Gate or wherever you are.',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: AppColors.muted, height: 1.4),
                      ),
                      const SizedBox(height: 12),
                      _CampusStats(
                        places: _store.locations.length,
                        sections: _store.sections.length,
                      ),
                      const SizedBox(height: 16),
                      _searchField(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
                if (_searching) ..._results() else ..._browse(),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          );
        },
      ),
    ),
  );

  Widget _searchField() => TextField(
    controller: _search,
    textInputAction: TextInputAction.search,
    onChanged: (_) => setState(() {}),
    decoration: InputDecoration(
      hintText: 'Search rooms, teachers, labs…',
      prefixIcon: const Icon(Icons.search),
      suffixIcon: _search.text.isEmpty
          ? null
          : IconButton(
              tooltip: 'Clear search',
              icon: const Icon(Icons.clear),
              onPressed: () => setState(_search.clear),
            ),
    ),
  );

  List<Widget> _results() {
    final results = searchLocations(
      _store.locations,
      _store.sections,
      _search.text,
    );
    if (results.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: EmptyState(
            icon: Icons.search_off,
            message:
                'No results for "${_search.text.trim()}". '
                'Try a room, teacher or facility name.',
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverList.list(
          children: [
            for (final location in results) LocationTile(location: location),
          ],
        ),
      ),
    ];
  }

  List<Widget> _browse() {
    if (_store.sections.isEmpty) {
      return const [
        SliverToBoxAdapter(
          child: EmptyState(
            icon: Icons.category_outlined,
            message: 'No sections have been added yet.',
          ),
        ),
      ];
    }
    final recent = [
      for (final id in context.read<RecentPlaces>().value) ?_store.location(id),
    ];
    return [
      const SliverPadding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 10),
        sliver: SliverToBoxAdapter(
          child: _SectionHeading(
            title: 'BROWSE BY SECTION',
            hint: 'Tap a section to see its places',
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.1,
          ),
          itemCount: _store.sections.length,
          itemBuilder: (context, i) => _SectionTile(
            section: _store.sections[i],
            count: _store.locationsIn(_store.sections[i].id).length,
            featured: i == 0,
          ),
        ),
      ),
      if (recent.isNotEmpty)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          sliver: SliverList.list(
            children: [
              Text(
                'RECENT',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              for (final location in recent) _RecentRow(location: location),
            ],
          ),
        ),
      const SliverPadding(
        padding: EdgeInsets.fromLTRB(20, 28, 20, 0),
        sliver: SliverToBoxAdapter(child: _HowItWorks()),
      ),
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome to',
                style: text.bodySmall?.copyWith(color: AppColors.muted),
              ),
              Text(
                'COMSATS Wah Campus',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        const ThemeToggleButton(),
        const CircleAvatar(
          radius: 22,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          child: Icon(Icons.explore_rounded),
        ),
      ],
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({
    required this.section,
    required this.count,
    required this.featured,
  });

  final Section section;
  final int count;

  /// The first tile is solid, as in the design.
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final background = featured ? AppColors.primary : sectionTint(section);
    final foreground = featured ? Colors.white : AppColors.ink;
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push(AppRoutes.section(section.id)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: featured
                      ? Colors.white.withValues(alpha: 0.22)
                      : Colors.white.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  sectionIcon(section),
                  size: 18,
                  color: featured ? Colors.white : sectionColor(section),
                ),
              ),
              const Spacer(),
              Text(
                section.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.titleMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$count place${count == 1 ? '' : 's'}',
                style: text.bodySmall?.copyWith(
                  color: featured ? Colors.white70 : AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentRow extends StatelessWidget {
  const _RecentRow({required this.location});

  final Location location;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push(AppRoutes.location(location.id)),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              location.name,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          Text(
            'Go →',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    ),
  );
}

/// "12 places · 4 sections · Directions from Main Gate" chips.
class _CampusStats extends StatelessWidget {
  const _CampusStats({required this.places, required this.sections});

  final int places;
  final int sections;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      _Chip(
        icon: Icons.place_rounded,
        label: '$places place${places == 1 ? '' : 's'}',
      ),
      _Chip(
        icon: Icons.category_rounded,
        label: '$sections section${sections == 1 ? '' : 's'}',
      ),
      const _Chip(icon: Icons.directions_walk_rounded, label: 'Walking routes'),
    ],
  );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.mintTint,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.accent),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.hint});

  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: text.labelMedium?.copyWith(
            color: AppColors.muted,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
        if (hint != null)
          Text(hint!, style: text.bodySmall?.copyWith(color: AppColors.muted)),
      ],
    );
  }
}

/// Three steps that explain the app to a first-time visitor.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const steps = [
      (
        Icons.grid_view_rounded,
        'Pick a section',
        'or search for a room, lab or teacher',
      ),
      (
        Icons.info_outline_rounded,
        'Open a place',
        'to see its building, floor and room',
      ),
      (
        Icons.navigation_rounded,
        'Start navigation',
        'and follow the route, then the indoor steps',
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How it works',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          for (final (i, (icon, title, detail)) in steps.indexed)
            Padding(
              padding: EdgeInsets.only(bottom: i == steps.length - 1 ? 0 : 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.mintTint,
                    child: Icon(icon, size: 17, color: AppColors.accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$title ',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          TextSpan(
                            text: detail,
                            style: TextStyle(color: AppColors.muted),
                          ),
                        ],
                      ),
                      style: text.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
