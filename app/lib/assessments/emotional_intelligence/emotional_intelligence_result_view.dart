// Result visualization for the Emotional Intelligence assessment.
//
// Renders, top to bottom:
//   1. Hero — band label + total 0..100 score in a big circular gauge.
//   2. Four sub-bars (one per subscale) showing 0..100 each, with the
//      strongest highlighted and the growth area gently flagged.
//   3. "Where this shines" — a paragraph about the strongest subscale's
//      career-context strengths.
//   4. "Where to grow" — 2-3 concrete practice suggestions for the
//      lowest subscale.
//   5. Footer — "Save and continue" CTA + retake.
//
// Purely presentational: receives an [EmotionalIntelligenceResult] and
// callbacks for the action buttons.

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'emotional_intelligence_items.dart';
import 'emotional_intelligence_scoring.dart';

class EmotionalIntelligenceResultView extends StatelessWidget {
  const EmotionalIntelligenceResultView({
    super.key,
    required this.result,
    required this.onRetake,
    required this.onContinue,
  });

  final EmotionalIntelligenceResult result;
  final VoidCallback onRetake;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final strongestMeta = kEIScaleMeta[result.strongestScaleId]!;
    final growthMeta = kEIScaleMeta[result.growthScaleId]!;
    final tips = practiceTipsFor(result.growthScaleId);
    final allSame = result.strongestScaleId == result.growthScaleId;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        // ── 1. Hero gauge ───────────────────────────────────────────────
        _HeroGauge(
          band: result.band,
          total: result.total,
          subtitle: result.subtitle,
        ),

        const SizedBox(height: 20),

        // ── 2. Four sub-bars ────────────────────────────────────────────
        _SectionHeader(
          eyebrow: 'The four EI skills',
          title: 'Your sub-scores',
          subtitle:
              'EI is a SKILL, not a fixed trait. Each of these can grow '
              'with practice — these scores are a snapshot of today.',
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
          decoration: BoxDecoration(
            color: tc.cardBackBg,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              for (final scaleId in EIScale.displayOrder)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: _SubScaleBar(
                    meta: kEIScaleMeta[scaleId]!,
                    score: result.subscaleScore(scaleId),
                    isStrongest:
                        !allSame && scaleId == result.strongestScaleId,
                    isGrowth: !allSame && scaleId == result.growthScaleId,
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // ── 3. Strongest — career-context insight ───────────────────────
        _SectionHeader(
          eyebrow: 'Where this shines',
          title: 'Your strongest: ${strongestMeta.shortName}',
          subtitle: strongestMeta.tagline,
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: tc.cardBackAccent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: tc.cardBackAccent.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(strongestMeta.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  careerInsightFor(result.strongestScaleId),
                  style: TextStyle(
                    color: tc.heading,
                    fontSize: 14.5,
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // ── 4. Growth area — concrete practice tips ─────────────────────
        if (!allSame && tips.isNotEmpty) ...[
          _SectionHeader(
            eyebrow: 'Where to grow',
            title: 'Practice: ${growthMeta.shortName}',
            subtitle: growthMeta.tagline,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: tc.cardBackBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final tip in tips)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 7, right: 10),
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: tc.cardBackAccent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            tip,
                            style: TextStyle(
                              color: tc.cardBackBody,
                              fontSize: 14,
                              height: 1.45,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],

        // ── 5. Action footer ────────────────────────────────────────────
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onContinue,
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('Save and continue'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onRetake,
            icon: const Icon(Icons.replay_rounded, size: 18),
            label: const Text('Retake the quiz'),
            style: OutlinedButton.styleFrom(
              foregroundColor: tc.heading,
              side: BorderSide(color: tc.heading.withValues(alpha: 0.5)),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            'Results are saved on this device only.',
            style: TextStyle(
              color: tc.heading.withValues(alpha: 0.7),
              fontSize: 11.5,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Hero — big circular total ────────────────────────────────────────────
class _HeroGauge extends StatelessWidget {
  const _HeroGauge({
    required this.band,
    required this.total,
    required this.subtitle,
  });

  final String band;
  final int total;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final pct = (total / 100).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
      decoration: BoxDecoration(
        color: tc.cardBackBg,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            width: 168,
            height: 168,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 168,
                  height: 168,
                  child: CircularProgressIndicator(
                    value: pct,
                    strokeWidth: 12,
                    backgroundColor:
                        tc.cardBackAccent.withValues(alpha: 0.22),
                    valueColor:
                        AlwaysStoppedAnimation<Color>(tc.cardBackAccent),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$total',
                      style: TextStyle(
                        color: tc.cardBackHeading,
                        fontSize: 50,
                        height: 1.0,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      'out of 100',
                      style: TextStyle(
                        color: tc.cardBackBody.withValues(alpha: 0.75),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: tc.cardBackAccent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              band,
              style: TextStyle(
                color: tc.cardBackBg,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: tc.cardBackBody,
              fontSize: 14,
              height: 1.45,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ── One sub-bar ──────────────────────────────────────────────────────────
class _SubScaleBar extends StatelessWidget {
  const _SubScaleBar({
    required this.meta,
    required this.score,
    required this.isStrongest,
    required this.isGrowth,
  });

  final EIScaleMeta meta;
  final int score;
  final bool isStrongest;
  final bool isGrowth;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final pct = (score / 100).clamp(0.0, 1.0);

    final accent = isStrongest
        ? tc.cardBackAccent
        : tc.cardBackAccent.withValues(alpha: 0.55);
    final labelWeight = isStrongest ? FontWeight.w800 : FontWeight.w700;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(meta.emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                meta.fullName,
                style: TextStyle(
                  color: tc.cardBackBody,
                  fontSize: 13.5,
                  fontWeight: labelWeight,
                ),
              ),
            ),
            if (isStrongest)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: tc.cardBackAccent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'STRONGEST',
                  style: TextStyle(
                    color: tc.cardBackBg,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              )
            else if (isGrowth)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: tc.cardBackBody.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'GROW',
                  style: TextStyle(
                    color: tc.cardBackBody,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            Text(
              '$score',
              style: TextStyle(
                color: tc.cardBackBody,
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Stack(
            children: [
              Container(
                height: 10,
                decoration: BoxDecoration(
                  color: tc.cardBackAccent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              FractionallySizedBox(
                widthFactor: pct,
                child: Container(
                  height: 10,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Section header — same shape as the strengths result view ─────────────
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: TextStyle(
              color: tc.heading.withValues(alpha: 0.7),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              color: tc.heading.withValues(alpha: 0.85),
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
