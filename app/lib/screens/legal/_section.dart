import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Plain-text data class for a single titled section of a legal document.
class LegalSection {
  const LegalSection({required this.heading, required this.body});

  final String heading;

  /// Multi-paragraph body. Split on blank lines (`\n\n`). Bullets can be
  /// written inline using `• ` at the start of a line.
  final String body;
}

/// Standard layout used by every legal/policy document screen in the app.
///
/// Renders an [AppBar] with the document [title], a muted "Last updated"
/// line, the supplied [sections] separated by quiet dividers with a brand
/// magenta underline on each heading, and a footer crediting the publisher.
///
/// Any extra interactive widgets (e.g. the "View open-source licenses"
/// button in Acknowledgements) can be passed via [extras] and are rendered
/// between the last section and the footer.
class LegalScaffold extends StatelessWidget {
  const LegalScaffold({
    super.key,
    required this.title,
    required this.lastUpdated,
    required this.sections,
    this.intro,
    this.extras = const <Widget>[],
  });

  final String title;
  final String lastUpdated;
  final List<LegalSection> sections;

  /// Optional plain-text paragraph rendered above the first section. Useful
  /// for a one-line "plain English summary" on top of dense documents.
  final String? intro;

  final List<Widget> extras;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final shape = tokens.shape;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(shape.radiusLarge),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
              width: shape.borderWidth,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Last updated: $lastUpdated',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: tc.bodyOnPrimary.withValues(alpha: 0.65),
                  fontStyle: FontStyle.italic,
                ),
              ),
              if (intro != null) ...[
                const SizedBox(height: 14),
                Text(
                  intro!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: tc.bodyOnPrimary,
                    fontWeight: FontWeight.w600,
                    height: 1.55,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              for (var i = 0; i < sections.length; i++) ...[
                _SectionView(section: sections[i]),
                if (i < sections.length - 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Divider(
                      color: tc.bodyOnPrimary.withValues(alpha: 0.14),
                      height: 1,
                    ),
                  ),
              ],
              if (extras.isNotEmpty) ...[
                const SizedBox(height: 24),
                ...extras,
              ],
              const SizedBox(height: 28),
              Divider(
                color: tc.bodyOnPrimary.withValues(alpha: 0.14),
                height: 1,
              ),
              const SizedBox(height: 14),
              Text(
                '© Cinute InfoMedia · support@cinuteinfomedia.com',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: tc.bodyOnPrimary.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionView extends StatelessWidget {
  const _SectionView({required this.section});

  final LegalSection section;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final shape = tokens.shape;
    final theme = Theme.of(context);
    final paragraphs = section.body.split('\n\n');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          section.heading,
          style: theme.textTheme.titleLarge?.copyWith(
            color: tc.bodyOnPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 3,
          width: 48,
          decoration: BoxDecoration(
            color: tc.appBackground,
            borderRadius: BorderRadius.circular(shape.radiusSmall),
          ),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < paragraphs.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          Text(
            paragraphs[i],
            style: theme.textTheme.bodyMedium?.copyWith(
              color: tc.bodyOnPrimary,
              fontSize: 14.5,
              height: 1.6,
            ),
          ),
        ],
      ],
    );
  }
}
