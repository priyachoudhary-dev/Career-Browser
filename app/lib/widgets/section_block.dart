import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

/// Titled section with markdown body, used throughout the detail page.
class SectionBlock extends StatelessWidget {
  const SectionBlock({
    super.key,
    required this.title,
    required this.icon,
    this.markdown,
    this.child,
  }) : assert(markdown != null || child != null,
            'Pass either markdown or child');

  final String title;
  final IconData icon;
  final String? markdown;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final t = tokens.typography;
    final scheme = Theme.of(context).colorScheme;
    final markdownFont = GoogleFonts.getFont(
      t.fontFamily,
      fontSize: 15 * t.scale,
      height: 1.55,
      color: tc.detailBody,
    );
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(tokens.shape.radiusMedium + 4),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: tc.detailSectionAccent, size: 22),
              const SizedBox(width: 10),
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: tc.detailHeading,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (markdown?.trim().isNotEmpty ?? false)
            MarkdownBody(
              data: markdown!,
              styleSheet: MarkdownStyleSheet(
                p: markdownFont,
                listBullet: markdownFont,
                strong: markdownFont.copyWith(fontWeight: FontWeight.w700),
                h3: GoogleFonts.getFont(t.fontFamily,
                    fontSize: 17 * t.scale,
                    fontWeight: t.headingFw,
                    color: tc.detailHeading),
                h2: GoogleFonts.getFont(t.fontFamily,
                    fontSize: 18 * t.scale,
                    fontWeight: t.headingFw,
                    color: tc.detailHeading),
                h1: GoogleFonts.getFont(t.fontFamily,
                    fontSize: 20 * t.scale,
                    fontWeight: t.headingFw,
                    color: tc.detailHeading),
              ),
            ),
          ?child,
        ],
      ),
    );
  }
}

/// Compact list of pill-shaped chips.
class ChipWrap extends StatelessWidget {
  const ChipWrap({super.key, required this.items});
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items
          .map((s) => Chip(label: Text(s), visualDensity: VisualDensity.compact))
          .toList(),
    );
  }
}
