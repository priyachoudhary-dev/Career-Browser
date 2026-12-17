import 'package:flutter/material.dart';

import '../screens/about_screen.dart';
import '../screens/disclaimer_screen.dart';
import '../screens/engagement/badges_screen.dart';
import '../screens/engagement/bookmarks_screen.dart';
import '../screens/legal/legal_home.dart';
import '../screens/ops/feedback_screen.dart';
import '../screens/settings/appearance_screen.dart';
import '../theme/app_theme.dart';
import '../utils/share.dart';

/// Side-drawer shown from the menu icon on every top-level screen.
///
/// Holds the static / informational destinations that don't deserve a
/// bottom-nav slot: About the app, Legal & Policies, Disclaimer, and a
/// "Tell a friend" share trigger.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            // Header — colour pulled from the active theme so it matches the
            // rest of the chrome no matter what the admin changes.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 10),
              color: tc.appBackgroundDeep,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // White brand logo with negative translation to crop the transparent top/bottom spacing of the PNG
                  Transform.translate(
                    offset: const Offset(0, -8),
                    child: Image.asset(
                      'assets/branding/cinute_logo_white.png',
                      height: 64,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerLeft,
                      errorBuilder: (_, _, _) => const Text(
                        'Cinute InfoMedia',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -6), // pulling up the text to close the logo's bottom transparent padding
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Career Browser',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Discover what to be when you grow up.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _DrawerTile(
                    icon: Icons.bookmark_outline_rounded,
                    label: 'Saved careers',
                    onTap: () => _push(context, const BookmarksScreen()),
                  ),
                  _DrawerTile(
                    icon: Icons.workspace_premium_outlined,
                    label: 'Badges',
                    onTap: () => _push(context, const BadgesScreen()),
                  ),
                  const Divider(height: 24),
                  _DrawerTile(
                    icon: Icons.contrast_rounded,
                    label: 'Appearance',
                    onTap: () => _push(context, const AppearanceScreen()),
                  ),
                  const Divider(height: 24),
                  _DrawerTile(
                    icon: Icons.info_outline_rounded,
                    label: 'About this app',
                    onTap: () => _push(context, const AboutScreen()),
                  ),
                  _DrawerTile(
                    icon: Icons.gavel_rounded,
                    label: 'Legal & policies',
                    onTap: () => _push(context, const LegalHomeScreen()),
                  ),
                  _DrawerTile(
                    icon: Icons.warning_amber_rounded,
                    label: 'Disclaimer',
                    onTap: () => _push(context, const DisclaimerScreen()),
                  ),
                  const Divider(height: 24),
                  _DrawerTile(
                    icon: Icons.feedback_outlined,
                    label: 'Send feedback',
                    onTap: () => _push(context, const FeedbackScreen()),
                  ),
                  _DrawerTile(
                    icon: Icons.ios_share_rounded,
                    label: 'Tell a friend',
                    onTap: () async {
                      Navigator.of(context).pop();
                      await AppShare.shareApp();
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: Text(
                'By Cinute InfoMedia · support@cinuteinfomedia.com',
                style: TextStyle(
                  color: tc.bodyOnPrimary.withValues(alpha: 0.55),
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _push(BuildContext context, Widget page) {
    Navigator.of(context).pop();
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => page),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return ListTile(
      leading: Icon(icon, color: tc.appBackground),
      title: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      onTap: onTap,
    );
  }
}
