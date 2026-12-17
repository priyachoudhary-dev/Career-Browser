import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Warm intro screen for the Grit assessment.
///
/// Frames grit as a useful lens — not a virtue test. Three bullet
/// teasers explain what grit is, how long the quiz takes, and that high
/// AND low scores both reveal real strengths.
class GritIntroView extends StatelessWidget {
  const GritIntroView({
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
          const Text('🔥', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 8),
          Text(
            'How gritty are you?',
            style: text.displaySmall?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 10),
          Text(
            'Grit is the mix of long-term passion and day-to-day '
            'follow-through. People who are gritty stick with goals '
            'across years — even when things stop being fun.',
            style: text.bodyLarge?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 10),
          Text(
            "There's no right answer here. High grit helps you finish big "
            'goals. Low grit usually means you\'re still exploring — and '
            'that curiosity is itself a strength.',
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
            title: 'What grit really is',
            body: 'A 2-part trait: how steady your passions stay, and '
                'how hard you push through setbacks.',
          ),
          const _Bullet(
            emoji: '⏱️',
            title: '12 questions, about 3 minutes',
            body: 'One short statement at a time. Tap how much it sounds '
                'like you and the next one slides in.',
          ),
          const _Bullet(
            emoji: '🤝',
            title: 'High or low — both are useful',
            body: 'Gritty people finish big things. Less-gritty people '
                'often explore more widely. Each comes with its own gifts.',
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
            'Based on the Short Grit Scale framework '
            '(Duckworth & Quinn, 2009). Items below are original '
            'adaptations, not the copyrighted Grit-S wording.',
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
        _Pill(icon: Icons.schedule_rounded, label: '~3 minutes'),
        SizedBox(width: 10),
        _Pill(icon: Icons.format_list_numbered_rounded, label: '12 questions'),
        SizedBox(width: 10),
        _Pill(icon: Icons.local_fire_department_rounded, label: '2 parts'),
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
                Text(title,
                    style: TextStyle(
                      color: tc.heading,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    )),
                Text(body,
                    style: TextStyle(
                      color: tc.heading.withValues(alpha: 0.78),
                      fontSize: 13,
                      height: 1.35,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
