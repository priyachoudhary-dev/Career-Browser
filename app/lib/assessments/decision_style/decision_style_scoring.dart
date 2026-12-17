// Pure scoring functions for the GDMS quiz. Flutter-free so it can be
// unit-tested in isolation.

import '../assessment_models.dart';
import 'decision_style_items.dart';

/// Result of grading a completed GDMS quiz.
class DecisionStyleScores {
  DecisionStyleScores({
    required this.scores,
    required this.top2,
    required this.notablyLow,
  });

  /// 0–100 score per style, keyed by [DecisionStyle.id].
  final Map<String, int> scores;

  /// The two highest-scoring styles, in descending order. Always length 2.
  /// Ties are broken by the canonical [kDecisionStyleDisplayOrder].
  final List<DecisionStyle> top2;

  /// The lowest-scoring style, but only when its score is more than 20
  /// points below the user's overall average across all five. Null if no
  /// style is notably low — i.e. the user is reasonably balanced.
  final DecisionStyle? notablyLow;

  int operator [](DecisionStyle s) => scores[s.id] ?? 0;
}

/// Score the GDMS quiz from a fully-answered response map.
///
/// Per the spec: each style's score is the mean of its 5 items on the 1–5
/// Likert, linearly rescaled to 0–100.  All items are positively keyed, so
/// no reverse-scoring is applied.
DecisionStyleScores scoreDecisionStyle(Map<String, LikertResponse> responses) {
  // Sum + count per style. Counting (instead of hard-coding 5) protects
  // against drift if an item is added or removed later.
  final sums = <String, int>{};
  final counts = <String, int>{};
  for (final item in kDecisionStyleItems) {
    final r = responses[item.id];
    if (r == null) continue;
    sums[item.scaleId] = (sums[item.scaleId] ?? 0) +
        scoreContribution(r, reverseScored: item.reverseScored);
    counts[item.scaleId] = (counts[item.scaleId] ?? 0) + 1;
  }

  final scores = <String, int>{};
  for (final style in DecisionStyle.values) {
    final n = counts[style.id] ?? 0;
    if (n == 0) {
      scores[style.id] = 0;
      continue;
    }
    final mean = sums[style.id]! / n; // 1.0 .. 5.0
    final pct = ((mean - 1) / 4.0) * 100.0;
    scores[style.id] = pct.round().clamp(0, 100);
  }

  // Stable rank — score desc, then canonical display order asc.
  final order = {
    for (var i = 0; i < kDecisionStyleDisplayOrder.length; i++)
      kDecisionStyleDisplayOrder[i]: i,
  };
  final ranked = [...DecisionStyle.values]
    ..sort((a, b) {
      final cmp = (scores[b.id] ?? 0).compareTo(scores[a.id] ?? 0);
      if (cmp != 0) return cmp;
      return order[a]!.compareTo(order[b]!);
    });

  final top2 = ranked.take(2).toList();
  final lowest = ranked.last;

  // "Notably low" = >20pts below the user's mean of all five.
  final mean = scores.values.fold<int>(0, (a, b) => a + b) / scores.length;
  final lowestScore = scores[lowest.id] ?? 0;
  final notablyLow = (mean - lowestScore) > 20 ? lowest : null;

  return DecisionStyleScores(
    scores: scores,
    top2: top2,
    notablyLow: notablyLow,
  );
}

// ── Headline + subtitle for the landing card ─────────────────────────

/// Builds the headline + subtitle stored alongside the result so the
/// assessments landing screen can render the card without re-running
/// scoring code.
({String headline, String subtitle}) buildSummaryCopy(
  DecisionStyleScores scores,
) {
  final a = metaFor(scores.top2[0]);
  final b = metaFor(scores.top2[1]);
  final headline = '${a.name} + ${b.name}';

  // Hand-picked one-liners for popular blends, with a generic fallback.
  // Keys are sorted alphabetically by id so order on the result page
  // doesn't change the lookup.
  final pair = [scores.top2[0].id, scores.top2[1].id]..sort();
  final key = '${pair[0]}|${pair[1]}';

  const blends = <String, String>{
    'intuitive|rational':
        'You research thoroughly, then trust your gut on the call.',
    'dependent|rational':
        'You think it through carefully and gather wise counsel before deciding.',
    'avoidant|rational':
        'You weigh choices deeply \u2014 sometimes a little too long.',
    'rational|spontaneous':
        'You plan when stakes are high and move fast when they aren\u2019t.',
    'dependent|intuitive':
        'You read situations on instinct and check in with people you trust.',
    'avoidant|intuitive':
        'You wait for the right moment, then move on a feeling.',
    'intuitive|spontaneous':
        'You feel the moment and act on it \u2014 fast.',
    'avoidant|dependent':
        'A gentle decider \u2014 you take your time and lean on others.',
    'dependent|spontaneous':
        'You ask around quickly, then go with the vibe.',
    'avoidant|spontaneous':
        'You stall for a while, then commit suddenly when something clicks.',
  };

  final subtitle = blends[key] ??
      'You blend ${a.name.toLowerCase()} and ${b.name.toLowerCase()} '
          'instincts when the stakes get real.';

  return (headline: headline, subtitle: subtitle);
}
