import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/badge_store.dart';
import '../data/bookmark_store.dart';
import '../data/profession.dart';
import '../data/profession_repository.dart';
import '../data/recently_viewed.dart';
import '../theme/app_theme.dart';
import '../theme/theme_config.dart';
import '../utils/share.dart';
import '../widgets/error_view.dart';
import '../widgets/section_block.dart';
import '../widgets/skeleton.dart';
import '../widgets/video_card.dart';
import 'detail/india_sections.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.seed});

  /// Lightly-populated profession from the deck or interest list. Detail
  /// fields are fetched/generated on screen mount.
  final Profession seed;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Future<Profession> _future;

  @override
  void initState() {
    super.initState();
    _future = ProfessionRepository.instance.getDetails(widget.seed.slug);
    RecentlyViewedStore.instance.record(widget.seed);
  }

  void _retry() {
    setState(() {
      _future = ProfessionRepository.instance.getDetails(widget.seed.slug);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(widget.seed.name),
        actions: [
          ValueListenableBuilder<int>(
            valueListenable: BookmarkStore.instance.revision,
            builder: (context, _, _) {
              final saved = BookmarkStore.instance.isBookmarked(widget.seed.slug);
              return IconButton(
                tooltip: saved ? 'Remove bookmark' : 'Save for later',
                icon: Icon(
                  saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                ),
                onPressed: () async {
                  HapticFeedback.lightImpact();
                  await BookmarkStore.instance.toggle(widget.seed.slug);
                  await BadgeStore.instance.evaluate();
                },
              );
            },
          ),
          IconButton(
            tooltip: 'Share',
            icon: const Icon(Icons.ios_share_rounded),
            onPressed: () async {
              final p = widget.seed;
              await AppShare.shareProfession(
                name: p.name,
                category: p.category,
                hint: p.shortHint,
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<Profession>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _LoadingView();
          }
          if (snapshot.hasError) {
            return ErrorView(
              error: asApiError(snapshot.error!),
              onRetry: _retry,
            );
          }
          return _DetailContent(profession: snapshot.data ?? widget.seed);
        },
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.profession});

  final Profession profession;

  @override
  Widget build(BuildContext context) {
    final p = profession;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Hero(profession: p),
          const SizedBox(height: 18),
          if ((p.overview ?? '').isNotEmpty)
            SectionBlock(
              title: 'What they do',
              icon: Icons.lightbulb_outline,
              markdown: p.overview,
            ),
          if ((p.dayInLife ?? '').isNotEmpty)
            SectionBlock(
              title: 'A typical day',
              icon: Icons.wb_sunny_outlined,
              markdown: p.dayInLife,
            ),
          if ((p.skillsNeeded ?? []).isNotEmpty)
            SectionBlock(
              title: "Skills you'll need",
              icon: Icons.psychology_outlined,
              child: ChipWrap(items: p.skillsNeeded!),
            ),
          if ((p.educationPath ?? '').isNotEmpty)
            SectionBlock(
              title: 'How to become one (India)',
              icon: Icons.school_outlined,
              markdown: p.educationPath,
            ),
          if ((p.salaryRangeIndia ?? '').isNotEmpty)
            SectionBlock(
              title: 'What you can earn',
              icon: Icons.payments_outlined,
              markdown: p.salaryRangeIndia,
            ),
          if ((p.growthTrajectory ?? '').isNotEmpty)
            SectionBlock(
              title: 'Career growth',
              icon: Icons.trending_up_rounded,
              markdown: p.growthTrajectory,
            ),
          if ((p.mythsVsReality ?? '').isNotEmpty)
            SectionBlock(
              title: 'Myths vs reality',
              icon: Icons.balance_outlined,
              markdown: p.mythsVsReality,
            ),
          if ((p.goodFitIf ?? []).isNotEmpty)
            SectionBlock(
              title: 'Good fit if you…',
              icon: Icons.check_circle_outline,
              child: ChipWrap(items: p.goodFitIf!),
            ),
          if ((p.notGreatIf ?? []).isNotEmpty)
            SectionBlock(
              title: 'Probably not for you if…',
              icon: Icons.warning_amber_rounded,
              child: ChipWrap(items: p.notGreatIf!),
            ),
          if (p.indiaEducationPath != null)
            EducationPathSection(p.indiaEducationPath),
          if (p.indiaSalaryData != null || p.indiaDemandOutlook != null)
            SalaryDemandSection(p.indiaSalaryData, p.indiaDemandOutlook),
          if ((p.videos ?? []).isNotEmpty)
            SectionBlock(
              title: 'Watch on YouTube',
              icon: Icons.play_circle_outline,
              child: SizedBox(
                height: 200,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: p.videos!.length,
                  itemBuilder: (context, i) =>
                      VideoCard(video: p.videos![i]),
                ),
              ),
            ),
          if ((p.relatedProfessions ?? []).isNotEmpty)
            SectionBlock(
              title: 'Related careers',
              icon: Icons.alt_route_rounded,
              child: ChipWrap(items: p.relatedProfessions!),
            ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.profession});
  final Profession profession;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final scheme = Theme.of(context).colorScheme;
    final bannerUrl = profession.resolvedBannerUrl ?? '';
    final Widget card = ClipRRect(
      borderRadius: BorderRadius.circular(tokens.shape.radiusLarge * 0.8),
      child: Stack(
        children: [
          if (bannerUrl.isNotEmpty)
            AspectRatio(
              aspectRatio: 16 / 9,
              child: CachedNetworkImage(
                imageUrl: bannerUrl,
                fit: BoxFit.cover,
                placeholder: (_, _) =>
                    Container(color: scheme.primaryContainer),
                errorWidget: (_, _, _) =>
                    Container(color: scheme.primaryContainer),
              ),
            )
          else
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [tc.appBackgroundSoft, tc.appBackground],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(profession.emoji,
                    style: const TextStyle(fontSize: 96)),
              ),
            ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.55),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profession.category.toUpperCase(),
                  style: TextStyle(
                    color: tc.cardFrontHeading.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  profession.name,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: tc.cardFrontHeading,
                        shadows: const [
                          Shadow(blurRadius: 10, color: Colors.black54),
                        ],
                      ),
                ),
                if ((profession.tagline ?? '').isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      profession.tagline!,
                      style: TextStyle(
                        color: tc.cardFrontHeading.withValues(alpha: 0.92),
                        fontSize: 14,
                        height: 1.35,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    // Tap the poster to open the enlarged, interactive viewer. The card flies
    // up via a Hero so the detailed art is inspected without a re-download.
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        Navigator.of(context).push(_posterRoute(profession));
      },
      child: Hero(tag: 'hero-poster-${profession.slug}', child: card),
    );
  }
}

/// Skeleton mirror of [_DetailContent]: banner image, title, body, and a
/// row of chips. Keeps the layout stable while details fetch.
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonImage(aspectRatio: 16 / 9),
          const SizedBox(height: 22),
          const SkeletonText(lines: 1, fontSize: 28),
          const SizedBox(height: 18),
          const SkeletonText(lines: 3, fontSize: 14),
          const SizedBox(height: 24),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              SkeletonChip(width: 80),
              SkeletonChip(width: 110),
              SkeletonChip(width: 72),
              SkeletonChip(width: 96),
              SkeletonChip(width: 84),
            ],
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
//  Immersive collectible poster viewer
//
//  Tapping the detail-page hero flies the poster up (Hero) into a near-
//  fullscreen "collectible card" the user can:
//    • drag  → tilt in real 3D perspective (springs back on release)
//    • pinch / double-tap → zoom 1×–4× and pan to inspect the fine art detail
//    • flip  → turn the card over to read category / name / tagline / overview
//    • swipe-down fling · X · tap-outside · back → dismiss (flips to art first)
//
//  Reliability note: ONE GestureDetector owns the card, using only
//  onScale* (+ onDoubleTap). Nothing is nested that also claims pointers, so
//  the gesture arena has a single contender and cannot fight itself.
// ══════════════════════════════════════════════════════════════════════════

Route<void> _posterRoute(Profession p) {
  return PageRouteBuilder<void>(
    opaque: false,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (_, _, _) => _CollectibleViewer(profession: p),
    transitionsBuilder: (_, anim, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
      child: child,
    ),
  );
}

class _CollectibleViewer extends StatefulWidget {
  const _CollectibleViewer({required this.profession});
  final Profession profession;

  @override
  State<_CollectibleViewer> createState() => _CollectibleViewerState();
}

class _CollectibleViewerState extends State<_CollectibleViewer>
    with TickerProviderStateMixin {
  // Live transform state (the single source of truth the matrix reads).
  double _rotX = 0;
  double _rotY = 0;
  double _zoom = 1;
  Offset _pan = Offset.zero;

  // Gesture bookkeeping.
  Offset _lastFocal = Offset.zero;
  double _zoomAtStart = 1;

  // Spring-back + double-tap-zoom interpolation anchors.
  double _relX = 0;
  double _relY = 0;
  double _zoomFrom = 1;
  double _zoomTarget = 1;
  Offset _panFrom = Offset.zero;
  Offset _panTarget = Offset.zero;

  double _cardW = 320;
  double _cardH = 180;
  bool _closing = false;
  bool _popped = false;

  late final AnimationController _tiltCtrl;
  late final AnimationController _flipCtrl;
  late final AnimationController _zoomCtrl;

  bool get _isFlipped => _flipCtrl.value > 0.5;
  bool get _isZoomed => _zoom > 1.01;

  @override
  void initState() {
    super.initState();
    _tiltCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    )..addListener(_onTiltTick);
    _flipCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    )..addListener(_rebuild);
    _zoomCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    )..addListener(_onZoomTick);
  }

  @override
  void dispose() {
    _tiltCtrl.dispose();
    _flipCtrl.dispose();
    _zoomCtrl.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _onTiltTick() {
    final t = Curves.easeOutBack.transform(_tiltCtrl.value);
    setState(() {
      _rotX = _relX * (1 - t);
      _rotY = _relY * (1 - t);
    });
  }

  void _onZoomTick() {
    final t = Curves.easeOutCubic.transform(_zoomCtrl.value);
    setState(() {
      _zoom = _zoomFrom + (_zoomTarget - _zoomFrom) * t;
      _pan = Offset.lerp(_panFrom, _panTarget, t)!;
    });
  }

  // ── Gestures ──────────────────────────────────────────────────────────

  void _onScaleStart(ScaleStartDetails d) {
    _tiltCtrl.stop();
    _zoomCtrl.stop();
    _lastFocal = d.focalPoint;
    _zoomAtStart = _zoom;
    // Flutter fires a fresh onScaleStart whenever the finger count changes, so
    // this is the right place to flatten the 3D tilt the moment a pinch
    // begins — the recognizer keeps d.scale continuous across the transition.
    if (d.pointerCount >= 2 && (_rotX != 0 || _rotY != 0)) {
      setState(() {
        _rotX = 0;
        _rotY = 0;
      });
    }
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    final delta = d.focalPoint - _lastFocal;
    _lastFocal = d.focalPoint;

    if (d.pointerCount >= 2) {
      setState(() {
        _zoom = (_zoomAtStart * d.scale).clamp(1.0, 4.0);
        _pan = _clampPan(_pan + delta);
      });
    } else if (_isZoomed) {
      setState(() => _pan = _clampPan(_pan + delta));
    } else {
      setState(() {
        _rotY = (_rotY + delta.dx * 0.008).clamp(-0.5, 0.5);
        _rotX = (_rotX - delta.dy * 0.008).clamp(-0.5, 0.5);
      });
    }
  }

  void _onScaleEnd(ScaleEndDetails d) {
    // A pointer-count change dispatches an intermediate onScaleEnd whose
    // pointerCount is the fingers still down. Only act on the genuine end
    // (all fingers lifted) so a pinch-release can't trigger dismiss/flip.
    if (d.pointerCount != 0) return;
    final v = d.velocity.pixelsPerSecond;
    if (_isZoomed) {
      if (_zoom < 1.02) {
        setState(() {
          _zoom = 1;
          _pan = Offset.zero;
        });
      }
      return;
    }
    // Fast downward fling → dismiss.
    if (v.dy > 1100 && v.dy.abs() > v.dx.abs() * 1.2) {
      _requestClose();
      return;
    }
    // Fast horizontal fling → flip.
    if (v.dx.abs() > 1000 && v.dx.abs() > v.dy.abs() * 1.2) {
      _toggleFlip();
    }
    // Spring the tilt back to rest.
    _relX = _rotX;
    _relY = _rotY;
    _tiltCtrl.forward(from: 0);
  }

  Offset _clampPan(Offset p) {
    final maxX = (_cardW * (_zoom - 1)) / 2;
    final maxY = (_cardH * (_zoom - 1)) / 2;
    return Offset(p.dx.clamp(-maxX, maxX), p.dy.clamp(-maxY, maxY));
  }

  void _toggleFlip() {
    HapticFeedback.selectionClick();
    if (_flipCtrl.status == AnimationStatus.forward || _isFlipped) {
      _flipCtrl.reverse();
    } else {
      _flipCtrl.forward();
    }
  }

  void _doubleTapZoom() {
    HapticFeedback.selectionClick();
    _zoomFrom = _zoom;
    _panFrom = _pan;
    if (_isZoomed) {
      _zoomTarget = 1;
      _panTarget = Offset.zero;
    } else {
      _zoomTarget = 2.5;
      _panTarget = Offset.zero;
      setState(() {
        _rotX = 0;
        _rotY = 0;
      });
    }
    _zoomCtrl.forward(from: 0);
  }

  void _requestClose() {
    if (_closing) return;
    _closing = true;
    _tiltCtrl.stop();
    _zoomCtrl.stop();
    // Flatten everything with setState so the marked-dirty rebuild lands this
    // frame — before Hero's post-frame capture — and the poster flies home as
    // the clean, unscaled, front-facing art.
    setState(() {
      _zoom = 1;
      _pan = Offset.zero;
      _rotX = 0;
      _rotY = 0;
    });
    // If the card is on (or turning toward) its back, spin to the art first so
    // the Hero flight is never the mirrored text side.
    final showingBack =
        _flipCtrl.value > 0 || _flipCtrl.status == AnimationStatus.forward;
    if (showingBack) {
      _flipCtrl.reverse().whenComplete(_popOnce);
    } else {
      _popOnce();
    }
  }

  void _popOnce() {
    if (_popped || !mounted) return;
    _popped = true;
    Navigator.of(context).pop();
  }

  // ── Build ─────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _cardW = math.min(size.width * 0.96, 560);
    _cardH = _cardW * 9 / 16;

    final totalY = _rotY + _flipCtrl.value * math.pi;
    final showFront = math.cos(totalY) >= 0;

    return PopScope(
      // Always intercept so every dismissal (back button included) flows
      // through the one guarded, flatten-first path in _requestClose.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _requestClose();
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            // Scrim — tap outside the card to dismiss.
            Positioned.fill(
              child: GestureDetector(
                onTap: _requestClose,
                child: Container(color: Colors.black.withValues(alpha: 0.9)),
              ),
            ),
            // The collectible card.
            Center(
              child: RepaintBoundary(
                child: GestureDetector(
                  onScaleStart: _onScaleStart,
                  onScaleUpdate: _onScaleUpdate,
                  onScaleEnd: _onScaleEnd,
                  onDoubleTap: _doubleTapZoom,
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0012)
                      ..rotateX(_rotX)
                      ..rotateY(totalY),
                    child: SizedBox(
                      width: _cardW,
                      height: _cardH,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: showFront
                                ? _buildFront()
                                : Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.identity()
                                      ..rotateY(math.pi),
                                    child: _buildBack(),
                                  ),
                          ),
                          if (showFront)
                            Positioned.fill(
                              child: IgnorePointer(child: _buildSheen()),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Close button.
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Material(
                    color: Colors.black.withValues(alpha: 0.35),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _requestClose,
                      child: const Padding(
                        padding: EdgeInsets.all(9),
                        child: Icon(Icons.close_rounded,
                            color: Colors.white, size: 22),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Hint + flip control.
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: _buildBottomBar(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFront() {
    final p = widget.profession;
    final scheme = Theme.of(context).colorScheme;
    final tc = AppTokens.of(context).colors;
    final url = p.resolvedBannerUrl ?? '';
    final Widget img = url.isNotEmpty
        ? CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            placeholder: (_, _) => Container(color: scheme.primaryContainer),
            errorWidget: (_, _, _) => _emojiFallback(tc, p),
          )
        : _emojiFallback(tc, p);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..translateByDouble(_pan.dx, _pan.dy, 0, 1)
          ..scaleByDouble(_zoom, _zoom, 1, 1),
        child: Hero(
          tag: 'hero-poster-${p.slug}',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox.expand(child: img),
          ),
        ),
      ),
    );
  }

  Widget _emojiFallback(ThemeColors tc, Profession p) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [tc.appBackgroundSoft, tc.appBackground],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Text(p.emoji, style: const TextStyle(fontSize: 96)),
    );
  }

  Widget _buildBack() {
    final p = widget.profession;
    final tc = AppTokens.of(context).colors;
    final detail =
        (p.overview ?? p.whatTheyDo ?? p.shortHint ?? '').trim();
    return Container(
      decoration: BoxDecoration(
        color: tc.cardBackBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: tc.appBackground.withValues(alpha: 0.55),
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
      // Card is a short 16:9 landscape, so the header lines are single-line to
      // guarantee the (Flexible) overview always has room and never clips to a
      // half-cut line.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            p.category.toUpperCase(),
            style: TextStyle(
              color: tc.cardBackAccent,
              fontWeight: FontWeight.w800,
              fontSize: 11,
              letterSpacing: 1.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(
            p.name,
            style: TextStyle(
              color: tc.cardBackHeading,
              fontWeight: FontWeight.w800,
              fontSize: 20,
              height: 1.15,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if ((p.tagline ?? '').isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              p.tagline!,
              style: TextStyle(
                color: tc.cardBackAccent,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (detail.isNotEmpty) ...[
            const SizedBox(height: 8),
            Flexible(
              child: Text(
                detail,
                style: TextStyle(
                  color: tc.cardBackBody,
                  fontSize: 12.5,
                  height: 1.4,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 3,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSheen() {
    final dx = (_rotY / 0.5).clamp(-1.0, 1.0);
    final dy = (_rotX / 0.5).clamp(-1.0, 1.0);
    final intensity = ((dx.abs() + dy.abs()) / 2).clamp(0.0, 1.0);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment(-dx - 0.4, -dy - 0.4),
          end: Alignment(-dx + 0.6, -dy + 0.6),
          colors: [
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: 0.18 * intensity),
            Colors.white.withValues(alpha: 0),
          ],
          stops: const [0.35, 0.5, 0.65],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    final tc = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _isZoomed
                ? 'Pinch or double-tap to reset'
                : 'Drag to rotate · pinch to zoom',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: tc.appBackground,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: _toggleFlip,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isFlipped
                          ? Icons.image_rounded
                          : Icons.threed_rotation_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isFlipped ? 'Show art' : 'Flip for details',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

