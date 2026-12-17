import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'acknowledgements.dart';
import 'ai_policy.dart';
import 'contact_grievance.dart';
import 'liability.dart';
import 'privacy_policy.dart';
import 'quiz_disclaimer.dart';
import 'terms_of_service.dart';

/// Index screen that lists every legal/policy document in the app and routes
/// to it on tap.
class LegalHomeScreen extends StatelessWidget {
  const LegalHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Legal & Policies')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
        children: [
          const _LegalTile(
            icon: Icons.lock_outline,
            title: 'Privacy Policy',
            description:
                'What we collect (almost nothing) and how we treat your data.',
            destination: PrivacyPolicyScreen(),
          ),
          const _LegalTile(
            icon: Icons.description_outlined,
            title: 'Terms of Service',
            description: 'The ground rules for using Career Browser.',
            destination: TermsOfServiceScreen(),
          ),
          const _LegalTile(
            icon: Icons.psychology_alt_outlined,
            title: 'Quiz & Content Disclaimer',
            description:
                'How to read your results — and how not to read them.',
            destination: QuizDisclaimerScreen(),
          ),
          const _LegalTile(
            icon: Icons.gavel_outlined,
            title: 'Limitation of Liability',
            description: 'The boring legal limits of what we promise.',
            destination: LiabilityScreen(),
          ),
          const _LegalTile(
            icon: Icons.smart_toy_outlined,
            title: 'AI & Content Policy',
            description:
                'Where AI-generated text and images come from, and their limits.',
            destination: AiPolicyScreen(),
          ),
          const _LegalTile(
            icon: Icons.handshake_outlined,
            title: 'Acknowledgements',
            description:
                'Public-domain instruments, fonts, and open-source libraries.',
            destination: AcknowledgementsScreen(),
          ),
          const _LegalTile(
            icon: Icons.support_agent_outlined,
            title: 'Contact & Grievance',
            description:
                'How to reach support and our grievance officer in India.',
            destination: ContactGrievanceScreen(),
          ),
          const SizedBox(height: 18),
          _Footer(),
        ],
      ),
    );
  }
}

class _LegalTile extends StatelessWidget {
  const _LegalTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.destination,
  });

  final IconData icon;
  final String title;
  final String description;
  final Widget destination;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final shape = tokens.shape;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Material(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(shape.radiusLarge),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => destination),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(shape.radiusLarge),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.4),
                width: shape.borderWidth,
              ),
            ),
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: tc.appBackground.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(shape.radiusMedium),
                  ),
                  child: Icon(icon, color: tc.appBackground, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: tc.bodyOnPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: tc.bodyOnPrimary.withValues(alpha: 0.7),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: tc.bodyOnPrimary.withValues(alpha: 0.55),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: Text(
        '© Cinute InfoMedia · support@cinuteinfomedia.com',
        textAlign: TextAlign.center,
        style: theme.textTheme.bodySmall?.copyWith(
          color: tc.heading.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}
