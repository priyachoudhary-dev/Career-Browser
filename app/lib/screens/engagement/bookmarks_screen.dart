import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../data/bookmark_store.dart';
import '../../data/profession.dart';
import '../../data/profession_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/error_view.dart';
import '../../widgets/skeleton.dart';
import '../detail_screen.dart';

/// Lists every profession the user has explicitly bookmarked.
///
/// Resolves slugs against [ProfessionRepository.listProfessions] so the
/// list always reflects the latest backend metadata. Empty state prompts
/// the user toward the bookmark button on the detail page.
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  Future<List<Profession>>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _future = ProfessionRepository.instance.listProfessions(shuffled: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved careers')),
      body: SafeArea(
        child: ValueListenableBuilder<int>(
          valueListenable: BookmarkStore.instance.revision,
          builder: (context, _, _) {
            final saved = BookmarkStore.instance.all();
            if (saved.isEmpty) return const _EmptyState();
            return FutureBuilder<List<Profession>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
                    itemCount: 4,
                    itemBuilder: (_, _) => const ProfessionListTileSkeleton(),
                  );
                }
                if (snapshot.hasError) {
                  return ErrorView(
                    error: asApiError(snapshot.error!),
                    onRetry: _load,
                  );
                }
                final all = snapshot.data ?? const <Profession>[];
                final bySlug = {for (final p in all) p.slug: p};
                final ordered = <Profession>[
                  for (final s in saved)
                    if (bySlug[s] != null) bySlug[s]!,
                ];
                if (ordered.isEmpty) return const _EmptyState();
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  itemCount: ordered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) =>
                      _BookmarkTile(profession: ordered[i]),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _BookmarkTile extends StatelessWidget {
  const _BookmarkTile({required this.profession});

  final Profession profession;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final radius = BorderRadius.circular(tokens.shape.radiusLarge * 0.55);
    final posterUrl = profession.resolvedPosterUrl ?? '';

    return Material(
      color: tc.cardSurface,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => DetailScreen(seed: profession),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(tokens.shape.radiusMedium),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: posterUrl.isEmpty
                      ? Container(
                          color: tc.appBackgroundSoft,
                          alignment: Alignment.center,
                          child: Text(
                            profession.emoji,
                            style: const TextStyle(fontSize: 30),
                          ),
                        )
                      : CachedNetworkImage(
                          imageUrl: posterUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, _) =>
                              Container(color: tc.appBackgroundSoft),
                          errorWidget: (_, _, _) => Container(
                            color: tc.appBackgroundSoft,
                            alignment: Alignment.center,
                            child: Text(
                              profession.emoji,
                              style: const TextStyle(fontSize: 30),
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profession.category.toUpperCase(),
                      style: TextStyle(
                        color: tc.appBackground,
                        fontWeight: FontWeight.w700,
                        fontSize: 10.5,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      profession.name,
                      style: TextStyle(
                        color: tc.bodyOnPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    if ((profession.shortHint ?? '').isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          profession.shortHint!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: tc.bodyOnPrimary.withValues(alpha: 0.7),
                            fontSize: 12.5,
                            height: 1.35,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remove bookmark',
                icon: Icon(Icons.bookmark_rounded, color: tc.appBackground),
                onPressed: () => BookmarkStore.instance.toggle(profession.slug),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bookmark_border_rounded,
              size: 64,
              color: tc.heading.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 16),
            Text(
              'No saved careers yet',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the bookmark icon on any profession to save it for later.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: tc.heading.withValues(alpha: 0.8),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
