import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import 'growth_mindset_scoring.dart';

/// Result page for a completed Growth Mindset + Locus of Control quiz.
///
/// Layout:
///   • Celebratory check + quadrant headline + subtitle.
///   • A 2-D quadrant graphic (growth on X, internal on Y) with the
///     four labels in their corners and a marker dot for the user.
///   • Two sub-bars (growth, internal locus), 0..100.
///   • A positive interpretation paragraph for the user's quadrant.
///   • Two-to-three "How to grow" hints.
///   • Footer CTA: "Save and continue".
class GrowthMindsetResultView extends StatefulWidget {
  const GrowthMindsetResultView({
    super.key,
    required this.scores,
    required this.onDone,
    required this.onRetake,
  });

  final GrowthMindsetScores scores;
  final VoidCallback onDone;
  final VoidCallback onRetake;

  @override
  State<GrowthMindsetResultView> createState() =>
      _GrowthMindsetResultViewState();
}

class _GrowthMindsetResultViewState extends State<GrowthMindsetResultView>
    with TickerProviderStateMixin {
  late final AnimationController _checkCtrl;
  late final AnimationController _barsCtrl;
  late final AnimationController _dotCtrl;
  late final Animation<double> _checkScale;

  @override
  void initState() {
    super.initState();
    _checkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _checkScale = CurvedAnimation(
      parent: _checkCtrl,
      curve: Curves.elasticOut,
    );
    _barsCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _dotCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkCtrl.forward();
      HapticFeedback.mediumImpact();
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) _dotCtrl.forward();
      });
      Future.delayed(const Duration(milliseconds: 320), () {
        if (mounted) _barsCtrl.forward();
      });
    });
  }

  @override
  void dispose() {
    _checkCtrl.dispose();
    _barsCtrl.dispose();
    _dotCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final text = Theme.of(context).textTheme;
    final scores = widget.scores;
    final quadrant = scores.quadrant;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Center(
            child: ScaleTransition(
              scale: _checkScale,
              child: Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: tc.success,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: tc.success.withValues(alpha: 0.45),
                      blurRadius: 22,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(Icons.check_rounded,
                    color: Colors.white, size: 52),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            quadrant.headline,
            textAlign: TextAlign.center,
            style: text.displaySmall?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 6),
          Text(
            quadrant.subtitle,
            textAlign: TextAlign.center,
            style: text.bodyLarge?.copyWith(
              color: tc.heading.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: 24),
          _QuadrantChart(
            growth: scores.growth,
            internal: scores.internal,
            currentQuadrant: quadrant,
            dotProgress: _dotCtrl,
          ),
          const SizedBox(height: 22),
          _SubBar(
            label: 'Growth mindset',
            shortName: 'Belief that abilities can grow',
            score: scores.growth,
            progress: _barsCtrl,
            emoji: '🌱',
          ),
          const SizedBox(height: 12),
          _SubBar(
            label: 'Internal locus of control',
            shortName: 'Belief that you shape outcomes',
            score: scores.internal,
            progress: _barsCtrl,
            emoji: '🎯',
          ),
          const SizedBox(height: 22),
          _InterpretationCard(quadrant: quadrant),
          const SizedBox(height: 14),
          _HintsCard(hints: quadrant.hints),
          const SizedBox(height: 24),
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
                flex: 2,
                child: FilledButton.icon(
                  onPressed: widget.onDone,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Save and continue'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Mindsets are habits, not labels — they can shift in a few '
            'months. Re-take this quiz next term and see how your map moves.',
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(
              color: tc.heading.withValues(alpha: 0.6),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

/// 2-D scatter plot: growth (X) × internal locus (Y).
///
/// The panel uses `appBackgroundSoft`. The user's marker is drawn with
/// `cardBackAccent`. Quadrant labels sit in their corners with the
/// active one emphasised.
class _QuadrantChart extends StatelessWidget {
  const _QuadrantChart({
    required this.growth,
    required this.internal,
    required this.currentQuadrant,
    required this.dotProgress,
  });

  final int growth;
  final int internal;
  final GrowthMindsetQuadrant currentQuadrant;
  final AnimationController dotProgress;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final text = Theme.of(context).textTheme;

    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          // 0..100 → pixel coordinates inside the panel. Y is flipped so
          // higher internal scores land towards the TOP of the chart.
          final dotX = (growth / 100.0) * w;
          final dotY = (1 - internal / 100.0) * h;

          return Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: tc.appBackgroundSoft,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: tc.heading.withValues(alpha: 0.15),
                    width: 1,
                  ),
                ),
              ),
              Positioned.fill(
                child: CustomPaint(
                  painter: _QuadrantPainter(
                    gridColor: tc.heading.withValues(alpha: 0.22),
                    axisColor: tc.heading.withValues(alpha: 0.55),
                  ),
                ),
              ),
              _CornerLabel(
                alignment: Alignment.topRight,
                label: GrowthMindsetQuadrant.driver.label,
                isActive:
                    currentQuadrant == GrowthMindsetQuadrant.driver,
              ),
              _CornerLabel(
                alignment: Alignment.bottomRight,
                label: GrowthMindsetQuadrant.believer.label,
                isActive:
                    currentQuadrant == GrowthMindsetQuadrant.believer,
              ),
              _CornerLabel(
                alignment: Alignment.topLeft,
                label: GrowthMindsetQuadrant.realist.label,
                isActive:
                    currentQuadrant == GrowthMindsetQuadrant.realist,
              ),
              _CornerLabel(
                alignment: Alignment.bottomLeft,
                label: GrowthMindsetQuadrant.spectator.label,
                isActive:
                    currentQuadrant == GrowthMindsetQuadrant.spectator,
              ),
              _AxisCaption(
                alignment: Alignment.bottomCenter,
                text: 'Growth →',
                rotated: false,
              ),
              _AxisCaption(
                alignment: Alignment.centerLeft,
                text: 'Internal →',
                rotated: true,
              ),
              AnimatedBuilder(
                animation: dotProgress,
                builder: (context, _) {
                  final t = Curves.easeOutCubic.transform(dotProgress.value);
                  const dotSize = 22.0;
                  return Positioned(
                    left: dotX - dotSize / 2,
                    top: dotY - dotSize / 2,
                    child: Opacity(
                      opacity: t,
                      child: Transform.scale(
                        scale: 0.4 + 0.6 * t,
                        child: Container(
                          width: dotSize,
                          height: dotSize,
                          decoration: BoxDecoration(
                            color: tc.cardBackAccent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: tc.heading.withValues(alpha: 0.7),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              Positioned(
                left: 10,
                top: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: tc.heading.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'You are here',
                    style: text.labelSmall?.copyWith(
                      color: tc.heading,
                      fontSize: 10.5,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Crosshair painter for the quadrant chart — vertical and horizontal
/// midlines + faint quartile grid.
class _QuadrantPainter extends CustomPainter {
  _QuadrantPainter({required this.gridColor, required this.axisColor});

  final Color gridColor;
  final Color axisColor;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final axis = Paint()
      ..color = axisColor
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    for (final f in const [0.25, 0.75]) {
      canvas.drawLine(
        Offset(size.width * f, 0),
        Offset(size.width * f, size.height),
        grid,
      );
      canvas.drawLine(
        Offset(0, size.height * f),
        Offset(size.width, size.height * f),
        grid,
      );
    }

    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      axis,
    );
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      axis,
    );
  }

  @override
  bool shouldRepaint(covariant _QuadrantPainter old) =>
      old.gridColor != gridColor || old.axisColor != axisColor;
}

class _CornerLabel extends StatelessWidget {
  const _CornerLabel({
    required this.alignment,
    required this.label,
    required this.isActive,
  });

  final Alignment alignment;
  final String label;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: isActive
                ? tc.cardBackAccent
                : tc.heading.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isActive
                  ? tc.heading.withValues(alpha: 0.6)
                  : Colors.transparent,
              width: 1.2,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? tc.bodyOnPrimary : tc.heading,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              fontSize: 11.5,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ),
    );
  }
}

class _AxisCaption extends StatelessWidget {
  const _AxisCaption({
    required this.alignment,
    required this.text,
    required this.rotated,
  });

  final Alignment alignment;
  final String text;
  final bool rotated;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final caption = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Text(
        text,
        style: TextStyle(
          color: tc.heading.withValues(alpha: 0.85),
          fontSize: 10.5,
          letterSpacing: 0.6,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    return Align(
      alignment: alignment,
      child: rotated
          ? RotatedBox(quarterTurns: 3, child: caption)
          : caption,
    );
  }
}

class _SubBar extends StatelessWidget {
  const _SubBar({
    required this.label,
    required this.shortName,
    required this.score,
    required this.progress,
    required this.emoji,
  });

  final String label;
  final String shortName;
  final int score;
  final AnimationController progress;
  final String emoji;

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
              Text(emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: text.titleMedium?.copyWith(
                        color: tc.bodyOnPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      shortName,
                      style: TextStyle(
                        color: tc.bodyOnPrimary.withValues(alpha: 0.72),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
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
                            colors: [tc.appBackgroundDeep, tc.appBackground],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _InterpretationCard extends StatelessWidget {
  const _InterpretationCard({required this.quadrant});

  final GrowthMindsetQuadrant quadrant;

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
              Icon(Icons.insights_rounded,
                  size: 18, color: tc.appBackgroundDeep),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'What this means',
                  style: text.titleMedium?.copyWith(color: tc.bodyOnPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            quadrant.interpretation,
            style: TextStyle(
              color: tc.bodyOnPrimary.withValues(alpha: 0.92),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _HintsCard extends StatelessWidget {
  const _HintsCard({required this.hints});
  final List<String> hints;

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
              Icon(Icons.eco_rounded,
                  size: 18, color: tc.appBackgroundDeep),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'How to grow',
                  style: text.titleMedium?.copyWith(color: tc.bodyOnPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final h in hints)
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
                      h,
                      style: TextStyle(
                        color: tc.bodyOnPrimary.withValues(alpha: 0.92),
                        fontSize: 13.5,
                        height: 1.5,
                      ),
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
