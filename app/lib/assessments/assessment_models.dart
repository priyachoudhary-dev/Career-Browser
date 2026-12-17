// Shared types for scientifically-validated assessments shipped with the app.
//
// All three assessments (O*NET Interest Profiler RIASEC, IPIP Big Five 50,
// IPIP-VIA Character Strengths) follow the same shape:
//
//   1. A bank of [AssessmentItem]s, each tagged with a scale + direction.
//   2. The user records a [LikertResponse] for every item.
//   3. The completed result is one of:
//        - RiasecResult (6 scales)
//        - BigFiveResult (5 scales)
//        - StrengthsResult (24 scales, top-N highlighted)
//
// Each agent owns its own item bank + result type but follows the contracts
// defined here so the storage layer + landing page can treat them uniformly.

import 'package:flutter/foundation.dart';

/// 5-point Likert response, common to all three assessments.
///
/// O*NET officially uses "Strongly dislike → Strongly like".
/// IPIP officially uses "Very inaccurate → Very accurate".
/// Both map cleanly onto these five points; each agent provides its own
/// human-readable labels.
enum LikertResponse {
  stronglyDisagree(1),
  disagree(2),
  neutral(3),
  agree(4),
  stronglyAgree(5);

  const LikertResponse(this.value);
  final int value;

  static LikertResponse fromValue(int v) =>
      LikertResponse.values.firstWhere(
        (r) => r.value == v,
        orElse: () => LikertResponse.neutral,
      );
}

/// One item in an assessment bank.
///
/// `text` is shown to the user. `scaleId` is the dimension the item loads
/// onto (e.g. 'R' for Realistic in RIASEC, 'O' for Openness in Big Five).
/// `reverseScored` flips agreement → disagreement for items written
/// negatively (e.g. "I don't enjoy meeting new people" loads negatively
/// onto Extraversion).
@immutable
class AssessmentItem {
  const AssessmentItem({
    required this.id,
    required this.text,
    required this.scaleId,
    this.reverseScored = false,
  });

  final String id;
  final String text;
  final String scaleId;
  final bool reverseScored;
}

/// Scoring helper — converts a raw Likert response into a 1–5 contribution
/// after applying reverse-keying for items that load negatively.
int scoreContribution(LikertResponse r, {required bool reverseScored}) {
  if (!reverseScored) return r.value;
  return 6 - r.value;
}

/// Top-level type tag used by storage + landing-page routing.
enum AssessmentKind {
  // ── What pulls you (interests + values) ─────────────────────────────────
  /// O*NET Interest Profiler — Holland RIASEC interests.
  riasec('riasec'),

  /// Work Values / Career Drivers (Super-style).
  workValues('work_values'),

  // ── Who you are (personality, strengths, intelligences) ─────────────────
  /// IPIP Big Five 50-item — OCEAN personality.
  bigFive('big_five'),

  /// IPIP-VIA Character Strengths — 24 strengths, signature top-5.
  strengths('strengths'),

  /// Gardner's Multiple Intelligences (with scientific caveat).
  multipleIntelligences('multiple_intelligences'),

  /// Emotional Intelligence (Schutte SSREI).
  emotionalIntelligence('emotional_intelligence'),

  // ── How you decide & persist (mindset, action, confidence) ──────────────
  /// Grit Scale (Duckworth) — perseverance + passion.
  grit('grit'),

  /// General Self-Efficacy Scale (Schwarzer & Jerusalem).
  selfEfficacy('self_efficacy'),

  /// Career Decision-Making Self-Efficacy Scale — Short Form (CDMSE-SF, Betz/Klein/Taylor).
  careerDecisionEfficacy('career_decision_efficacy'),

  /// Scott & Bruce General Decision-Making Style (GDMS).
  decisionStyle('decision_style'),

  /// Combined Growth Mindset (Dweck) + Locus of Control (Rotter).
  growthMindset('growth_mindset');

  const AssessmentKind(this.storageKey);
  final String storageKey;
}

/// Common interface every assessment result implements so the landing page
/// can render a uniform "Last taken / View result / Retake" summary.
abstract class AssessmentResult {
  AssessmentKind get kind;
  DateTime get completedAt;
  Map<String, dynamic> toJson();

  /// Short human-readable headline (e.g. "Investigative + Artistic" for
  /// RIASEC, "Open-minded explorer" for Big Five). Shown on the landing
  /// card so the user remembers their result at a glance.
  String get headline;

  /// One-line subtitle giving slightly more context.
  String get subtitle;
}
