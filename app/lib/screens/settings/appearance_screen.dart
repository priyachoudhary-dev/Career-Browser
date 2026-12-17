import 'package:flutter/material.dart';

import '../../data/appearance_store.dart';
import '../../theme/app_theme.dart';
import '../../theme/theme_config.dart';

/// Lets the user pick a light/dark/system appearance preference. The choice
/// is persisted via [AppearanceStore] and the entire app re-themes live —
/// no restart needed.
class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: SafeArea(
        child: ValueListenableBuilder<AppearanceMode>(
          valueListenable: AppearanceStore.instance.mode,
          builder: (context, mode, _) {
            return RadioGroup<AppearanceMode>(
              groupValue: mode,
              onChanged: (v) {
                if (v != null) AppearanceStore.instance.set(v);
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  _Header(),
                  const SizedBox(height: 14),
                  const _ModeTile(
                    mode: AppearanceMode.light,
                    title: 'Light',
                    subtitle: 'Bright magenta theme, dark text.',
                    icon: Icons.light_mode_rounded,
                  ),
                  const _ModeTile(
                    mode: AppearanceMode.dark,
                    title: 'Dark',
                    subtitle: 'Easier on the eyes at night.',
                    icon: Icons.dark_mode_rounded,
                  ),
                  const _ModeTile(
                    mode: AppearanceMode.system,
                    title: 'Follow system',
                    subtitle: 'Match your phone\'s setting automatically.',
                    icon: Icons.brightness_auto_rounded,
                  ),
                  const SizedBox(height: 20),
                  _PreviewCard(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose your look',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: tc.heading,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Switch between light and dark, or let the app follow your '
            'device\'s setting.',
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

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.mode,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final AppearanceMode mode;
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final radius = BorderRadius.circular(tokens.shape.radiusMedium + 4);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: tc.cardSurface,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () => AppearanceStore.instance.set(mode),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: tc.appBackground.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, color: tc.appBackground),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: tc.bodyOnPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: tc.bodyOnPrimary.withValues(alpha: 0.65),
                          fontSize: 12.5,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                Radio<AppearanceMode>(
                  value: mode,
                  activeColor: tc.appBackground,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final radius = BorderRadius.circular(tokens.shape.radiusLarge * 0.6);

    return Container(
      decoration: BoxDecoration(
        color: tc.cardSurface,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            offset: const Offset(0, 6),
            blurRadius: 16,
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PREVIEW',
            style: TextStyle(
              color: tc.bodyOnPrimary.withValues(alpha: 0.55),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Discover careers',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: tc.appBackgroundDeep,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'This is how a card heading looks in your selected appearance. '
            'Body text reads in the active theme\'s body colour.',
            style: TextStyle(
              color: tc.bodyOnPrimary.withValues(alpha: 0.85),
              fontSize: 13.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PreviewChip(label: 'Creativity', tc: tc),
              _PreviewChip(label: 'Curiosity', tc: tc),
              _PreviewChip(label: 'Empathy', tc: tc),
            ],
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.auto_awesome_rounded, size: 18),
              label: const Text('Sample action'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewChip extends StatelessWidget {
  const _PreviewChip({required this.label, required this.tc});
  final String label;
  final ThemeColors tc;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: tc.chipBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tc.cardBorder.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: tc.chipFg,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
