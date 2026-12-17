import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import 'branding/branding_section.dart';

/// "About this app" screen, opened from the side drawer.
///
/// Pulls the app version from [PackageInfo.fromPlatform] (with a graceful
/// fallback) and exposes the support email + website as tappable links via
/// `url_launcher`. All colours, radii and typography come from [AppTokens].
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  static const String _supportEmail = 'support@cinuteinfomedia.com';
  static const String _websiteUrl = 'https://www.cinuteinfomedia.com';
  static const String _websiteDisplay = 'www.cinuteinfomedia.com';

  String _versionLabel = 'Version unknown';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      final v = info.version;
      final b = info.buildNumber;
      setState(() {
        _versionLabel =
            (v.isEmpty) ? 'Version unknown' : 'Version $v${b.isEmpty ? '' : ' ($b)'}';
      });
    } catch (_) {
      // Keep the fallback string — never crash on platforms where
      // PackageInfo is unavailable (e.g. some test harnesses).
    }
  }

  Future<void> _openUri(Uri uri, String friendly, {LaunchMode? mode}) async {
    try {
      final ok = await launchUrl(
        uri,
        mode: mode ?? LaunchMode.platformDefault,
      );
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Couldn't open $friendly.")),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Couldn't open $friendly.")),
      );
    }
  }

  Future<void> _openEmail() => _openUri(
        Uri(scheme: 'mailto', path: _supportEmail),
        'your email app',
      );

  Future<void> _openWebsite() => _openUri(
        Uri.parse(_websiteUrl),
        'the website',
        mode: LaunchMode.externalApplication,
      );

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final c = tokens.colors;
    final s = tokens.shape;
    final year = DateTime.now().year;

    return Scaffold(
      appBar: AppBar(title: const Text('About this app')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            _LogoCard(versionLabel: _versionLabel, radius: s.radiusLarge),
            const SizedBox(height: 18),
            BrandingSection(
              title: 'Made by',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cinute InfoMedia',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: c.appBackgroundDeep,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 10),
                  const _InfoRow(
                    icon: Icons.code_rounded,
                    label: 'Developer',
                    value: 'Sandeep Maske',
                  ),
                  const SizedBox(height: 6),
                  _LinkRow(
                    icon: Icons.mail_outline_rounded,
                    label: 'Support',
                    value: _supportEmail,
                    onTap: _openEmail,
                  ),
                  const SizedBox(height: 6),
                  _LinkRow(
                    icon: Icons.public_rounded,
                    label: 'Website',
                    value: _websiteDisplay,
                    onTap: _openWebsite,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const BrandingSection(
              title: 'What this app does',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Bullet('Browse 300+ careers as swipeable cards'),
                  _Bullet('Take 11 science-backed self-discovery quizzes'),
                  _Bullet(
                    'Match careers to your interests, values, and personality',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            BrandingSection(
              title: 'Privacy in one line',
              child: Text(
                'All quiz results stay on your phone. No accounts, no tracking.',
                style: TextStyle(
                  color: c.bodyOnPrimary,
                  fontSize: 14.5,
                  height: 1.55,
                ),
              ),
            ),
            const SizedBox(height: 14),
            BrandingSection(
              title: 'Acknowledgements',
              child: Text(
                'Career Browser stands on the shoulders of open psychology '
                "research — IPIP, O*NET, RIASEC, Schwarzer & Jerusalem's GSE, "
                'Schwartz values, Grit-S, GDMS, and more. Each in-app '
                'assessment cites its own sources; the full list of references '
                'and licences lives in Legal & Policies → Acknowledgements '
                '(side menu).',
                style: TextStyle(
                  color: c.bodyOnPrimary,
                  fontSize: 14.5,
                  height: 1.55,
                ),
              ),
            ),
            const SizedBox(height: 22),
            Center(
              child: Text(
                '© Cinute InfoMedia · $year',
                style: TextStyle(
                  color: c.heading.withValues(alpha: 0.85),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}

class _LogoCard extends StatelessWidget {
  const _LogoCard({required this.versionLabel, required this.radius});

  final String versionLabel;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = AppTokens.of(context).colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: BoxDecoration(
        color: c.cardSurface,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            offset: const Offset(0, 6),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        children: [
          Image.asset(
            'assets/branding/cinute_logo.png',
            height: 76,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Icon(
              Icons.school_rounded,
              size: 56,
              color: c.appBackground,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Career Browser',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: c.appBackgroundDeep,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Discover what to be when you grow up.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: c.bodyOnPrimary.withValues(alpha: 0.72),
              fontSize: 14.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: c.appBackground.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              versionLabel,
              style: TextStyle(
                color: c.appBackgroundDeep,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 18, color: c.appBackground),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  color: c.bodyOnPrimary,
                  fontSize: 14.5,
                  height: 1.45,
                ),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppTokens.of(context).colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, size: 18, color: c.appBackground),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    color: c.bodyOnPrimary,
                    fontSize: 14.5,
                    height: 1.45,
                  ),
                  children: [
                    TextSpan(
                      text: '$label: ',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(
                      text: value,
                      style: TextStyle(
                        color: c.appBackgroundDeep,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.underline,
                        decorationColor:
                            c.appBackgroundDeep.withValues(alpha: 0.45),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 2, left: 6),
              child: Icon(
                Icons.open_in_new_rounded,
                size: 16,
                color: c.appBackground.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8, right: 10, left: 2),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: c.cardBackAccent,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: c.bodyOnPrimary,
                fontSize: 14.5,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
