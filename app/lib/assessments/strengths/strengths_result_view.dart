// Result visualization for the Character Strengths assessment.
//
// Renders three sections, in order:
//   1. "Your signature strengths" — five large cards, one per top-5 strength.
//   2. "All your strengths" — every strength grouped by virtue, with a small
//      horizontal bar. Subdued so the signature five stay the headline.
//   3. "Careers where these shine" — 3-5 bullets derived from the signature
//      strengths.
//
// The widget is purely presentational — it receives a [StrengthsResult] and
// an `onRetake` callback. The parent screen owns navigation + persistence.

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'strengths_data.dart';
import 'strengths_scoring.dart';

class StrengthsResultView extends StatelessWidget {
  const StrengthsResultView({
    super.key,
    required this.result,
    required this.onRetake,
  });

  final StrengthsResult result;
  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final lesserNames = result.lesser
        .map((k) => kStrengthByKey[k]?.name)
        .whereType<String>()
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        // ── 1. Signature strengths ──────────────────────────────────────
        _SectionHeader(
          eyebrow: result.headline,
          title: 'Your signature strengths',
          subtitle:
              'These five are the most natural to you. They tend to feel '
              'energising rather than draining — lean into them.',
        ),
        const SizedBox(height: 12),
        ...result.signature.map(
          (key) {
            final info = kStrengthByKey[key];
            if (info == null) return const SizedBox.shrink();
            final score = result.scores[key] ?? 0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _SignatureCard(info: info, score: score),
            );
          },
        ),

        const SizedBox(height: 12),

        // ── 2. All 24 strengths, grouped by virtue ──────────────────────
        _SectionHeader(
          eyebrow: 'The full picture',
          title: 'All 24 strengths',
          subtitle:
              "Everyone has all 24 — yours just show up in different "
              'amounts. Bars show how strongly each one came through.',
        ),
        const SizedBox(height: 12),
        for (final virtue in StrengthVirtue.values)
          _VirtueBlock(
            virtue: virtue,
            strengths: kStrengthsByVirtue[virtue] ?? const [],
            scores: result.scores,
            signature: result.signature.toSet(),
          ),

        const SizedBox(height: 8),

        // ── 3. Career hints ─────────────────────────────────────────────
        _SectionHeader(
          eyebrow: 'Where these shine',
          title: 'Careers where you might thrive',
          subtitle:
              'Rough hints based on your top strengths — not a verdict. '
              'Use them as starting points to explore.',
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          decoration: BoxDecoration(
            color: tc.cardBackBg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final hint in result.careerHints)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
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
                          hint,
                          style: TextStyle(
                            color: tc.cardBackBody,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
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

        // ── Lesser strengths — positively framed ────────────────────────
        if (lesserNames.isNotEmpty)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: tc.cardBackAccent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: tc.cardBackAccent.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your quieter strengths',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: tc.heading,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${lesserNames.join(', ')} show up more softly for you — '
                  "and that's okay. They're places where you might lean on "
                  "people whose signature includes them.",
                  style: TextStyle(
                    color: tc.heading.withValues(alpha: 0.92),
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 24),

        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onRetake,
            icon: const Icon(Icons.replay_rounded, size: 18),
            label: const Text('Retake the quiz'),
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

// ── Section header ────────────────────────────────────────────────────────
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
      padding: const EdgeInsets.only(top: 16, bottom: 4),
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

// ── Signature strength card ───────────────────────────────────────────────
class _SignatureCard extends StatelessWidget {
  const _SignatureCard({required this.info, required this.score});

  final StrengthInfo info;
  final double score;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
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
              Text(info.emoji, style: const TextStyle(fontSize: 34)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.name,
                      style:
                          Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: tc.cardBackHeading,
                              ),
                    ),
                    Text(
                      info.virtue.label,
                      style: TextStyle(
                        color: tc.cardBackBody.withValues(alpha: 0.55),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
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
            info.definition,
            style: TextStyle(
              color: tc.cardBackBody.withValues(alpha: 0.92),
              fontSize: 14.5,
              height: 1.45,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            decoration: BoxDecoration(
              color: tc.cardBackAccent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline,
                    size: 16, color: tc.cardBackAccent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    info.inPractice,
                    style: TextStyle(
                      color: tc.cardBackBody,
                      fontSize: 13,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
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

class _ScorePill extends StatelessWidget {
  const _ScorePill({required this.score});
  final double score;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tc.cardBackAccent,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        score.toStringAsFixed(1),
        style: TextStyle(
          color: tc.cardBackBg,
          fontWeight: FontWeight.w800,
          fontSize: 13,
        ),
      ),
    );
  }
}

// ── Virtue block (chart of strengths within one virtue) ───────────────────
class _VirtueBlock extends StatelessWidget {
  const _VirtueBlock({
    required this.virtue,
    required this.strengths,
    required this.scores,
    required this.signature,
  });

  final StrengthVirtue virtue;
  final List<StrengthInfo> strengths;
  final Map<String, double> scores;
  final Set<String> signature;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: tc.cardBackAccent.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: tc.cardBackAccent.withValues(alpha: 0.18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              virtue.label,
              style: TextStyle(
                color: tc.heading,
                fontWeight: FontWeight.w700,
                fontSize: 14,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 8),
            for (final s in strengths)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: _StrengthBar(
                  info: s,
                  score: scores[s.key] ?? 0,
                  isSignature: signature.contains(s.key),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StrengthBar extends StatelessWidget {
  const _StrengthBar({
    required this.info,
    required this.score,
    required this.isSignature,
  });

  final StrengthInfo info;
  final double score;
  final bool isSignature;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final pct = ((score - 1) / 4).clamp(0.0, 1.0);

    final labelColor = isSignature
        ? tc.heading
        : tc.heading.withValues(alpha: 0.78);
    final barFill = isSignature
        ? tc.cardBackAccent
        : tc.cardBackAccent.withValues(alpha: 0.55);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 24,
          child: Text(info.emoji, style: const TextStyle(fontSize: 16)),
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
              fontWeight: isSignature ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: tc.cardBackAccent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              FractionallySizedBox(
                widthFactor: pct,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: barFill,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 30,
          child: Text(
            score.toStringAsFixed(1),
            textAlign: TextAlign.right,
            style: TextStyle(
              color: labelColor,
              fontSize: 12,
              fontFeatures: const [FontFeature.tabularFigures()],
              fontWeight: isSignature ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
