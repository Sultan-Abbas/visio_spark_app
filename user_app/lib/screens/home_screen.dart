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
