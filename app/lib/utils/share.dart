import 'package:share_plus/share_plus.dart';

/// Single source of truth for outbound share text.
///
/// Every share from the app passes through here so the app name is
/// guaranteed to appear in the shared payload — required by product policy.
class AppShare {
  AppShare._();

  /// Public app name used in every share footer.
  static const String appName = 'Career Browser';

  /// Public marketing tagline. Kept short so it survives WhatsApp / SMS
  /// previews without truncating before the link.
  static const String tagline =
      'A career discovery app for curious students.';

  /// Optional fixed URL added at the end of every share. Empty for now —
  /// switch to a Play Store / landing-page URL once published.
  static const String shareUrl = '';

  static String _footer() {
    final parts = <String>[
      '— $appName',
      tagline,
    ];
    if (shareUrl.isNotEmpty) parts.add(shareUrl);
    return parts.join('\n');
  }

  /// Build the full message body. Callers provide the topic-specific lead
  /// (e.g. "I just discovered Aquaculture Farmer on…") and we append the
  /// branded footer.
  static String buildMessage(String lead) {
    final body = lead.trim();
    if (body.isEmpty) return _footer();
    return '$body\n\n${_footer()}';
  }

  /// Share a profession card.
  static Future<void> shareProfession({
    required String name,
    required String category,
    String? hint,
  }) async {
    final lead = [
      'Check out $name on $appName.',
      if (hint != null && hint.trim().isNotEmpty) hint.trim(),
      'Category: $category',
    ].join('\n');
    await SharePlus.instance.share(ShareParams(
      text: buildMessage(lead),
      subject: '$name · $appName',
    ));
  }

  /// Share an assessment result. `headline` and `subtitle` come straight from
  /// the assessment storage shape.
  static Future<void> shareAssessmentResult({
    required String testName,
    required String headline,
    required String subtitle,
  }) async {
    final lead = [
      "Here's my $testName result on $appName:",
      headline,
      subtitle,
    ].where((s) => s.trim().isNotEmpty).join('\n');
    await SharePlus.instance.share(ShareParams(
      text: buildMessage(lead),
      subject: '$testName result · $appName',
    ));
  }

  /// Generic share entry point — for the "tell a friend" buttons that don't
  /// have a specific subject (e.g. a card on the assessments landing).
  static Future<void> shareApp({String? lead}) async {
    final body = (lead == null || lead.trim().isEmpty)
        ? 'Found this — $appName helps you figure out what to be when you grow up.'
        : lead.trim();
    await SharePlus.instance.share(ShareParams(
      text: buildMessage(body),
      subject: appName,
    ));
  }
}
