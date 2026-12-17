// Generates a shareable PDF of the user's Career Browser profile.
//
// Reads completed assessments from [AssessmentStorage] (via ProfileSynthesis)
// plus the cached Gemini narrative, lays them out across cover + theme
// pages + narrative/disclaimer, and hands the bytes to the platform share
// sheet via `package:printing`.
//
// The PDF intentionally avoids any GoogleFonts dependency: it uses the
// bundled `Theme.withFont` defaults so it renders identically with no
// network access. The magenta brand colour is hard-coded here because the
// pdf widget tree lives outside the Flutter ThemeData system.

import 'package:flutter/material.dart' show BuildContext, ScaffoldMessenger,
    SnackBar, Text;
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../assessments/assessment_models.dart';
import '../assessments/assessment_storage.dart';
import '../data/profile_synthesis.dart';
import 'narrative_service.dart';

class PdfExport {
  PdfExport._();

  /// Cinute brand magenta — matches the app's `appBackground` token.
  static const _magenta = PdfColor.fromInt(0xFFE91E63);
  static const _magentaDeep = PdfColor.fromInt(0xFFAD1457);
  static const _accentOrange = PdfColor.fromInt(0xFFFF6B1A);
  static const _ink = PdfColor.fromInt(0xFF1F1F1F);
  static const _inkSoft = PdfColor.fromInt(0xFF555555);
  static const _surface = PdfColor.fromInt(0xFFFFFFFF);
  static const _surfaceTint = PdfColor.fromInt(0xFFFFF1F5);

  /// Builds the PDF, then invokes the OS share sheet. Shows a friendly
  /// snackbar via [context] if something fails (no exceptions are
  /// rethrown — sharing is best-effort UX).
  static Future<void> generateAndShare(BuildContext context) async {
    try {
      // Make sure storage is hydrated so completed kinds appear.
      await AssessmentStorage.instance.warmUp();
      final synthesis = buildSynthesis();
      final narrative = await NarrativeService.cached();
      final generatedAt = DateTime.now();

      pw.MemoryImage? logo;
      try {
        final logoData = await rootBundle.load(
          'assets/branding/cinute_logo.png',
        );
        logo = pw.MemoryImage(logoData.buffer.asUint8List());
      } catch (_) {
        logo = null;
      }

      final doc = pw.Document(
        title: 'Career Browser — Your Profile',
        author: 'Cinute InfoMedia',
        creator: 'Career Browser app',
        subject: 'Self-discovery profile',
      );

      doc.addPage(_coverPage(synthesis, logo, generatedAt));
      final body = _bodyContent(synthesis);
      if (body.isNotEmpty) {
        doc.addPage(_themedPage(body));
      }
      doc.addPage(_narrativeAndDisclaimerPage(narrative));

      final bytes = await doc.save();
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'career-browser-profile.pdf',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Couldn't generate the PDF. $e")),
        );
      }
    }
  }

  // ── Cover ──────────────────────────────────────────────────────────────

  static pw.Page _coverPage(
    ProfileSynthesis synthesis,
    pw.MemoryImage? logo,
    DateTime generatedAt,
  ) {
    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      build: (ctx) => pw.Container(
        decoration: const pw.BoxDecoration(color: _magenta),
        padding: const pw.EdgeInsets.all(40),
        child: pw.Stack(
          children: [
            pw.Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  if (logo != null)
                    pw.Container(
                      height: 56,
                      padding: const pw.EdgeInsets.all(8),
                      decoration: pw.BoxDecoration(
                        color: _surface,
                        borderRadius: pw.BorderRadius.circular(10),
                      ),
                      child: pw.Image(logo, height: 40),
                    ),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: pw.BoxDecoration(
                      color: _accentOrange,
                      borderRadius: pw.BorderRadius.circular(999),
                    ),
                    child: pw.Text(
                      '${synthesis.completedCount} of ${synthesis.totalCount}'
                      ' assessments',
                      style: pw.TextStyle(
                        color: _surface,
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            pw.Center(
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Text(
                    'Career Browser',
                    style: pw.TextStyle(
                      color: _surface,
                      fontSize: 28,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 0.6,
                    ),
                  ),
                  pw.SizedBox(height: 14),
                  pw.Text(
                    'Your Profile',
                    style: pw.TextStyle(
                      color: _surface,
                      fontSize: 48,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  pw.SizedBox(height: 18),
                  pw.Container(
                    constraints: const pw.BoxConstraints(maxWidth: 380),
                    child: pw.Text(
                      'A snapshot of what pulls you, who you are, and how '
                      'you decide — based on your responses to the in-app '
                      'self-discovery quizzes.',
                      textAlign: pw.TextAlign.center,
                      style: const pw.TextStyle(
                        color: _surface,
                        fontSize: 13,
                        lineSpacing: 4,
                      ),
                    ),
                  ),
                  if (synthesis.topTraits.isNotEmpty) ...[
                    pw.SizedBox(height: 26),
                    pw.Wrap(
                      alignment: pw.WrapAlignment.center,
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final t in synthesis.topTraits)
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: pw.BoxDecoration(
                              color: _surface,
                              borderRadius: pw.BorderRadius.circular(999),
                            ),
                            child: pw.Text(
                              t,
                              style: pw.TextStyle(
                                color: _magentaDeep,
                                fontSize: 10.5,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            pw.Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Text(
                    'Cinute InfoMedia',
                    style: pw.TextStyle(
                      color: _surface,
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 0.4,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    'Generated ${_formatDate(generatedAt)}',
                    style: const pw.TextStyle(
                      color: _surface,
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Body (theme sections) ─────────────────────────────────────────────

  static pw.MultiPage _themedPage(List<pw.Widget> children) {
    return pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(42, 48, 42, 42),
      header: (ctx) => _pageHeader(),
      footer: (ctx) => _pageFooter(ctx),
      build: (ctx) => children,
    );
  }

  static List<pw.Widget> _bodyContent(ProfileSynthesis synthesis) {
    final groups = <({String title, String subtitle, List<AssessmentKind> kinds})>[
      (
        title: 'What pulls you',
        subtitle: 'Interests and values that energise you',
        kinds: [AssessmentKind.riasec, AssessmentKind.workValues],
      ),
      (
        title: 'Who you are',
        subtitle: 'Personality, strengths, ways of thinking',
        kinds: [
          AssessmentKind.bigFive,
          AssessmentKind.strengths,
          AssessmentKind.multipleIntelligences,
          AssessmentKind.emotionalIntelligence,
        ],
      ),
      (
        title: 'How you decide & persist',
        subtitle: 'Mindset, action, confidence',
        kinds: [
          AssessmentKind.grit,
          AssessmentKind.selfEfficacy,
          AssessmentKind.careerDecisionEfficacy,
          AssessmentKind.decisionStyle,
          AssessmentKind.growthMindset,
        ],
      ),
    ];

    final widgets = <pw.Widget>[
      pw.Text(
        'Your snapshot',
        style: pw.TextStyle(
          fontSize: 24,
          color: _magentaDeep,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
      pw.SizedBox(height: 6),
      pw.Text(
        synthesis.completedCount == 0
            ? "You haven't completed any assessments yet — open the "
                "Career Browser app and try a quiz to populate this page."
            : 'These are the assessments you have completed so far. '
                'Each one looks at a different slice of who you are.',
        style: const pw.TextStyle(
          color: _ink,
          fontSize: 11.5,
          lineSpacing: 3,
        ),
      ),
      pw.SizedBox(height: 18),
    ];

    var rendered = 0;
    for (final group in groups) {
      final relevant = group.kinds
          .where(synthesis.isComplete)
          .toList(growable: false);
      if (relevant.isEmpty) continue;
      rendered++;
      widgets.add(_groupHeader(group.title, group.subtitle));
      for (final kind in relevant) {
        final summary = synthesis.oneLineSummaries[kind];
        final raw = AssessmentStorage.instance.peek(kind);
        widgets.add(
          _assessmentCard(
            title: _kindDisplayName(kind),
            emoji: _kindEmoji(kind),
            headline: raw?['headline'] as String?,
            summary: summary,
          ),
        );
        widgets.add(pw.SizedBox(height: 8));
      }
      widgets.add(pw.SizedBox(height: 10));
    }

    if (rendered == 0) {
      // No assessments at all — keep at least an explanatory block so the
      // PDF doesn't look empty.
      widgets.add(_assessmentCard(
        title: 'Get started',
        emoji: '*',
        headline: 'No quizzes completed yet',
        summary:
            'Open the app, head to "Know yourself" and try one of the 11 '
            'science-backed quizzes. Each takes just a few minutes.',
      ));
    }

    return widgets;
  }

  static pw.Widget _groupHeader(String title, String subtitle) =>
      pw.Padding(
        padding: const pw.EdgeInsets.only(top: 4, bottom: 10),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              title.toUpperCase(),
              style: pw.TextStyle(
                color: _magentaDeep,
                fontWeight: pw.FontWeight.bold,
                fontSize: 12,
                letterSpacing: 1.3,
              ),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              subtitle,
              style: const pw.TextStyle(
                color: _inkSoft,
                fontSize: 10.5,
                lineSpacing: 2,
              ),
            ),
            pw.SizedBox(height: 6),
            pw.Container(height: 1.5, color: _magenta),
          ],
        ),
      );

  static pw.Widget _assessmentCard({
    required String title,
    required String emoji,
    String? headline,
    String? summary,
  }) {
    return pw.Container(
      width: double.infinity,
      decoration: pw.BoxDecoration(
        color: _surfaceTint,
        borderRadius: pw.BorderRadius.circular(10),
        border: pw.Border.all(color: _magenta, width: 0.6),
      ),
      padding: const pw.EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                width: 26,
                height: 26,
                alignment: pw.Alignment.center,
                decoration: pw.BoxDecoration(
                  color: _magenta,
                  borderRadius: pw.BorderRadius.circular(999),
                ),
                child: pw.Text(
                  emoji,
                  style: pw.TextStyle(
                    color: _surface,
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(width: 10),
              pw.Expanded(
                child: pw.Text(
                  title,
                  style: pw.TextStyle(
                    color: _magentaDeep,
                    fontSize: 13.5,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (headline != null && headline.trim().isNotEmpty) ...[
            pw.SizedBox(height: 6),
            pw.Text(
              headline,
              style: pw.TextStyle(
                color: _accentOrange,
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ],
          if (summary != null && summary.trim().isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              summary,
              style: const pw.TextStyle(
                color: _ink,
                fontSize: 11,
                lineSpacing: 3,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Narrative + disclaimer ────────────────────────────────────────────

  static pw.MultiPage _narrativeAndDisclaimerPage(String? narrative) {
    return pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(42, 48, 42, 42),
      header: (ctx) => _pageHeader(),
      footer: (ctx) => _pageFooter(ctx),
      build: (ctx) => [
        pw.Text(
          'Your story so far',
          style: pw.TextStyle(
            color: _magentaDeep,
            fontSize: 22,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'A short narrative woven from your quiz results.',
          style: const pw.TextStyle(
            color: _inkSoft,
            fontSize: 10.5,
            lineSpacing: 2,
          ),
        ),
        pw.SizedBox(height: 14),
        if (narrative != null && narrative.trim().isNotEmpty)
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(18),
            decoration: pw.BoxDecoration(
              color: _surfaceTint,
              borderRadius: pw.BorderRadius.circular(12),
              border: pw.Border.all(color: _magenta, width: 0.6),
            ),
            child: pw.Text(
              narrative.trim(),
              style: const pw.TextStyle(
                color: _ink,
                fontSize: 11.5,
                lineSpacing: 4,
              ),
            ),
          )
        else
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: _surfaceTint,
              borderRadius: pw.BorderRadius.circular(10),
              border: pw.Border.all(color: _magenta, width: 0.5),
            ),
            child: pw.Text(
              "You haven't generated an AI narrative yet. Open the You tab "
              'in the app and tap "Generate my narrative" — it stitches your '
              'completed quiz results into a short paragraph about you.',
              style: const pw.TextStyle(
                color: _ink,
                fontSize: 11,
                lineSpacing: 3,
              ),
            ),
          ),
        pw.SizedBox(height: 22),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(14),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey200,
            borderRadius: pw.BorderRadius.circular(10),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'A small disclaimer',
                style: pw.TextStyle(
                  color: _ink,
                  fontSize: 11.5,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'This profile is for self-reflection only. It is not a '
                'clinical, psychological, or psychiatric assessment. Always '
                'combine with input from qualified counsellors, mentors, and '
                'family.',
                style: const pw.TextStyle(
                  color: _ink,
                  fontSize: 10.5,
                  lineSpacing: 3,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                '© Cinute InfoMedia — Career Browser app.',
                style: pw.TextStyle(
                  color: _inkSoft,
                  fontSize: 10,
                  fontStyle: pw.FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Common page chrome ────────────────────────────────────────────────

  static pw.Widget _pageHeader() => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 8),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Career Browser  ·  Your Profile',
              style: pw.TextStyle(
                color: _magentaDeep,
                fontSize: 9.5,
                fontWeight: pw.FontWeight.bold,
                letterSpacing: 0.4,
              ),
            ),
            pw.Container(width: 18, height: 3, color: _accentOrange),
          ],
        ),
      );

  static pw.Widget _pageFooter(pw.Context ctx) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 8),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Cinute InfoMedia',
              style: pw.TextStyle(
                color: _inkSoft,
                fontSize: 9,
                fontStyle: pw.FontStyle.italic,
              ),
            ),
            pw.Text(
              'Page ${ctx.pageNumber} of ${ctx.pagesCount}',
              style: const pw.TextStyle(color: _inkSoft, fontSize: 9),
            ),
          ],
        ),
      );

  // ── Tiny helpers ──────────────────────────────────────────────────────

  static String _kindDisplayName(AssessmentKind k) {
    switch (k) {
      case AssessmentKind.riasec:
        return 'Interest profile (RIASEC)';
      case AssessmentKind.workValues:
        return 'Work values';
      case AssessmentKind.bigFive:
        return 'Personality (Big Five)';
      case AssessmentKind.strengths:
        return 'Character strengths';
      case AssessmentKind.multipleIntelligences:
        return 'Multiple intelligences';
      case AssessmentKind.emotionalIntelligence:
        return 'Emotional intelligence';
      case AssessmentKind.grit:
        return 'Grit';
      case AssessmentKind.selfEfficacy:
        return 'Confidence (self-efficacy)';
      case AssessmentKind.careerDecisionEfficacy:
        return 'Career readiness';
      case AssessmentKind.decisionStyle:
        return 'Decision style';
      case AssessmentKind.growthMindset:
        return 'Mindset & control';
    }
  }

  /// One-character glyph to put inside the magenta circle. Emoji-fonts
  /// aren't bundled with the base pdf package so we use safe ASCII marks.
  static String _kindEmoji(AssessmentKind k) {
    switch (k) {
      case AssessmentKind.riasec:
        return 'R';
      case AssessmentKind.workValues:
        return 'V';
      case AssessmentKind.bigFive:
        return 'B';
      case AssessmentKind.strengths:
        return 'S';
      case AssessmentKind.multipleIntelligences:
        return 'M';
      case AssessmentKind.emotionalIntelligence:
        return 'E';
      case AssessmentKind.grit:
        return 'G';
      case AssessmentKind.selfEfficacy:
        return 'C';
      case AssessmentKind.careerDecisionEfficacy:
        return 'D';
      case AssessmentKind.decisionStyle:
        return 'Y';
      case AssessmentKind.growthMindset:
        return 'X';
    }
  }

  static String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final m = months[dt.month - 1];
    return '$m ${dt.day}, ${dt.year}';
  }
}
