import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import 'big_five_items.dart';
import 'big_five_scoring.dart';

/// Result page for a completed Big-Five quiz.
///
/// Shows: celebratory check + headline, five strength-framed bar charts,
/// three career hints derived from the top-two traits, and a Retake CTA.
class BigFiveResultView extends StatefulWidget {
  const BigFiveResultView({
    super.key,
    required this.scores,
    required this.headline,
    required this.subtitle,
    required this.careerHints,
    required this.onRetake,
    required this.onDone,
  });

  final BigFiveScores scores;
  final String headline;
  final String subtitle;
  final List<String> careerHints;
  final VoidCallback onRetake;
  final VoidCallback onDone;

  @override
  State<BigFiveResultView> createState() => _BigFiveResultViewState();
}

class _BigFiveResultViewState extends State<BigFiveResultView>
    with TickerProviderStateMixin {
  late final AnimationController _checkCtrl;
  late final AnimationController _barsCtrl;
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

    // Celebratory micro-animation on first paint.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkCtrl.forward();
      HapticFeedback.mediumImpact();
      Future.delayed(const Duration(milliseconds: 260), () {
        if (mounted) _barsCtrl.forward();
      });
    });
  }

  @override
  void dispose() {
    _checkCtrl.dispose();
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
            'Your five traits',
            style: text.titleLarge?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 4),
          Text(
            'Each one is a strength — there are no "good" or "bad" scores.',
            style: text.bodyMedium?.copyWith(
              color: tc.heading.withValues(alpha: 0.78),
            ),
          ),
          const SizedBox(height: 14),
          ...BigFiveScale.displayOrder.map(_buildBar),
          const SizedBox(height: 22),
          _CareerHintsCard(hints: widget.careerHints),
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
                  label: const Text('Done'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Scores are a simple 0–100 linear rescale of your raw responses, '
            'not a clinical normed percentile. Use them for self-reflection, '
            "not as a diagnosis.",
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

  Widget _buildBar(String id) {
    final meta = kBigFiveMeta[id]!;
    final score = widget.scores.display[id] ?? 0;
    final interpretation = score >= 50 ? meta.highLine : meta.lowLine;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: _TraitBar(
        meta: meta,
        score: score,
        interpretation: interpretation,
        progress: _barsCtrl,
      ),
    );
  }
}

class _TraitBar extends StatelessWidget {
  const _TraitBar({
    required this.meta,
    required this.score,
    required this.interpretation,
    required this.progress,
  });

  final BigFiveScaleMeta meta;
  final int score;
  final String interpretation;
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
                      meta.shortName,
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

class _CareerHintsCard extends StatelessWidget {
  const _CareerHintsCard({required this.hints});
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
              Icon(Icons.auto_awesome_rounded,
                  size: 18,
                  color: tc.appBackgroundDeep),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'What this might mean for your career',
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
              'These are gentle suggestions — your interests and skills '
              'matter just as much. Explore widely!',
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
