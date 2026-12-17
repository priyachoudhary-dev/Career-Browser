import 'package:flutter/material.dart';

import '../data/streak_store.dart';
import '../screens/engagement/badges_screen.dart';
import '../theme/app_theme.dart';

/// Compact pill: 🔥 + "5-day streak". Tapping opens [BadgesScreen]. When
/// the streak reaches 7+ it gently pulses to celebrate without feeling
/// like a casino.
class StreakChip extends StatefulWidget {
  const StreakChip({super.key});

  @override
  State<StreakChip> createState() => _StreakChipState();
}

class _StreakChipState extends State<StreakChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: StreakStore.instance.revision,
      builder: (context, _, _) {
        final tc = AppTokens.of(context).colors;
        final streak = StreakStore.instance.currentStreak();
        final shouldPulse = streak >= 7;

        final pill = _Pill(streak: streak, bg: tc.cardSurface, fg: tc.appBackground);

        Widget content = pill;
        if (shouldPulse) {
          content = AnimatedBuilder(
            animation: _pulse,
            builder: (context, child) {
              final t = _pulse.value;
              final scale = 1.0 + (0.04 * t);
              return Transform.scale(scale: scale, child: child);
            },
            child: pill,
          );
        }

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BadgesScreen()),
              );
            },
            child: content,
          ),
        );
      },
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.streak, required this.bg, required this.fg});

  final int streak;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    final label = streak <= 0
        ? 'Start a streak'
        : '$streak-day streak';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🔥', style: TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
