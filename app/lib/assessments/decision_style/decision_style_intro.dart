import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'decision_style_items.dart';

/// Warm, low-pressure intro to the GDMS quiz. Sets the frame: every style
/// is normal, this is about your blend, no style is bad.
class DecisionStyleIntro extends StatelessWidget {
  const DecisionStyleIntro({
    super.key,
    required this.onStart,
    required this.hasPreviousResult,
  });

  final VoidCallback onStart;
  final bool hasPreviousResult;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final tt = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Decision style', style: tt.displaySmall),
            const SizedBox(height: 6),
            Text(
              'How do you tend to make important choices?',
              style: tt.titleLarge?.copyWith(
                color: tc.heading.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 22),

            _InfoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Row(
                    icon: Icons.diversity_3_rounded,
                    title: 'Everyone uses all five',
                    subtitle: 'Rational, intuitive, dependent, avoidant, '
                        'spontaneous \u2014 this quiz finds your blend, '
                        'not a single label.',
                  ),
                  const SizedBox(height: 14),
                  _Row(
                    icon: Icons.favorite_outline_rounded,
                    title: 'No style is bad',
                    subtitle: 'Each one is the right move in some '
                        'situations \u2014 context matters more than the '
                        'label.',
                  ),
                  const SizedBox(height: 14),
                  _Row(
                    icon: Icons.timer_outlined,
                    title: 'About 5 minutes',
                    subtitle: '${kDecisionStyleItems.length} short '
                        'questions across 5 pages. Stays on your phone.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            _InfoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'The five styles',
                    style: tt.titleMedium?.copyWith(color: tc.cardBackHeading),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in kDecisionStyleDisplayOrder)
                        _StylePeek(meta: metaFor(s)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Based on Scott & Bruce\u2019s General Decision-Making '
                    'Style framework (1995). We highlight your top two as '
                    'your dominant blend.',
                    style: TextStyle(
                      color: tc.cardBackBody.withValues(alpha: 0.78),
                      fontSize: 12.5,
                      height: 1.45,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onStart,
                icon: Icon(
                  hasPreviousResult
                      ? Icons.replay_rounded
                      : Icons.play_arrow_rounded,
                ),
                label: Text(hasPreviousResult ? 'Take it again' : 'Start'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: tc.cardBackAccent.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: tc.cardBackAccent, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: tc.cardBackHeading,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: tc.cardBackBody.withValues(alpha: 0.78),
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: tokens.colors.cardBackBg,
        borderRadius: BorderRadius.circular(tokens.shape.radiusLarge * 0.6),
      ),
      child: child,
    );
  }
}

class _StylePeek extends StatelessWidget {
  const _StylePeek({required this.meta});
  final DecisionStyleMeta meta;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tc.cardBackAccent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(meta.icon, size: 14, color: tc.cardBackAccent),
          const SizedBox(width: 6),
          Text(
            meta.name,
            style: TextStyle(
              color: tc.cardBackHeading,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
