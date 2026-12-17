import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import 'grit_items.dart';
import 'grit_scoring.dart';

/// Result screen for a completed Grit-S quiz.
///
/// Layout, top-to-bottom:
///   • Big 0..100 total score in a ring, with the quartile word as headline.
///   • Two sub-bars — Perseverance of Effort + Consistency of Interest.
///   • Three tailored tips, picked by [tipsFor] based on PE/CI balance.
///   • Retake + "Save and continue" buttons.
class GritResultView extends StatefulWidget {
  const GritResultView({
    super.key,
    required this.scores,
    required this.headline,
    required this.quartile,
    required this.subtitle,
    required this.tips,
    required this.onRetake,
    required this.onDone,
  });

  final GritScores scores;
  final String headline;
  final String quartile;
  final String subtitle;
  final List<String> tips;
  final VoidCallback onRetake;
  final VoidCallback onDone;

  @override
  State<GritResultView> createState() => _GritResultViewState();
}

class _GritResultViewState extends State<GritResultView>
    with TickerProviderStateMixin {
  late final AnimationController _ringCtrl;
  late final AnimationController _barsCtrl;

  @override
  void initState() {
    super.initState();
    _ringCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _barsCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ringCtrl.forward();
      HapticFeedback.mediumImpact();
      Future.delayed(const Duration(milliseconds: 320), () {
        if (mounted) _barsCtrl.forward();
      });
    });
  }

  @override
  void dispose() {
    _ringCtrl.dispose();
    _barsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Center(
            child: _TotalRing(
              score: widget.scores.total,
              quartile: widget.quartile,
              progress: _ringCtrl,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            widget.headline,
            textAlign: TextAlign.center,
            style: text.displaySmall?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 6),
          Text(
            widget.subtitle,
            textAlign: TextAlign.center,
            style: text.bodyLarge?.copyWith(
              color: tc.heading.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 26),
          Text(
            'The two sides of grit',
            style: text.titleLarge?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 4),
          Text(
            "Grit is part day-to-day effort, part long-term passion. "
            "Most people are stronger on one side than the other.",
            style: text.bodyMedium?.copyWith(
              color: tc.heading.withValues(alpha: 0.78),
            ),
          ),
          const SizedBox(height: 14),
          _SubBar(
            meta: kGritMeta[GritScale.perseverance]!,
            score: widget.scores.perseverance,
            interpretation: _peLine(widget.scores.perseverance),
            accent: AppTokens.of(context).colors.success,
            progress: _barsCtrl,
          ),
          const SizedBox(height: 12),
          _SubBar(
            meta: kGritMeta[GritScale.consistency]!,
            score: widget.scores.consistency,
            interpretation: _ciLine(widget.scores.consistency),
            accent: AppTokens.of(context).colors.appBackgroundDeep,
            progress: _barsCtrl,
          ),
          const SizedBox(height: 22),
          _TipsCard(tips: widget.tips),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: widget.onRetake,
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Retake'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: tc.heading,
                    side: BorderSide(
                      color: tc.heading.withValues(alpha: 0.55),
                      width: 1.4,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: widget.onDone,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Save & continue'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Scores are a linear rescale of your responses, not a normed '
            'percentile. Use them for self-reflection, not as a diagnosis.',
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(
              color: tc.heading.withValues(alpha: 0.55),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  String _peLine(int s) {
    if (s >= 75) return 'You push through when things get hard — that grind is rare.';
    if (s >= 50) return 'You can stick with hard work, especially when you care.';
    if (s >= 25) return 'You sometimes coast; ramping up effort is the next lever.';
    return "You're early on the effort muscle — small daily reps build it fast.";
  }

  String _ciLine(int s) {
    if (s >= 75) return 'Your passions hold steady. You know what you want.';
    if (s >= 50) return 'Your interests are fairly stable with room to deepen.';
    if (s >= 25) return 'You explore widely — focus may be the next step.';
    return 'You change interests often. Right now, breadth is your edge.';
  }
}

class _TotalRing extends StatelessWidget {
  const _TotalRing({
    required this.score,
    required this.quartile,
    required this.progress,
  });

  final int score;
  final String quartile;
  final AnimationController progress;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return SizedBox(
      width: 196,
      height: 196,
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, _) {
          final fill = (score / 100.0) * progress.value;
          return CustomPaint(
            painter: _RingPainter(
              progress: fill.clamp(0.0, 1.0),
              trackColor: tc.heading.withValues(alpha: 0.18),
              fillColor: tc.heading,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$score',
                    style: TextStyle(
                      color: tc.heading,
                      fontSize: 56,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                      letterSpacing: -1.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'out of 100',
                    style: TextStyle(
                      color: tc.heading.withValues(alpha: 0.72),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: tc.heading.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      quartile.toUpperCase(),
                      style: TextStyle(
                        color: tc.heading,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.fillColor,
  });

  final double progress;
  final Color trackColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = 12.0;
    final rect = Offset.zero & size;
    final centre = rect.center;
    final radius = (size.shortestSide - stroke) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(centre, radius, trackPaint);

    if (progress > 0) {
      const startAngle = -3.141592653589793 / 2;
      final sweep = progress * 2 * 3.141592653589793;
      canvas.drawArc(
        Rect.fromCircle(center: centre, radius: radius),
        startAngle,
        sweep,
        false,
        fillPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.fillColor != fillColor;
}

class _SubBar extends StatelessWidget {
  const _SubBar({
    required this.meta,
    required this.score,
    required this.interpretation,
    required this.accent,
    required this.progress,
  });

  final GritScaleMeta meta;
  final int score;
  final String interpretation;
  final Color accent;
  final AnimationController progress;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: tc.cardSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(meta.emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meta.friendlyName,
                      style: text.titleMedium?.copyWith(
                        color: tc.bodyOnPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      meta.tagline,
                      style: TextStyle(
                        color: tc.bodyOnPrimary.withValues(alpha: 0.65),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$score',
                style: text.titleLarge?.copyWith(
                  color: tc.bodyOnPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AnimatedBuilder(
            animation: progress,
            builder: (context, _) {
              final fill = (score / 100.0) * progress.value;
              return LayoutBuilder(
                builder: (context, constraints) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      height: 12,
                      width: double.infinity,
                      color: tc.bodyOnPrimary.withValues(alpha: 0.10),
                      alignment: Alignment.centerLeft,
                      child: Container(
                        height: 12,
                        width: constraints.maxWidth * fill,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              accent.withValues(alpha: 0.85),
                              accent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 10),
          Text(
            interpretation,
            maxLines: 2,
            style: TextStyle(
              color: tc.bodyOnPrimary.withValues(alpha: 0.85),
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _TipsCard extends StatelessWidget {
  const _TipsCard({required this.tips});
  final List<String> tips;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: tc.cardSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tips_and_updates_rounded,
                  size: 18, color: tc.appBackgroundDeep),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'What this means for you',
                  style: text.titleMedium?.copyWith(color: tc.bodyOnPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final t in tips)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8, right: 10),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: tc.appBackgroundDeep,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      t,
                      style: TextStyle(
                        color: tc.bodyOnPrimary.withValues(alpha: 0.92),
                        fontSize: 13.5,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Grit grows. Come back in a few months and re-take this — it '
              'often shifts with practice.',
              style: text.bodySmall?.copyWith(
                color: tc.bodyOnPrimary.withValues(alpha: 0.6),
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
