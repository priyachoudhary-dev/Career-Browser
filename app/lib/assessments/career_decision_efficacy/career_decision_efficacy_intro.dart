import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'career_decision_efficacy_items.dart';

/// Warm intro page for the CDMSE quiz. Three bullets, a peek at the five
/// themes, and a single "Start" CTA. No psychometric jargon.
class CareerDecisionEfficacyIntro extends StatelessWidget {
  const CareerDecisionEfficacyIntro({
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
            Text('Career readiness', style: tt.displaySmall),
            const SizedBox(height: 6),
            Text(
              'How ready you feel to choose a path \u2014 today.',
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
                    icon: Icons.psychology_alt_outlined,
                    title: 'It\u2019s a snapshot, not a verdict',
                    subtitle: 'Career confidence is a SKILL \u2014 it grows '
                        'with practice. This is just where you are right '
                        'now.',
                  ),
                  SizedBox(height: 14),
                  _Row(
                    icon: Icons.timer_outlined,
                    title: 'About 5 minutes',
                    subtitle: '25 short questions across 5 themes \u2014 '
                        'no right or wrong answers.',
                  ),
                  SizedBox(height: 14),
                  _Row(
                    icon: Icons.lock_outline_rounded,
                    title: 'Stays on your phone',
                    subtitle: 'Anonymous. Nothing leaves the app.',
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
                    "What you\u2019ll explore",
                    style: tt.titleMedium?.copyWith(color: tc.cardBackHeading),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Five everyday confidence skills that together make up '
                    "career decision-making. We'll measure each one and "
                    'show you which is your strongest \u2014 and which is '
                    'the easiest next step.',
                    style: TextStyle(
                      color: tc.cardBackBody.withValues(alpha: 0.9),
                      fontSize: 14.5,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final id in CdmseSubscale.displayOrder)
                        _ScalePeek(meta: kCdmseMeta[id]!),
                    ],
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
  const _Row({required this.icon, required this.title, required this.subtitle});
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

class _ScalePeek extends StatelessWidget {
  const _ScalePeek({required this.meta});
  final CdmseSubscaleMeta meta;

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
          Text(meta.emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text(
            meta.shortName,
            style: TextStyle(
              color: tc.cardBackBody.withValues(alpha: 0.9),
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
