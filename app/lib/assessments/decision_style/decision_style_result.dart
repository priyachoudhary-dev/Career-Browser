import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'decision_style_items.dart';
import 'decision_style_scoring.dart';

/// Result page for a completed GDMS quiz.
///
/// Layout, top-down:
///   - Headline ("Rational + Intuitive") + blend subtitle.
///   - Bar chart of all five styles 0–100, top 2 in the warm accent and
///     the rest muted.
///   - One paragraph for each top style (career-flavoured insight).
///   - Optional one-liner on the user's notably-low style, positively
///     framed.
///   - "Save and continue" footer.
class DecisionStyleResult extends StatefulWidget {
  const DecisionStyleResult({
    super.key,
    required this.scores,
    required this.headline,
    required this.subtitle,
    required this.onDone,
    required this.onRetake,
  });

  final DecisionStyleScores scores;
  final String headline;
  final String subtitle;
  final VoidCallback onDone;
  final VoidCallback onRetake;

  @override
  State<DecisionStyleResult> createState() => _DecisionStyleResultState();
}

class _DecisionStyleResultState extends State<DecisionStyleResult>
    with SingleTickerProviderStateMixin {
  late final AnimationController _barsCtrl;

  @override
  void initState() {
    super.initState();
    _barsCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _barsCtrl.forward();
    });
  }

  @override
  void dispose() {
    _barsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final tt = Theme.of(context).textTheme;
    final top2Set = widget.scores.top2.toSet();

    // Sorted display: top 2 first, then the remaining three in canonical
    // order so the eye lands on the dominant blend immediately.
    final ordered = <DecisionStyle>[
      ...widget.scores.top2,
      for (final s in kDecisionStyleDisplayOrder)
        if (!top2Set.contains(s)) s,
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _Hero(
            headline: widget.headline,
            subtitle: widget.subtitle,
            top2: widget.scores.top2,
          ),
          const SizedBox(height: 22),
          Text(
            'Your blend across all five',
            style: tt.titleLarge?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 4),
          Text(
            'Higher means you lean on it more often \u2014 every style is '
            'useful in the right moment.',
            style: TextStyle(
              color: tc.heading.withValues(alpha: 0.8),
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 6),
            decoration: BoxDecoration(
              color: tc.cardBackBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: AnimatedBuilder(
              animation: _barsCtrl,
              builder: (context, _) {
                return Column(
                  children: [
                    for (final s in ordered)
                      _BarRow(
                        meta: metaFor(s),
                        score: widget.scores[s],
                        progress: _barsCtrl.value,
                        emphasised: top2Set.contains(s),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'What your top two mean',
            style: tt.titleLarge?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 12),
          for (final s in widget.scores.top2)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _StyleBlurbCard(
                meta: metaFor(s),
                score: widget.scores[s],
              ),
            ),
          if (widget.scores.notablyLow != null) ...[
            const SizedBox(height: 6),
            _LowStyleNote(
              meta: metaFor(widget.scores.notablyLow!),
              score: widget.scores[widget.scores.notablyLow!],
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: widget.onDone,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Save and continue'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: widget.onRetake,
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Retake the quiz'),
              style: OutlinedButton.styleFrom(
                foregroundColor: tc.heading,
                side: BorderSide(
                  color: tc.heading.withValues(alpha: 0.5),
                  width: 1.2,
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Based on Scott, S. G., & Bruce, R. A. (1995). Decision-making '
            'style: The development and assessment of a new measure. '
            'Educational and Psychological Measurement, 55, 818\u2013831. '
            'Items in this app are original teen-friendly rewrites that '
            'load onto the same five subscales.',
            textAlign: TextAlign.center,
            style: tt.bodySmall?.copyWith(
              color: tc.heading.withValues(alpha: 0.55),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Hero ───────────────────────────────────────────────────────────────

class _Hero extends StatelessWidget {
  const _Hero({
    required this.headline,
    required this.subtitle,
    required this.top2,
  });

  final String headline;
  final String subtitle;
  final List<DecisionStyle> top2;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
      decoration: BoxDecoration(
        color: tc.cardBackBg,
        borderRadius: BorderRadius.circular(tokens.shape.radiusLarge * 0.7),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR DECISION STYLE',
            style: TextStyle(
              color: tc.cardBackAccent,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.6,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            headline,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: tc.cardBackHeading,
                  height: 1.1,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              color: tc.cardBackBody.withValues(alpha: 0.92),
              fontSize: 14.5,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final s in top2)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: tc.cardBackAccent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: tc.cardBackAccent.withValues(alpha: 0.5),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(metaFor(s).icon,
                          size: 14, color: tc.cardBackAccent),
                      const SizedBox(width: 6),
                      Text(
                        metaFor(s).name,
                        style: TextStyle(
                          color: tc.cardBackHeading,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Bar chart row ─────────────────────────────────────────────────────

class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.meta,
    required this.score,
    required this.progress,
    required this.emphasised,
  });

  final DecisionStyleMeta meta;
  final int score;
  final double progress;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final fraction = (score / 100.0).clamp(0.0, 1.0) * progress;

    // Top 2 use the warm theme accent (deep orange), others use a muted
    // neutral so the user's eye lands on their dominant blend first.
    final barFill = emphasised ? tc.appBackgroundDeep : tc.cardBackBody;
    final barAlpha = emphasised ? 1.0 : 0.32;
    final iconBg = emphasised
        ? tc.cardBackAccent.withValues(alpha: 0.95)
        : tc.cardBackAccent.withValues(alpha: 0.35);
    final iconFg = emphasised
        ? tc.appBackgroundDeep
        : tc.cardBackHeading.withValues(alpha: 0.7);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(meta.icon, size: 16, color: iconFg),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  meta.name,
                  style: TextStyle(
                    color: tc.cardBackHeading,
                    fontWeight: emphasised ? FontWeight.w800 : FontWeight.w600,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '$score / 100',
                style: TextStyle(
                  color: tc.cardBackBody.withValues(alpha: 0.78),
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LayoutBuilder(builder: (context, c) {
              final w = c.maxWidth;
              return Stack(
                children: [
                  Container(
                    height: 10,
                    width: w,
                    color: tc.cardBackBody.withValues(alpha: 0.12),
                  ),
                  Container(
                    height: 10,
                    width: w * fraction,
                    decoration: BoxDecoration(
                      color: barFill.withValues(alpha: barAlpha),
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 4),
          Text(
            meta.tagline,
            style: TextStyle(
              color: tc.cardBackBody.withValues(alpha: 0.65),
              fontSize: 11.5,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Top-style blurb ───────────────────────────────────────────────────

class _StyleBlurbCard extends StatelessWidget {
  const _StyleBlurbCard({required this.meta, required this.score});
  final DecisionStyleMeta meta;
  final int score;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final tt = Theme.of(context).textTheme;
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
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: tc.appBackgroundDeep.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child:
                    Icon(meta.icon, size: 20, color: tc.appBackgroundDeep),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meta.name,
                      style: tt.titleMedium?.copyWith(
                        color: tc.bodyOnPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      meta.tagline,
                      style: TextStyle(
                        color: tc.bodyOnPrimary.withValues(alpha: 0.65),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$score',
                style: tt.titleLarge?.copyWith(
                  color: tc.appBackgroundDeep,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            meta.dominantBlurb,
            style: TextStyle(
              color: tc.bodyOnPrimary.withValues(alpha: 0.92),
              fontSize: 13.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Notably-low note ──────────────────────────────────────────────────

class _LowStyleNote extends StatelessWidget {
  const _LowStyleNote({required this.meta, required this.score});
  final DecisionStyleMeta meta;
  final int score;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: tc.cardSurface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: tc.bodyOnPrimary.withValues(alpha: 0.10),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline_rounded,
              size: 18, color: tc.appBackgroundDeep),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Less ${meta.name.toLowerCase()} ($score / 100)',
                  style: tt.titleSmall?.copyWith(color: tc.bodyOnPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  meta.weakBlurb,
                  style: TextStyle(
                    color: tc.bodyOnPrimary.withValues(alpha: 0.85),
                    fontSize: 13,
                    height: 1.45,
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
