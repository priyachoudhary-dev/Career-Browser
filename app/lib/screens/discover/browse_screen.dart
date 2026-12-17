import 'package:flutter/material.dart';

import '../../data/discovery_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/error_view.dart';
import '../../widgets/skeleton.dart';
import 'search_screen.dart';

/// Grid of all career categories with profession counts. Tapping a card
/// drops the user into [SearchScreen] pre-filtered to that category.
class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  late Future<List<({String category, int count})>> _future;

  @override
  void initState() {
    super.initState();
    _future = DiscoveryRepository.instance.categories();
  }

  void _reload() {
    setState(() {
      _future = DiscoveryRepository.instance.categories();
    });
  }

  void _openCategory(String category) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SearchScreen(initialCategory: category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Browse careers'),
      ),
      body: SafeArea(
        child: FutureBuilder<List<({String category, int count})>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const _BrowseLoading();
            }
            if (snapshot.hasError) {
              return ErrorView(
                error: asApiError(snapshot.error!),
                onRetry: _reload,
              );
            }
            final cats = snapshot.data ?? const [];
            if (cats.isEmpty) {
              return Center(
                child: Text(
                  'No categories yet.',
                  style: TextStyle(color: tc.heading.withValues(alpha: 0.8)),
                ),
              );
            }
            return _BrowseGrid(
              categories: cats,
              onTap: _openCategory,
            );
          },
        ),
      ),
    );
  }
}

class _BrowseGrid extends StatelessWidget {
  const _BrowseGrid({required this.categories, required this.onTap});

  final List<({String category, int count})> categories;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final total = categories.fold<int>(0, (sum, c) => sum + c.count);
    final tc = AppTokens.of(context).colors;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Browse by category',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '$total careers across ${categories.length} categories',
                  style: TextStyle(
                    color: tc.heading.withValues(alpha: 0.8),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.95,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final c = categories[i];
                return _CategoryCard(
                  category: c.category,
                  count: c.count,
                  onTap: () => onTap(c.category),
                );
              },
              childCount: categories.length,
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.count,
    required this.onTap,
  });

  final String category;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final radius = tokens.shape.radiusMedium + 4;
    final emoji = _emojiFor(category);
    return Material(
      color: tc.cardSurface,
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 38)),
                  _CountBadge(count: count),
                ],
              ),
              const Spacer(),
              Text(
                category,
                softWrap: true,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: tc.bodyOnPrimary,
                      height: 1.2,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                count == 1 ? '1 career' : '$count careers',
                style: TextStyle(
                  color: tc.bodyOnPrimary.withValues(alpha: 0.6),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});
  final int count;
  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tc.appBackground,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count',
        style: TextStyle(
          color: tc.heading,
          fontWeight: FontWeight.w800,
          fontSize: 12,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

/// 2-column grid of 6 category-card skeletons that matches the live
/// [_BrowseGrid] layout so the swap-in is invisible.
class _BrowseLoading extends StatelessWidget {
  const _BrowseLoading();

  @override
  Widget build(BuildContext context) {
    final radius = AppTokens.of(context).shape.radiusMedium + 4;
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.95,
      ),
      itemCount: 6,
      itemBuilder: (_, _) => Skeleton(
        radius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Heuristic emoji per category — matches whatever the backend's
/// canonical 7-ish categories happen to be. Falls back to a generic icon
/// for unknown categories.
String _emojiFor(String category) {
  final c = category.toLowerCase();
  if (c.contains('health') || c.contains('medic')) return '🩺';
  if (c.contains('engineering') || c.contains('tech') || c.contains('technology')) return '💻';
  if (c.contains('science')) return '🔬';
  if (c.contains('creative') || c.contains('media') || c.contains('art') || c.contains('design')) return '🎨';
  if (c.contains('business') || c.contains('finance') || c.contains('commerce')) return '💼';
  if (c.contains('public service') || c.contains('law') || c.contains('government') || c.contains('civil')) return '⚖️';
  if (c.contains('education') || c.contains('teach')) return '📚';
  if (c.contains('hospitality') || c.contains('trade') || c.contains('craft')) return '🛠️';
  if (c.contains('environment') || c.contains('agriculture') || c.contains('farming') || c.contains('nature')) return '🌿';
  if (c.contains('sport') || c.contains('athletic')) return '🏅';
  if (c.contains('emerging') || c.contains('future')) return '🚀';
  if (c.contains('travel') || c.contains('tourism')) return '✈️';
  return '🧭';
}
