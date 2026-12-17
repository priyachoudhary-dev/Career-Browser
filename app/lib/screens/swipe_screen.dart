import 'dart:async';

import 'package:appinio_swiper/appinio_swiper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/badge_store.dart';
import '../data/bookmark_store.dart';
import '../data/profession.dart';
import '../data/profession_repository.dart';
import '../data/recently_viewed.dart';
import '../services/image_preloader.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/error_view.dart';
import '../widgets/profession_card.dart';
import '../widgets/skeleton.dart';
import '../widgets/streak_chip.dart';
import 'detail_screen.dart';
import 'discover/browse_screen.dart';
import 'discover/search_screen.dart';
import 'engagement/bookmarks_screen.dart';

class SwipeScreen extends StatefulWidget {
  const SwipeScreen({super.key});

  @override
  State<SwipeScreen> createState() => _SwipeScreenState();
}

class _SwipeScreenState extends State<SwipeScreen> {
  late final AppinioSwiperController _controller;
  Future<List<Profession>>? _deckFuture;
  List<Profession> _deck = [];
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = AppinioSwiperController();
    _loadDeck();
  }

  void _loadDeck() {
    setState(() {
      _index = 0;
      _deckFuture = ProfessionRepository.instance.listProfessions().then((d) {
        _deck = d;
        // Warm the in-memory image cache for the first few cards as soon as
        // the deck arrives so the user never sees a poster spinner on the
        // first swipe. Best-effort — failures are swallowed by the preloader.
        if (mounted) {
          ImagePreloader.preloadNext(context, _deck, _index);
        }
        return d;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Right-swipe / heart-button "like" → save the career to the user's
  /// bookmarks so it shows up under Menu → Saved careers. Never un-saves
  /// (the deck loops, so a second pass over an already-saved card must not
  /// toggle it back off).
  Future<void> _onLiked(Profession p) async {
    if (BookmarkStore.instance.isBookmarked(p.slug)) return;
    HapticFeedback.lightImpact();
    await BookmarkStore.instance.toggle(p.slug);
    await BadgeStore.instance.evaluate();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('❤️ ${p.name} saved'),
        duration: const Duration(milliseconds: 1800),
        action: SnackBarAction(
          label: 'View',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const BookmarksScreen()),
          ),
        ),
      ),
    );
  }

  Future<void> _openDetails(Profession p) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DetailScreen(seed: p)),
    );
    // After returning, refresh deck so the back face reflects new content.
    final repo = ProfessionRepository.instance;
    try {
      final fresh = await repo.listProfessions(shuffled: false);
      if (!mounted) return;
      setState(() {
        final byPosition = {for (final p in fresh) p.slug: p};
        _deck = _deck.map((c) => byPosition[c.slug] ?? c).toList();
      });
    } catch (_) {
      // silent — keep showing what we have
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Career Browser'),
        actions: [
          IconButton(
            tooltip: 'Search careers',
            icon: const Icon(Icons.search_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Browse by category',
            icon: const Icon(Icons.grid_view_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const BrowseScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Reshuffle',
            icon: const Icon(Icons.shuffle_rounded),
            onPressed: _loadDeck,
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<Profession>>(
          future: _deckFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const _LoadingDeck();
            }
            if (snapshot.hasError) {
              return ErrorView(
                error: asApiError(snapshot.error!),
                onRetry: _loadDeck,
              );
            }
            if (_deck.isEmpty) {
              return const Center(child: Text('No professions yet.'));
            }
            return _Body(
              deck: _deck,
              index: _index,
              controller: _controller,
              onOpen: _openDetails,
              onLiked: _onLiked,
              onIndexChanged: (i) {
                setState(() => _index = i);
                // Prefetch posters for the next few cards so the upcoming
                // swipes feel instant.
                ImagePreloader.preloadNext(context, _deck, i);
              },
              onEnd: _loadDeck,
            );
          },
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.deck,
    required this.index,
    required this.controller,
    required this.onOpen,
    required this.onLiked,
    required this.onIndexChanged,
    required this.onEnd,
  });

  final List<Profession> deck;
  final int index;
  final AppinioSwiperController controller;
  final void Function(Profession) onOpen;
  final void Function(Profession) onLiked;
  final ValueChanged<int> onIndexChanged;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Discover careers',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const StreakChip(),
              const SizedBox(width: 10),
              Text(
                '${index + 1} / ${deck.length}',
                style: TextStyle(
                  color: scheme.onSurface.withValues(alpha: 0.55),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text(
            'Swipe through professions. Tap a card to flip and see what they do.',
            style: TextStyle(
              color: scheme.onSurface.withValues(alpha: 0.65),
              height: 1.4,
            ),
          ),
        ),
        const _RecentlyViewedStrip(),
        Expanded(
          child: Padding(
            // Extra bottom padding so the back-side card body (and its drop
            // shadow) can never visually press into the action-button row.
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
            child: AppinioSwiper(
              controller: controller,
              cardCount: deck.length,
              cardBuilder: (context, i) => ProfessionFlipCard(
                profession: deck[i],
                onExplore: () => onOpen(deck[i]),
              ),
              onSwipeEnd: (prev, target, activity) {
                // A completed RIGHT swipe — by drag or the heart button —
                // is a "like": save that career to bookmarks.
                if (activity is Swipe &&
                    activity.direction == AxisDirection.right &&
                    deck.isNotEmpty) {
                  onLiked(deck[prev % deck.length]);
                }
                onIndexChanged(target.clamp(0, deck.length));
              },
              onEnd: onEnd,
              loop: true,
              maxAngle: 22,
              swipeOptions: const SwipeOptions.symmetric(
                horizontal: true,
                vertical: false,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _CircleAction(
                icon: Icons.close_rounded,
                color: scheme.error,
                onTap: () => controller.swipeLeft(),
              ),
              _CircleAction(
                icon: Icons.open_in_new_rounded,
                color: scheme.primary,
                big: true,
                onTap: deck.isEmpty
                    ? null
                    : () => onOpen(deck[index % deck.length]),
              ),
              _CircleAction(
                icon: Icons.favorite_border_rounded,
                color: const Color(0xFF2E7D32),
                onTap: () => controller.swipeRight(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.icon,
    required this.color,
    required this.onTap,
    this.big = false,
  });

  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final size = big ? 72.0 : 60.0;
    return Material(
      elevation: 4,
      shape: const CircleBorder(),
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, color: color, size: big ? 30 : 26),
        ),
      ),
    );
  }
}

/// Mirrors the live deck layout (heading + streak chip slot + skeleton
/// poster) so the transition into real cards is smooth.
class _LoadingDeck extends StatelessWidget {
  const _LoadingDeck();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Discover careers',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const StreakChip(),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text(
            'Loading the freshest professions for you…',
            style: TextStyle(
              color: scheme.onSurface.withValues(alpha: 0.65),
              height: 1.4,
            ),
          ),
        ),
        const Expanded(child: ProfessionCardSkeleton()),
      ],
    );
  }
}

/// Horizontal strip of the last few professions the user opened. Hidden
/// when the store is empty. Listens to [RecentlyViewedStore.revision] so
/// it appears as soon as a detail page is opened for the first time.
class _RecentlyViewedStrip extends StatefulWidget {
  const _RecentlyViewedStrip();

  @override
  State<_RecentlyViewedStrip> createState() => _RecentlyViewedStripState();
}

class _RecentlyViewedStripState extends State<_RecentlyViewedStrip> {
  static const int _maxThumbnails = 6;
  static const double _thumbSize = 80;

  late final ScrollController _controller;
  Timer? _scrollTimer;
  Timer? _resumeTimer;
  bool _isUserScrolling = false;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initAutoScroll();
    });
  }

  void _initAutoScroll() {
    _scrollTimer?.cancel();
    _scrollTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (_isUserScrolling || !mounted) return;
      if (!_controller.hasClients) return;

      final maxScroll = _controller.position.maxScrollExtent;
      if (maxScroll <= 0) return;

      final current = _controller.offset;
      double next = current + 0.5;
      if (next >= maxScroll) {
        _isUserScrolling = true;
        _controller.animateTo(
          0.0,
          duration: const Duration(milliseconds: 1000),
          curve: Curves.easeOutCubic,
        ).then((_) {
          _resumeTimer?.cancel();
          _resumeTimer = Timer(const Duration(seconds: 1), () {
            if (mounted) {
              setState(() {
                _isUserScrolling = false;
              });
            }
          });
        });
      } else {
        _controller.jumpTo(next);
      }
    });
  }

  void _onScrollNotification(ScrollNotification notification) {
    if (notification is ScrollStartNotification) {
      _isUserScrolling = true;
      _resumeTimer?.cancel();
    } else if (notification is ScrollEndNotification) {
      _resumeTimer?.cancel();
      _resumeTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _isUserScrolling = false;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollTimer?.cancel();
    _resumeTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: RecentlyViewedStore.instance.revision,
      builder: (context, _, _) {
        final entries =
            RecentlyViewedStore.instance.all().take(_maxThumbnails).toList();
        if (entries.isEmpty) return const SizedBox.shrink();
        final tc = AppTokens.of(context).colors;

        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                child: Text(
                  'RECENTLY VIEWED',
                  style: TextStyle(
                    color: tc.heading.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              Listener(
                onPointerDown: (_) {
                  _isUserScrolling = true;
                  _resumeTimer?.cancel();
                },
                onPointerUp: (_) {
                  _resumeTimer?.cancel();
                  _resumeTimer = Timer(const Duration(seconds: 3), () {
                    if (mounted) {
                      setState(() {
                        _isUserScrolling = false;
                      });
                    }
                  });
                },
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    _onScrollNotification(notification);
                    return false;
                  },
                  child: SizedBox(
                    height: _thumbSize + 28,
                    child: ListView.separated(
                      controller: _controller,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: entries.length,
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, i) =>
                          _RecentThumb(entry: entries[i], size: _thumbSize),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RecentThumb extends StatelessWidget {
  const _RecentThumb({required this.entry, required this.size});
  final RecentlyViewedEntry entry;
  final double size;

  Profession _asSeed() => Profession(
        slug: entry.slug,
        name: entry.name,
        category: entry.category,
        emoji: '',
        posterFrontUrl: entry.posterFrontUrl,
      );

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final posterUrl = entry.resolvedPosterUrl;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => DetailScreen(seed: _asSeed())),
      ),
      child: SizedBox(
        width: size,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: size,
                height: size,
                color: tc.cardBackBg,
                child: posterUrl == null
                  ? Center(
                      child: Icon(
                        Icons.work_outline_rounded,
                        color: tc.cardBackHeading,
                        size: 28,
                      ),
                    )
                  : CachedNetworkImage(
                      imageUrl: posterUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, _) =>
                          Container(color: tc.cardBackBg),
                      errorWidget: (_, _, _) => Center(
                        child: Icon(
                          Icons.work_outline_rounded,
                          color: tc.cardBackHeading,
                          size: 28,
                        ),
                      ),
                    ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              entry.name,
              style: TextStyle(
                color: tc.heading,
                fontWeight: FontWeight.w700,
                fontSize: 11,
                height: 1.15,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (entry.category.isNotEmpty)
              Text(
                entry.category,
                style: TextStyle(
                  color: tc.heading.withValues(alpha: 0.65),
                  fontWeight: FontWeight.w600,
                  fontSize: 9.5,
                  height: 1.15,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
    );
  }
}

