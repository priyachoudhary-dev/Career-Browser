import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '_section.dart';

/// Citations for the public-domain instruments adapted in the quizzes plus
/// credits for fonts, libraries, and infrastructure.
class AcknowledgementsScreen extends StatelessWidget {
  const AcknowledgementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LegalScaffold(
      title: 'Acknowledgements',
      lastUpdated: '13 June 2026',
      intro:
          'Career Browser stands on a lot of other people\'s shoulders. This '
          'page lists the academic instruments, libraries, fonts, and '
          'services we depend on, and links to the full open-source licence '
          'list.',
      sections: const [
        LegalSection(
          heading: 'Public-domain assessment instruments',
          body:
              'We gratefully acknowledge the authors of the public-domain '
              'and openly-licensed instruments adapted in the app:\n\n'
              '• O*NET Interest Profiler — US Department of Labor, '
              'Employment and Training Administration (public domain).\n\n'
              '• International Personality Item Pool (IPIP) — Lewis R. '
              'Goldberg and collaborators (public domain).\n\n'
              '• IPIP-VIA — public-domain adaptation of the VIA framework '
              'distributed via the IPIP.\n\n'
              '• General Self-Efficacy Scale — Schwarzer, R. & Jerusalem, M. '
              '(1995); free for non-commercial use.\n\n'
              '• Short Grit Scale (Grit-S) — Duckworth, A. L. & Quinn, P. D. '
              '(2009). Development and validation of the Short Grit Scale '
              '(Grit-S). Journal of Personality Assessment, 91(2), 166-174.\n\n'
              '• General Decision-Making Style — Scott, S. G. & Bruce, R. A. '
              '(1995). Decision-making style: The development and assessment '
              'of a new measure. Educational and Psychological Measurement, '
              '55(5), 818-831.\n\n'
              '• Self-Report Emotional Intelligence Test — Schutte, N. S., '
              'Malouff, J. M., Hall, L. E., Haggerty, D. J., Cooper, J. T., '
              'Golden, C. J., & Dornheim, L. (1998). Personality and '
              'Individual Differences, 25(2), 167-177.',
        ),
        LegalSection(
          heading: 'Frameworks for which we authored original items',
          body:
              'For the following copyrighted or proprietary frameworks we '
              'did NOT reproduce protected items. Instead we authored '
              'original items in the spirit of the framework and we '
              'gratefully credit the underlying authors:\n\n'
              '• Mindset — Dweck, C. S. (2006). Mindset: The New Psychology '
              'of Success. Random House.\n\n'
              '• Locus of Control — Rotter, J. B. (1966). Generalized '
              'expectancies for internal versus external control of '
              'reinforcement. Psychological Monographs, 80(1), 1-28.\n\n'
              '• Theory of Multiple Intelligences — Gardner, H. (1983). '
              'Frames of Mind: The Theory of Multiple Intelligences. Basic '
              'Books.\n\n'
              '• Career Decision-Making Self-Efficacy framework — Betz, N. '
              'E., Klein, K. L., & Taylor, K. M. (1996). Evaluation of a '
              'short form of the Career Decision-Making Self-Efficacy Scale. '
              'Journal of Career Assessment, 4(1), 47-57. Our items are '
              'original.\n\n'
              '• Work Values framework — drawn from Donald E. Super\'s Work '
              'Importance Study and the O*NET Work Values categories. Our '
              'items are original.',
        ),
        LegalSection(
          heading: 'Scoring notes',
          body:
              'Scoring conventions follow the published guidance for each '
              'instrument where one exists, and our own straightforward '
              'mean-of-Likert approach where one does not. Scores are '
              'displayed as bands ("high / moderate / low") rather than '
              'norm-referenced percentiles, because the app population is '
              'self-selected and we do not have normative data on it.',
        ),
        LegalSection(
          heading: 'Fonts',
          body:
              'The app uses Outfit and other typefaces served through Google '
              'Fonts under the SIL Open Font Licence 1.1. Credit to the '
              'respective type designers and to the Google Fonts team for '
              'distribution.',
        ),
        LegalSection(
          heading: 'Open-source libraries',
          body:
              'Career Browser is built on the Flutter framework and uses a '
              'number of community packages. The full list of open-source '
              'licences — including Flutter, Material Components, '
              'shared_preferences, http, google_fonts, cached_network_image, '
              'flutter_markdown, and others — is bundled inside the app and '
              'can be opened from the button below.',
        ),
        LegalSection(
          heading: 'Backend and hosting',
          body:
              'The Career Browser backend that serves profession content is '
              'hosted on Fly.io. We thank Fly.io for making generous-tier '
              'global hosting accessible to small projects.',
        ),
        LegalSection(
          heading: 'AI providers',
          body:
              'Profession descriptions are generated by Google Gemini and '
              'hero images by Cloudflare Workers AI using the '
              'flux-1-schnell model. Credit to the teams behind those '
              'services and to the open-source contributors whose work '
              'underpins the flux model family.',
        ),
        LegalSection(
          heading: 'Inspiration and prior art',
          body:
              'Career Browser is a small student-facing tool inspired by '
              'years of public work on vocational psychology, by the O*NET '
              'project at the US Department of Labor, and by countless '
              'school counsellors whose patient explanations to teenagers '
              'have shaped how this app talks about careers.',
        ),
        LegalSection(
          heading: 'Trademarks',
          body:
              'All product, service, company, and framework names used in '
              'this app are the property of their respective owners. Use of '
              'any name in Career Browser does not imply endorsement.',
        ),
        LegalSection(
          heading: 'Corrections and additions',
          body:
              'If you spot a missing citation, a misattribution, or an '
              'incorrect reference on this page, please email '
              'support@cinuteinfomedia.com and we will fix it.',
        ),
      ],
      extras: [
        _LicensesButton(),
      ],
    );
  }
}

/// Wired to Flutter's built-in [showLicensePage], which renders the full
/// list of open-source licences bundled with the build.
class _LicensesButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final shape = tokens.shape;
    final theme = Theme.of(context);

    return Align(
      alignment: Alignment.centerLeft,
      child: FilledButton.icon(
        icon: const Icon(Icons.menu_book_outlined),
        label: const Text('View open-source licenses'),
        style: FilledButton.styleFrom(
          backgroundColor: tc.appBackground,
          foregroundColor: tc.heading,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(shape.radiusMedium),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          textStyle: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        onPressed: () => showLicensePage(
          context: context,
          applicationName: 'Career Browser',
          applicationVersion: 'see About',
        ),
      ),
    );
  }
}
