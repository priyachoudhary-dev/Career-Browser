import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'big_five_items.dart';

/// Friendly intro screen for the Big Five assessment.
///
/// Explains in plain language what the test measures, why it matters, and
/// how long it takes. Frames every trait as a strength.
class BigFiveIntroView extends StatelessWidget {
  const BigFiveIntroView({
    super.key,
    required this.onStart,
    required this.hasPreviousResult,
  });

  final VoidCallback onStart;
  final bool hasPreviousResult;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text('🌱', style: const TextStyle(fontSize: 56)),
          const SizedBox(height: 8),
          Text(
            'Get to know yourself',
            style: text.displaySmall?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 10),
          Text(
            "Psychologists have found that most of how people think, feel "
            'and act lines up along five big traits. This test measures '
            "each one with 50 short statements about you.",
            style: text.bodyLarge?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 10),
          Text(
            "There are no right or wrong answers. None of the five traits "
            'is "good" or "bad" — every score is a strength in some kind '
            'of work, friendship and life.',
            style: text.bodyLarge?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 22),
          _MetaChips(),
          const SizedBox(height: 22),
          Text(
            "What you'll see",
            style: text.titleLarge?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 10),
          ...BigFiveScale.displayOrder.map((id) {
            final m = kBigFiveMeta[id]!;
            return _TraitTeaser(emoji: m.emoji, name: m.friendlyName,
                tagline: m.tagline);
          }),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: tc.heading.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: tc.heading.withValues(alpha: 0.18),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lock_outline_rounded,
                    size: 18, color: tc.heading.withValues(alpha: 0.85)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Your answers stay on this phone. Nothing is sent to '
                    'a server.',
                    style: text.bodyMedium?.copyWith(
                      color: tc.heading.withValues(alpha: 0.92),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onStart,
              icon: Icon(hasPreviousResult
                  ? Icons.replay_rounded
                  : Icons.play_arrow_rounded),
              label: Text(hasPreviousResult ? 'Retake the quiz' : 'Start'),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Items: IPIP Big-Five Factor Markers (Goldberg, 1992). '
            'Public domain.',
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

class _MetaChips extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        _Pill(icon: Icons.schedule_rounded, label: '~7 minutes'),
        SizedBox(width: 10),
        _Pill(icon: Icons.format_list_numbered_rounded, label: '50 questions'),
        SizedBox(width: 10),
        _Pill(icon: Icons.psychology_alt_rounded, label: '5 traits'),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tc.heading.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: tc.heading),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                color: tc.heading,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              )),
        ],
      ),
    );
  }
}

class _TraitTeaser extends StatelessWidget {
  const _TraitTeaser({
    required this.emoji,
    required this.name,
    required this.tagline,
  });

  final String emoji;
  final String name;
  final String tagline;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tc.heading.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: TextStyle(
                      color: tc.heading,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    )),
                Text(tagline,
                    style: TextStyle(
                      color: tc.heading.withValues(alpha: 0.78),
                      fontSize: 13,
                      height: 1.3,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
