import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Friendly intro screen for the Growth Mindset + Locus of Control quiz.
///
/// Frames the test as "two questions about how you see the world" and
/// explains both ideas in plain teen-friendly language. Three bullets,
/// time/length pills, and a single Start CTA.
class GrowthMindsetIntroView extends StatelessWidget {
  const GrowthMindsetIntroView({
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
          const Text('🌳', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 8),
          Text(
            'How do you see the world?',
            style: text.displaySmall?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 10),
          Text(
            'Two short questions sit underneath every big choice you make: '
            "Can people grow? And who actually steers what happens? "
            "How you answer shapes the careers — and the life — you go "
            "after.",
            style: text.bodyLarge?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 22),
          const _MetaChips(),
          const SizedBox(height: 22),
          Text(
            'What this measures',
            style: text.titleLarge?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 12),
          _IdeaTile(
            emoji: '🌱',
            title: 'Growth mindset',
            body: 'Do you see ability — at maths, art, sport, anything — '
                'as something you build with effort? Or as a fixed gift '
                "you either have or don't?",
          ),
          _IdeaTile(
            emoji: '🎯',
            title: 'Locus of control',
            body: "When good (or bad) things happen, do you feel mostly in "
                "the driver's seat? Or mostly along for the ride?",
          ),
          _IdeaTile(
            emoji: '🤝',
            title: 'How they combine',
            body: "Together they map four ways of facing the future. Every "
                "quadrant has a strength — and a clear next step.",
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
            'Inspired by Dweck (2006), Mindset, and Rotter (1966), '
            'Generalized expectancies for internal versus external '
            'control of reinforcement. Items are original, written for teens.',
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
  const _MetaChips();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        _Pill(icon: Icons.schedule_rounded, label: '~3 minutes'),
        SizedBox(width: 10),
        _Pill(icon: Icons.format_list_numbered_rounded, label: '12 questions'),
        SizedBox(width: 10),
        _Pill(icon: Icons.psychology_alt_rounded, label: '2 ideas'),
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

class _IdeaTile extends StatelessWidget {
  const _IdeaTile({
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
        crossAxisAlignment: CrossAxisAlignment.start,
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
                const SizedBox(height: 2),
                Text(
                  body,
                  style: TextStyle(
                    color: tc.heading.withValues(alpha: 0.82),
                    fontSize: 13.5,
                    height: 1.4,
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
