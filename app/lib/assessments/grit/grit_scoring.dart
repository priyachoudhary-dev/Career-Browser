// Scoring for the 12-item Grit-S adaptation.
//
// Pipeline (mirrors Duckworth & Quinn, 2009):
//   1. Each item collects a raw [LikertResponse] in 1..5.
//   2. For CI (consistency) items the raw value is flipped to (6 - raw) so
//      high agreement on a "my interests change a lot" item LOWERS grit.
//      `scoreContribution()` in assessment_models.dart handles this.
//   3. Each subscale = mean of its 6 (reverse-adjusted) contributions, then
//      linearly rescaled from 1..5 → 0..100 for display:
//          display = ((mean - 1) / 4) * 100
//   4. Total grit = mean of ALL 12 (reverse-adjusted) contributions, scaled
//      the same way to 0..100. This is mathematically equivalent to the
//      average of the two subscale display scores when both subscales have
//      the same number of items (which they do here — 6 + 6).
//
// Quartile labels for the total:
//   <25   "Discovering"   — still figuring out what to commit to.
//   25–50 "Steady"        — solid but inconsistent commitment.
//   50–75 "Determined"    — strong follow-through.
//   75+   "Tenacious"     — fierce executor.
//
// Headline / subtitle / tips lookups also live in this file so the screen
// stays a thin presenter.

import '../assessment_models.dart';
import 'grit_items.dart';

/// Result of scoring a completed 12-item Grit-S response set.
class GritScores {
  const GritScores({
    required this.total,
    required this.perseverance,
    required this.consistency,
  });

  /// 0..100 overall grit score (mean of all 12 contributions, rescaled).
  final int total;

  /// 0..100 score for the Perseverance of Effort subscale.
  final int perseverance;

  /// 0..100 score for the Consistency of Interest subscale.
  final int consistency;

  /// JSON shape persisted under the `scores` key of the storage payload.
  Map<String, int> toMap() => {
        'total': total,
        'perseverance': perseverance,
        'consistency': consistency,
      };
}

/// Rescale a 1..5 mean to a 0..100 display score, clamped + rounded.
int _meanToDisplay(double mean) =>
    (((mean - 1.0) / 4.0) * 100).round().clamp(0, 100);

/// Compute subscale + total scores from a complete response map.
///
/// [responses] must contain a [LikertResponse] for every item in
/// [kGritItems], keyed by `AssessmentItem.id`.
GritScores scoreGrit(Map<String, LikertResponse> responses) {
  var peSum = 0;
  var peCount = 0;
  var ciSum = 0;
  var ciCount = 0;

  for (final item in kGritItems) {
    final r = responses[item.id];
    assert(r != null, 'Missing response for item ${item.id}');
    final contribution =
        scoreContribution(r!, reverseScored: item.reverseScored);
    if (item.scaleId == GritScale.perseverance) {
      peSum += contribution;
      peCount += 1;
    } else if (item.scaleId == GritScale.consistency) {
      ciSum += contribution;
      ciCount += 1;
    }
  }

  final peMean = peCount == 0 ? 1.0 : peSum / peCount;
  final ciMean = ciCount == 0 ? 1.0 : ciSum / ciCount;
  final totalMean = (peCount + ciCount) == 0
      ? 1.0
      : (peSum + ciSum) / (peCount + ciCount);

  return GritScores(
    total: _meanToDisplay(totalMean),
    perseverance: _meanToDisplay(peMean),
    consistency: _meanToDisplay(ciMean),
  );
}

/// Quartile label for the 0..100 total score.
///
/// Boundaries are inclusive on the lower edge: 25 → "Steady", 50 →
/// "Determined", 75 → "Tenacious".
String quartileFor(int total) {
  if (total >= 75) return 'Tenacious';
  if (total >= 50) return 'Determined';
  if (total >= 25) return 'Steady';
  return 'Discovering';
}

/// Headline shown on the result screen and saved into storage.
/// Format matches the assessment spec: "Determined · 72/100".
String headlineFor(GritScores scores) =>
    '${quartileFor(scores.total)} · ${scores.total}/100';

/// One-line subtitle saved with the result, derived from the BALANCE
/// between the two subscales rather than the absolute total. This keeps
/// the landing-card teaser nuanced even for users near the quartile
/// boundaries.
String subtitleFor(GritScores scores) {
  final pe = scores.perseverance;
  final ci = scores.consistency;
  final gap = (pe - ci).abs();

  if (gap < 12) {
    if (pe >= 65) {
      return 'Steady focus and steady follow-through.';
    }
    if (pe >= 40) {
      return 'A balanced mix of effort and interest.';
    }
    return 'Still finding what you want to stick with.';
  }
  if (pe > ci) {
    return 'Strong perseverance with room for sharper focus.';
  }
  return 'Clear, lasting passions — keep building the day-to-day grind.';
}

/// Three short tips for the user, tailored to the PE/CI balance.
List<String> tipsFor(GritScores scores) {
  final pe = scores.perseverance;
  final ci = scores.consistency;

  // "High" / "Low" are coarse: above/below 60 is enough to swing the tone.
  final highPe = pe >= 60;
  final highCi = ci >= 60;

  if (highPe && highCi) {
    return const [
      "You combine staying power with steady passions — rare and powerful. "
          'Pick the goal you most want to compound on for the next 3 years.',
      'Schedule a quarterly check-in with yourself. Even gritty people need '
          'to re-check whether the goal is still the right one.',
      'Use your discipline to help someone else — mentoring or coaching a '
          'friend on their goal sharpens your own.',
    ];
  }
  if (highPe && !highCi) {
    return const [
      "You're a fierce executor — but consider whether you'll still care "
          'about this goal in two years. Effort is precious; aim it well.',
      'Try the "one big bet" exercise: write down ONE goal you would still '
          "pursue if it took three years. That's your north star.",
      'When new shiny ideas arrive, capture them in a "later" list instead '
          'of switching. Most will look smaller in a month.',
    ];
  }
  if (!highPe && highCi) {
    return const [
      "Your passions stick — you know what you love. The next step is "
          'building the daily-grind muscle to match.',
      'Pick the smallest possible weekly habit toward your goal '
          '(15 minutes counts). Streaks beat sprints.',
      'Find one accountability partner who will check in weekly. External '
          "structure makes perseverance much easier when it doesn't come "
          'naturally yet.',
    ];
  }
  // !highPe && !highCi → "Discovering" zone.
  return const [
    "Low grit is not a flaw — it often means you're still exploring what "
        "you want to commit to. Curiosity is its own strength.",
    'Try lots of short experiments (a class, a club, a side project) for '
        'a month each. Notice which ones you return to without being told.',
    'Pick ONE small goal and stick with it for 30 days, even if you stop '
        'liking it. The skill of pushing through builds with practice.',
  ];
}
