import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Friendly intro for the General Self-Efficacy Scale.
///
/// Three short bullets explain what self-efficacy is, the size of the
/// quiz, and that confidence is a *state* that can grow with experience.
class SelfEfficacyIntroView extends StatelessWidget {
  const SelfEfficacyIntroView({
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
          const Text('💪', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 8),
          Text(
            'How sure are you that you can?',
            style: text.displaySmall?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 10),
          Text(
            "Self-efficacy is your gut sense that — when life hands you "
            'something hard — you can probably figure it out. It is one of '
            "the strongest predictors of whether people start, persist with, "
            'and finish challenging things in their career and life.',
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
          const _Bullet(
            emoji: '🧭',
            title: 'A quick snapshot',
            body: 'Ten short statements about how you tend to handle '
                'problems and unexpected events.',
          ),
          const _Bullet(
            emoji: '⏱️',
            title: 'Under two minutes',
            body: 'No right or wrong answers — just pick whichever feels '
                'closest to how you really are right now.',
          ),
          const _Bullet(
            emoji: '🌱',
            title: 'A state, not a trait',
            body: "Confidence grows with experience. Whatever your score "
                'today, you can build it through small wins, role models '
                'and kinder self-talk.',
          ),
          const SizedBox(height: 18),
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
            'Items: General Self-Efficacy Scale (Schwarzer & Jerusalem, '
            '1995). Free for non-commercial research and education.',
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
        _Pill(icon: Icons.schedule_rounded, label: '~2 minutes'),
        SizedBox(width: 10),
        _Pill(icon: Icons.format_list_numbered_rounded, label: '10 questions'),
        SizedBox(width: 10),
        _Pill(icon: Icons.bolt_rounded, label: '4-point scale'),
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
          Text(
            label,
            style: TextStyle(
              color: tc.heading,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({
    required this.emoji,
    required this.title,
    required this.body,
  });

  final String emoji;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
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
                Text(
                  title,
                  style: TextStyle(
                    color: tc.heading,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  body,
                  style: TextStyle(
                    color: tc.heading.withValues(alpha: 0.82),
                    fontSize: 13,
                    height: 1.35,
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
