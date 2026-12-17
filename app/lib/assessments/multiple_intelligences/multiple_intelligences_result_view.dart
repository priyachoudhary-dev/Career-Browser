// Result visualization for the Multiple Intelligences assessment.
//
// Sections:
//   1. Smaller caveat banner at the top (the same scientific caveat from
//      the intro screen, kept visible so the user always reads the result
//      with the right framing).
//   2. Headline + subtitle (e.g. "Interpersonal + Linguistic" /
//      "You learn best through people and language.").
//   3. Top-3 hero cards — each with the emoji, score, energising activities
//      paragraph, and 2–3 career/study hints.
//   4. Full 8-bar chart showing all intelligences 0–100, with the top 3
//      gently emphasised.
//   5. "Save and continue" CTA.
//
// Purely presentational — receives a ready-made [MultipleIntelligencesResult]
// and an `onSaveAndContinue` callback. The parent screen owns navigation +
// persistence.

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'multiple_intelligences_data.dart';
import 'multiple_intelligences_scoring.dart';

class MultipleIntelligencesResultView extends StatelessWidget {
  const MultipleIntelligencesResultView({
    super.key,
    required this.result,
    required this.onSaveAndContinue,
    required this.onRetake,
  });

  final MultipleIntelligencesResult result;
  final VoidCallback onSaveAndContinue;
  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        // ── 1. Caveat banner ──────────────────────────────────────────
        const _ResultCaveat(),

        const SizedBox(height: 18),

        // ── 2. Headline + subtitle ────────────────────────────────────
        Text(
          result.headline,
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(height: 4),
        Text(
          result.subtitle,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: tc.heading.withValues(alpha: 0.92),
                height: 1.45,
              ),
        ),

        const SizedBox(height: 18),

        // ── 3. Top-3 hero cards ───────────────────────────────────────
        _SectionEyebrow(
          eyebrow: 'YOUR STRONGEST INTELLIGENCES',
          title: 'Top three',
          subtitle:
              'These are the activities that tend to feel most natural and '
              'energising to you — lean into them.',
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < result.top3.length; i++) ...[
          _TopCard(
            rank: i + 1,
            info: kIntelligenceByKey[result.top3[i]],
            score: result.scores[result.top3[i]] ?? 0,
          ),
          const SizedBox(height: 12),
        ],

        const SizedBox(height: 4),

        // ── 4. Full 8-bar chart ───────────────────────────────────────
        _SectionEyebrow(
          eyebrow: 'THE FULL PICTURE',
          title: 'All eight intelligences',
          subtitle:
              "Bars show how strongly each one came through for you. Lower "
              "scores aren't 'weaknesses' — they're just currently quieter, "
              'with room to grow.',
        ),
        const SizedBox(height: 12),
        _FullChart(result: result),

        const SizedBox(height: 22),

        // ── 5. CTAs ───────────────────────────────────────────────────
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onSaveAndContinue,
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('Save and continue'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onRetake,
            icon: const Icon(Icons.replay_rounded, size: 16),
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
        const SizedBox(height: 12),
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

// ── Caveat banner shown above the result ───────────────────────────────────
class _ResultCaveat extends StatelessWidget {
  const _ResultCaveat();

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: tc.appBackgroundSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tc.heading.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: tc.heading.withValues(alpha: 0.92),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Treat this as a fun map of where you feel strong, not a measure '
              'of innate IQ. MI is a popular framework but is debated in '
              'academic psychology — these scores likely reflect interests + '
              'preferences more than separable cognitive abilities.',
              style: TextStyle(
                color: tc.heading.withValues(alpha: 0.95),
                fontSize: 12.5,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section eyebrow header ─────────────────────────────────────────────────
class _SectionEyebrow extends StatelessWidget {
  const _SectionEyebrow({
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
            eyebrow,
            style: TextStyle(
              color: tc.heading.withValues(alpha: 0.7),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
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

// ── Top-3 hero card ────────────────────────────────────────────────────────
class _TopCard extends StatelessWidget {
  const _TopCard({
    required this.rank,
    required this.info,
    required this.score,
  });

  final int rank;
  final IntelligenceInfo? info;
  final int score;

  @override
  Widget build(BuildContext context) {
    if (info == null) return const SizedBox.shrink();
    final i = info!;
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      decoration: BoxDecoration(
        color: tc.cardBackBg,
        borderRadius: BorderRadius.circular(tokens.shape.radiusLarge * 0.7),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(i.emoji, style: const TextStyle(fontSize: 36)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#$rank',
                      style: TextStyle(
                        color: tc.cardBackBody.withValues(alpha: 0.55),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                    Text(
                      i.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: tc.cardBackHeading,
                          ),
                    ),
                    Text(
                      i.description,
                      style: TextStyle(
                        color: tc.cardBackBody.withValues(alpha: 0.7),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              _ScorePill(score: score),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            i.energising,
            style: TextStyle(
              color: tc.cardBackBody.withValues(alpha: 0.92),
              fontSize: 14.5,
              height: 1.45,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: tc.cardBackAccent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 16,
                      color: tc.cardBackAccent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Career & study hints',
                      style: TextStyle(
                        color: tc.cardBackBody,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                for (final hint in i.careerHints)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 7, right: 8),
                          child: Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: tc.cardBackAccent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            hint,
                            style: TextStyle(
                              color: tc.cardBackBody,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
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

class _ScorePill extends StatelessWidget {
  const _ScorePill({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: tc.cardBackAccent,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$score',
        style: TextStyle(
          color: tc.cardBackBg,
          fontWeight: FontWeight.w800,
          fontSize: 13,
        ),
      ),
    );
  }
}

// ── Full 8-bar chart ───────────────────────────────────────────────────────
class _FullChart extends StatelessWidget {
  const _FullChart({required this.result});

  final MultipleIntelligencesResult result;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final top3 = result.top3.toSet();

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: tc.cardBackAccent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tc.cardBackAccent.withValues(alpha: 0.20)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < kIntelligences.length; i++)
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: i == 0 || i == kIntelligences.length - 1 ? 4 : 6,
              ),
              child: _IntelligenceBar(
                info: kIntelligences[i],
                score: result.scores[kIntelligences[i].key] ?? 0,
                isTop: top3.contains(kIntelligences[i].key),
              ),
            ),
        ],
      ),
    );
  }
}

class _IntelligenceBar extends StatelessWidget {
  const _IntelligenceBar({
    required this.info,
    required this.score,
    required this.isTop,
  });

  final IntelligenceInfo info;
  final int score;
  final bool isTop;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final pct = (score / 100).clamp(0.0, 1.0);
    final labelColor =
        isTop ? tc.heading : tc.heading.withValues(alpha: 0.78);
    final barFill = isTop
        ? tc.cardBackAccent
        : tc.cardBackAccent.withValues(alpha: 0.55);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 26,
          child: Text(info.emoji, style: const TextStyle(fontSize: 18)),
        ),
        SizedBox(
          width: 110,
          child: Text(
            info.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: labelColor,
              fontSize: 12.5,
              fontWeight: isTop ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              Container(
                height: 9,
                decoration: BoxDecoration(
                  color: tc.cardBackAccent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              FractionallySizedBox(
                widthFactor: pct,
                child: Container(
                  height: 9,
                  decoration: BoxDecoration(
                    color: barFill,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 30,
          child: Text(
            '$score',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: labelColor,
              fontSize: 12,
              fontFeatures: const [FontFeature.tabularFigures()],
              fontWeight: isTop ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
