// Pure scoring for the Career Decision-Making Self-Efficacy quiz.
// No Flutter imports so this stays trivially testable.

import '../assessment_models.dart';
import 'career_decision_efficacy_items.dart';

/// Result of grading a completed CDMSE quiz.
class CdmseScores {
  const CdmseScores({
    required this.bySubscale,
    required this.total,
    required this.band,
    required this.strongest,
    required this.growthArea,
  });

  /// 0–100 score per subscale id (see [CdmseSubscale]).
  final Map<String, int> bySubscale;

  /// 0–100 mean across all 25 items.
  final int total;

  /// Band label for [total] (e.g. "Plan-ready").
  final String band;

  /// Subscale id with the highest 0–100 score. Ties resolve to the first
  /// scale in canonical display order.
  final String strongest;

  /// Subscale id with the lowest 0–100 score. Same tie rule.
  final String growthArea;

  int operator [](String subscale) => bySubscale[subscale] ?? 0;
}

/// Band thresholds from the spec:
///   <40  "Just exploring"
///   40–60 "Getting clearer"
///   60–80 "Plan-ready"
///   >80  "Confident decider"
///
/// Boundary convention: lower-inclusive, upper-exclusive (40 → "Getting
/// clearer", 60 → "Plan-ready", 80 → "Confident decider"). This keeps the
/// labels strictly monotone in the score.
String bandFor(int total) {
  if (total < 40) return 'Just exploring';
  if (total < 60) return 'Getting clearer';
  if (total < 80) return 'Plan-ready';
  return 'Confident decider';
}

/// Convert a 1–5 Likert mean to a 0–100 display score.
int _toDisplay(double mean1to5) {
  final v = ((mean1to5 - 1) / 4) * 100;
  return v.clamp(0, 100).round();
}

/// Score a completed CDMSE response set.
///
/// Each subscale is the mean of its 5 items, rescaled to 0–100. Missing
/// items (shouldn't happen — the quiz UI gates "Finish" on completeness)
/// contribute neutral (3).
CdmseScores scoreCdmse(Map<String, LikertResponse> responses) {
  final perScale = <String, List<int>>{
    for (final s in CdmseSubscale.displayOrder) s: <int>[],
  };

  for (final item in kCdmseItems) {
    final r = responses[item.id] ?? LikertResponse.neutral;
    final v = scoreContribution(r, reverseScored: item.reverseScored);
    perScale[item.scaleId]!.add(v);
  }

  final bySubscale = <String, int>{};
  var grandSum = 0;
  var grandN = 0;
  perScale.forEach((sid, values) {
    if (values.isEmpty) {
      bySubscale[sid] = 0;
      return;
    }
    final sum = values.fold<int>(0, (a, b) => a + b);
    final mean = sum / values.length;
    bySubscale[sid] = _toDisplay(mean);
    grandSum += sum;
    grandN += values.length;
  });

  final total = grandN == 0 ? 0 : _toDisplay(grandSum / grandN);

  // Strongest / growth-area — ties resolved to canonical display order
  // (earlier subscales win ties so "strongest" picks the more foundational
  // skill, "growth" picks the earliest unfinished step).
  final orderIdx = {
    for (var i = 0; i < CdmseSubscale.displayOrder.length; i++)
      CdmseSubscale.displayOrder[i]: i,
  };
  final entries = bySubscale.entries.toList();
  entries.sort((a, b) {
    final cmp = b.value.compareTo(a.value);
    if (cmp != 0) return cmp;
    return orderIdx[a.key]!.compareTo(orderIdx[b.key]!);
  });
  final strongest = entries.first.key;
  final growthArea = entries.last.key;

  return CdmseScores(
    bySubscale: bySubscale,
    total: total,
    band: bandFor(total),
    strongest: strongest,
    growthArea: growthArea,
  );
}

/// Top-of-card copy used on the assessments landing page.
({String headline, String subtitle}) buildCdmseSummaryCopy(CdmseScores s) {
  final headline = '${s.band} \u00B7 ${s.total}/100';

  // Subtitle weaves strongest + growth-area into one warm sentence so the
  // user remembers both takeaways at a glance.
  final strongMeta = kCdmseMeta[s.strongest]!;
  final growthMeta = kCdmseMeta[s.growthArea]!;
  final subtitle = s.strongest == s.growthArea
      ? 'A steady, balanced profile — keep exploring.'
      : "You're strongest at ${strongMeta.shortName.toLowerCase()} — "
          "next, grow your ${growthMeta.shortName.toLowerCase()}.";

  return (headline: headline, subtitle: subtitle);
}
