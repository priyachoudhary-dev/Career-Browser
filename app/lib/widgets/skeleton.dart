import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Reusable shimmer-style skeleton primitives.
///
/// Themed via [AppTokens.of(context).colors] — automatically picks up the
/// active palette (light or dark). Animation is a gentle 1500 ms ease-in-out
/// loop driven by a single [AnimationController] per skeleton.
class Skeleton extends StatefulWidget {
  const Skeleton({
    super.key,
    this.width,
    this.height,
    this.radius,
  });

  final double? width;
  final double? height;
  final BorderRadius? radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _wave;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _wave = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final base = tc.cardSurface.withValues(alpha: 0.25);
    final highlight = tc.cardSurface.withValues(alpha: 0.45);
    final radius = widget.radius ?? BorderRadius.circular(8);

    return AnimatedBuilder(
      animation: _wave,
      builder: (context, _) {
        // Slide a soft gradient from -1 → 2 so it always crosses the box.
        final t = _wave.value;
        final start = -1.0 + 3.0 * t;
        return ClipRRect(
          borderRadius: radius,
          child: SizedBox(
            width: widget.width,
            height: widget.height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(start - 1.0, 0),
                  end: Alignment(start + 1.0, 0),
                  colors: [base, highlight, base],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A stack of [Skeleton] lines that approximates a paragraph. The last line
/// is rendered shorter so the block doesn't look like a perfect rectangle.
class SkeletonText extends StatelessWidget {
  const SkeletonText({
    super.key,
    this.lines = 3,
    this.fontSize,
    this.spacing = 8,
    this.lastLineFactor = 0.6,
  });

  final int lines;
  final double? fontSize;
  final double spacing;
  final double lastLineFactor;

  @override
  Widget build(BuildContext context) {
    final size = fontSize ?? 14.0;
    final lineHeight = size * 1.1;
    final children = <Widget>[];
    for (var i = 0; i < lines; i++) {
      final isLast = i == lines - 1 && lines > 1;
      children.add(
        FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: isLast ? lastLineFactor : 1.0,
          child: Skeleton(
            height: lineHeight,
            radius: BorderRadius.circular(lineHeight / 2),
          ),
        ),
      );
      if (i != lines - 1) {
        children.add(SizedBox(height: spacing));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}

/// Rectangular image placeholder that respects an [aspectRatio].
class SkeletonImage extends StatelessWidget {
  const SkeletonImage({
    super.key,
    this.aspectRatio = 16 / 9,
    this.radius,
    this.height,
  });

  final double? aspectRatio;
  final BorderRadius? radius;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final r = radius ??
        BorderRadius.circular(AppTokens.of(context).shape.radiusMedium);
    final skeleton = Skeleton(radius: r, height: height);
    if (aspectRatio == null || height != null) return skeleton;
    return AspectRatio(aspectRatio: aspectRatio!, child: skeleton);
  }
}

/// Pill-shaped placeholder roughly the size of a category/skill chip.
class SkeletonChip extends StatelessWidget {
  const SkeletonChip({
    super.key,
    this.width = 80,
    this.height = 28,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      width: width,
      height: height,
      radius: BorderRadius.circular(height / 2),
    );
  }
}

/// Approximates the swipe-deck card shape (rounded rectangle, tall poster
/// aspect) so the deck doesn't pop in.
class ProfessionCardSkeleton extends StatelessWidget {
  const ProfessionCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final radius = AppTokens.of(context).shape.radiusLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Skeleton(
        radius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Row-shaped placeholder used in search/bookmarks lists.
class ProfessionListTileSkeleton extends StatelessWidget {
  const ProfessionListTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final radius = tokens.shape.radiusMedium + 4;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Material(
        color: tokens.colors.cardSurface.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(radius),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonImage(
                aspectRatio: null,
                height: 92,
                radius: BorderRadius.circular(10),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Skeleton(
                        height: 16,
                        width: 160,
                        radius: BorderRadius.circular(8),
                      ),
                      const SizedBox(height: 8),
                      const SkeletonChip(width: 70, height: 18),
                      const SizedBox(height: 10),
                      const SkeletonText(lines: 2, fontSize: 12),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
