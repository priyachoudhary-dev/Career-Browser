import 'package:flutter/material.dart';

import '../../data/badge_store.dart';
import '../../data/streak_store.dart';
import '../../theme/app_theme.dart';
import '../../theme/theme_config.dart';

/// Grid of every shipped badge — earned tiles use the brand magenta and a
/// subtle emboss; locked tiles dim out with an outline lock icon.
class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Badges')),
      body: SafeArea(
        child: ValueListenableBuilder<int>(
          valueListenable: BadgeStore.instance.revision,
          builder: (context, _, _) {
            final earned = BadgeStore.instance.earned;
            return ValueListenableBuilder<int>(
              valueListenable: StreakStore.instance.revision,
              builder: (context, _, _) {
                final tc = AppTokens.of(context).colors;
                final streak = StreakStore.instance.currentStreak();
                final longest = StreakStore.instance.longestStreak();

                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: _StreakHeader(
                          current: streak,
                          longest: longest,
                          earnedCount: earned.length,
                          totalCount: kBadgeCatalogue.length,
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.78,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, i) {
                            final def = kBadgeCatalogue[i];
                            final isEarned = earned.contains(def.id);
                            return _BadgeTile(
                              def: def,
                              earned: isEarned,
                              onTap: () => _showSheet(context, def, isEarned, tc),
                            );
                          },
                          childCount: kBadgeCatalogue.length,
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _showSheet(
    BuildContext context,
    BadgeDef def,
    bool earned,
    ThemeColors tc,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: tc.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: earned
                            ? tc.appBackground
                            : tc.bodyOnPrimary.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        earned ? def.icon : Icons.lock_outline_rounded,
                        color: earned
                            ? tc.heading
                            : tc.bodyOnPrimary.withValues(alpha: 0.55),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            def.label,
                            style: TextStyle(
                              color: tc.bodyOnPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            earned ? 'Earned' : 'Locked',
                            style: TextStyle(
                              color: earned
                                  ? tc.appBackground
                                  : tc.bodyOnPrimary.withValues(alpha: 0.55),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  def.description,
                  style: TextStyle(
                    color: tc.bodyOnPrimary.withValues(alpha: 0.85),
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StreakHeader extends StatelessWidget {
  const _StreakHeader({
    required this.current,
    required this.longest,
    required this.earnedCount,
    required this.totalCount,
  });

  final int current;
  final int longest;
  final int earnedCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tc.cardSurface,
        borderRadius: BorderRadius.circular(tokens.shape.radiusLarge * 0.55),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatBlock(
              icon: Icons.local_fire_department_rounded,
              label: 'Current streak',
              value: current == 0 ? '—' : '$current ${current == 1 ? 'day' : 'days'}',
              tc: tc,
            ),
          ),
          Container(
            width: 1,
            height: 36,
            color: tc.bodyOnPrimary.withValues(alpha: 0.12),
          ),
          Expanded(
            child: _StatBlock(
              icon: Icons.emoji_events_rounded,
              label: 'Longest',
              value: longest == 0 ? '—' : '$longest',
              tc: tc,
            ),
          ),
          Container(
            width: 1,
            height: 36,
            color: tc.bodyOnPrimary.withValues(alpha: 0.12),
          ),
          Expanded(
            child: _StatBlock(
              icon: Icons.workspace_premium_rounded,
              label: 'Badges',
              value: '$earnedCount / $totalCount',
              tc: tc,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.icon,
    required this.label,
    required this.value,
    required this.tc,
  });

  final IconData icon;
  final String label;
  final String value;
  final ThemeColors tc;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: tc.appBackground, size: 22),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: tc.bodyOnPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: tc.bodyOnPrimary.withValues(alpha: 0.55),
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({
    required this.def,
    required this.earned,
    required this.onTap,
  });

  final BadgeDef def;
  final bool earned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final radius = BorderRadius.circular(tokens.shape.radiusLarge * 0.55);

    final bg = earned ? tc.appBackground : tc.cardSurface;
    final fg = earned ? tc.heading : tc.bodyOnPrimary.withValues(alpha: 0.45);
    final iconBg = earned
        ? tc.heading.withValues(alpha: 0.16)
        : tc.bodyOnPrimary.withValues(alpha: 0.06);
    final lockTint = tc.bodyOnPrimary.withValues(alpha: 0.35);

    return Material(
      color: bg,
      borderRadius: radius,
      elevation: earned ? 2 : 0,
      shadowColor: earned ? Colors.black.withValues(alpha: 0.25) : null,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: earned
                ? null
                : Border.all(
                    color: tc.bodyOnPrimary.withValues(alpha: 0.18),
                    width: 1.2,
                  ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  earned ? def.icon : Icons.lock_outline_rounded,
                  size: 28,
                  color: earned ? fg : lockTint,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                def.label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
