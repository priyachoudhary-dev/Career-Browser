// Pure functions for scoring the Work Values quiz. No Flutter imports —
// keeps the math testable and decoupled from widgets.
//
// Each of the six scales is the mean of 6 Likert responses (1..5),
// rescaled to 0..100. We then surface a top-3 ("drivers") and a bottom-1
// ("less crucial, easy to compromise on") view of the user's profile.

import '../assessment_models.dart';
import 'work_values_items.dart';

/// Result of grading a completed Work Values quiz.
class WorkValueScores {
  WorkValueScores({
    required this.byId,
    required this.ranked,
  });

  /// Score per scale id (e.g. `{ 'ach': 76, 'ind': 88, ... }`) on a 0..100
  /// scale. Always contains all six scales — missing items contribute the
  /// neutral mid-point (3).
  final Map<String, int> byId;

  /// Scale ids ordered descending by score, with canonical order
  /// (Achievement → Working Conditions) as the stable tie-break.
  final List<String> ranked;

  int operator [](String id) => byId[id] ?? 0;

  /// Top-3 scale ids — the user's "drivers".
  List<String> get top3 => ranked.take(3).toList();

  /// Bottom-1 scale id — the user's most-easily-compromised value.
  String get bottom1 => ranked.last;

  /// True when the gap between the top score and the runner-up is small
  /// enough to call them effectively co-leaders. Used to widen the
  /// headline from "Independence" to "Independence + Achievement".
  bool get topsAreClose {
    if (ranked.length < 2) return false;
    final delta = (byId[ranked[0]] ?? 0) - (byId[ranked[1]] ?? 0);
    return delta <= 5;
  }

  /// Storage payload — the integer-only score map keyed by [WorkValueScale.storageKey].
  Map<String, int> toStorageScores() => {
        for (final s in kWorkValueScales) s.storageKey: byId[s.id] ?? 0,
      };
}

/// Sum the user's responses by scale, take the mean, rescale to 0..100,
/// then rank.
///
/// Missing items default to neutral (3 / 5) so a result is still returned
/// if the quiz UI somehow let an item through unanswered. In practice the
/// quiz prevents this via per-page completion checks.
WorkValueScores scoreWorkValues(Map<String, LikertResponse> responses) {
  // Group sums + counts per scale.
  final sums = <String, int>{for (final s in kWorkValueScales) s.id: 0};
  final counts = <String, int>{for (final s in kWorkValueScales) s.id: 0};

  for (final item in kWorkValueItems) {
    final r = responses[item.id] ?? LikertResponse.neutral;
    sums[item.scaleId] = (sums[item.scaleId] ?? 0) +
        scoreContribution(r, reverseScored: item.reverseScored);
    counts[item.scaleId] = (counts[item.scaleId] ?? 0) + 1;
  }

  final byId = <String, int>{};
  for (final s in kWorkValueScales) {
    final n = counts[s.id] ?? 0;
    if (n == 0) {
      byId[s.id] = 0;
      continue;
    }
    final mean = (sums[s.id] ?? 0) / n;
    // Rescale 1..5 mean → 0..100. Round to nearest int.
    final score = (((mean - 1) / 4) * 100).round().clamp(0, 100);
    byId[s.id] = score;
  }

  // Stable canonical order so ties break the same way every time.
  final canonicalOrder = {
    for (var i = 0; i < kWorkValueScales.length; i++) kWorkValueScales[i].id: i,
  };
  final ranked = byId.keys.toList()
    ..sort((a, b) {
      final cmp = (byId[b] ?? 0).compareTo(byId[a] ?? 0);
      if (cmp != 0) return cmp;
      return canonicalOrder[a]!.compareTo(canonicalOrder[b]!);
    });

  return WorkValueScores(byId: byId, ranked: ranked);
}

// ── Headline / subtitle copy used by storage + result hero ─────────────

/// Builds the headline + subtitle persisted alongside the raw scores.
///
/// Headline: top 1 ("Independence") — or top 1 + top 2 ("Independence +
/// Achievement") when the two are within 5 points, since it would feel
/// arbitrary to pick one. Always ≤ 36 chars (longest possible combo,
/// "Working conditions + Relationships", is 35).
///
/// Subtitle: a single natural-language sentence naming all three drivers.
/// Always ≤ 80 chars given the longest possible combo
/// ("You're driven by Working conditions, Relationships, and Recognition.")
/// is 71 chars.
({String headline, String subtitle}) buildWorkValueSummary(
  WorkValueScores scores,
) {
  final top = scores.top3;
  final s1 = workValueOf(top[0]);
  final s2 = workValueOf(top[1]);
  final s3 = workValueOf(top[2]);

  final headline = scores.topsAreClose
      ? '${s1.shortName} + ${s2.shortName}'
      : s1.shortName;

  final subtitle =
      "You're driven by ${s1.shortName}, ${s2.shortName}, and ${s3.shortName}.";

  return (headline: headline, subtitle: subtitle);
}
