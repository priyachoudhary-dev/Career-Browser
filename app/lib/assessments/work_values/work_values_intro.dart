import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'work_values_items.dart';

/// Friendly intro shown before the Work Values quiz starts. Three short
/// bullets — purpose, time, privacy — and a peek at the six scales so the
/// user knows what's coming.
class WorkValuesIntro extends StatelessWidget {
  const WorkValuesIntro({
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
            Text('Work values', style: tt.displaySmall),
            const SizedBox(height: 6),
            Text(
              'What kind of work LIFE do you actually want?',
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
                    icon: Icons.explore_outlined,
                    title: 'Find what really drives you',
                    subtitle:
                        'Six big work values — we\u2019ll surface your top '
                        'three so you can pick paths that fit.',
                  ),
                  const SizedBox(height: 14),
                  _Row(
                    icon: Icons.timer_outlined,
                    title: 'About 5 minutes',
                    subtitle:
                        '${kWorkValueItems.length} short statements, no '
                        'right or wrong answers.',
                  ),
                  const SizedBox(height: 14),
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
                    'The six values',
                    style: tt.titleMedium?.copyWith(color: tc.cardBackHeading),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Decades of work-psychology research point to six broad '
                    'things people care about in a job. Different jobs '
                    'optimise for different ones — and so do different '
                    'people. Knowing your top three makes it easier to '
                    'choose paths that won\u2019t feel hollow later.',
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
                      for (final s in kWorkValueScales)
                        _ValuePeek(emoji: s.emoji, label: s.name),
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

class _ValuePeek extends StatelessWidget {
  const _ValuePeek({required this.emoji, required this.label});
  final String emoji;
  final String label;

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
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: tc.cardBackBody.withValues(alpha: 0.92),
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
