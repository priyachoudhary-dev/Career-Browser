// Pure functions for scoring the RIASEC quiz and mapping the result onto
// the app's profession catalog. No Flutter imports — keeps it testable.

import '../assessment_models.dart';
import '../../data/profession.dart';
import 'riasec_items.dart';

/// Result of grading a completed RIASEC quiz.
class RiasecScores {
  RiasecScores({
    required this.byLetter,
    required this.hollandCode,
  });

  /// Raw sums per scale, e.g. `{ 'R': 24, 'I': 31, ... }`. Each value lies
  /// in `[10..50]` for the 60-item bank (10 items × 1–5 Likert).
  final Map<String, int> byLetter;

  /// Top-three letters by score, e.g. `'IAS'`. Ties are broken by the
  /// canonical RIASEC order (R, I, A, S, E, C) — i.e. the order on
  /// Holland's hexagon, which is the standard convention.
  final String hollandCode;

  int operator [](String letter) => byLetter[letter.toUpperCase()] ?? 0;

  /// Maximum possible raw score on any single scale, given the item bank.
  static int maxPerScale = 10 * 5;
}

/// Sum the user's responses by scale and pick the top-three Holland code.
///
/// `responses` is keyed by [AssessmentItem.id]. Missing items contribute 0
/// (the quiz UI prevents this in practice — every item must be answered).
RiasecScores scoreRiasec(Map<String, LikertResponse> responses) {
  final byLetter = <String, int>{for (final s in kRiasecScales) s.letter: 0};

  for (final item in kRiasecItems) {
    final r = responses[item.id];
    if (r == null) continue;
    byLetter[item.scaleId] = (byLetter[item.scaleId] ?? 0) +
        scoreContribution(r, reverseScored: item.reverseScored);
  }

  // Sort by score desc, then by canonical RIASEC order for stable tie-break.
  final canonicalOrder = {
    for (var i = 0; i < kRiasecScales.length; i++) kRiasecScales[i].letter: i,
  };
  final sorted = byLetter.entries.toList()
    ..sort((a, b) {
      final cmp = b.value.compareTo(a.value);
      if (cmp != 0) return cmp;
      return canonicalOrder[a.key]!.compareTo(canonicalOrder[b.key]!);
    });

  final hollandCode = sorted.take(3).map((e) => e.key).join();
  return RiasecScores(byLetter: byLetter, hollandCode: hollandCode);
}

// ── Profession ↔ RIASEC heuristic ──────────────────────────────────────

/// Returns RIASEC weight vector for a profession category. Primary letter
/// weighs 2.0, secondary 1.0, others 0.0. Case-insensitive, with substring
/// matching so backend variants like "Engineering" or "Tech" still hit.
Map<String, double> riasecWeightsForCategory(String category) {
  final c = category.toLowerCase();

  // Order matters — first matching rule wins. More specific patterns first.
  final rules = <(_Matcher, String, String)>[
    (_contains(['health', 'medic']),                'S', 'I'),
    (_contains(['engineering', 'tech', 'technology']), 'R', 'I'),
    (_contains(['science']),                        'I', 'R'),
    (_contains(['creative', 'media', 'art', 'design']), 'A', 'E'),
    (_contains(['business', 'finance', 'commerce']), 'E', 'C'),
    (_contains(['public service', 'law', 'government', 'civil services']), 'S', 'E'),
    (_contains(['hospitality', 'trade', 'craft']), 'R', 'S'),
    (_contains(['environment', 'agriculture', 'farming', 'nature']), 'R', 'I'),
    (_contains(['emerging', 'future']),             'I', 'A'),
  ];

  for (final (matches, primary, secondary) in rules) {
    if (matches(c)) return _weights(primary: primary, secondary: secondary);
  }

  // Unknown category → tiny balanced bias so the profession still ranks
  // somewhere reasonable based on the user's overall enthusiasm.
  return {for (final s in kRiasecScales) s.letter: 0.5};
}

typedef _Matcher = bool Function(String);
_Matcher _contains(List<String> needles) =>
    (s) => needles.any(s.contains);

Map<String, double> _weights({required String primary, required String secondary}) {
  return {
    for (final s in kRiasecScales)
      s.letter: s.letter == primary ? 2.0 : (s.letter == secondary ? 1.0 : 0.0),
  };
}

/// Score one profession against the user's RIASEC scores. Higher = better fit.
double scoreProfessionForUser(Profession p, RiasecScores user) {
  final weights = riasecWeightsForCategory(p.category);
  double total = 0;
  weights.forEach((letter, w) {
    total += w * user[letter];
  });
  return total;
}

/// Rank a list of professions for a given user and return the top [topN].
List<Profession> topProfessionsForUser(
  List<Profession> all,
  RiasecScores user, {
  int topN = 8,
}) {
  if (all.isEmpty) return const [];
  final scored = all
      .map((p) => (p, scoreProfessionForUser(p, user)))
      .toList()
    ..sort((a, b) => b.$2.compareTo(a.$2));
  return scored.take(topN).map((t) => t.$1).toList();
}

// ── Summary copy for the landing card / result hero ────────────────────

/// Builds the headline / subtitle stored in [AssessmentStorage] so the
/// assessments landing screen can show the result without re-loading the
/// scoring code.
({String headline, String subtitle}) buildSummaryCopy(RiasecScores scores) {
  final top3 = scores.hollandCode
      .split('')
      .map(riasecScaleOf)
      .toList();

  final headline = top3.map((s) => s.name).join(' \u00B7 ');

  // Subtitle: short, India-aware, plain language. Pulls a leading verb
  // phrase from each top scale.
  const verbs = <String, String>{
    'R': 'building',
    'I': 'thinking',
    'A': 'creating',
    'S': 'helping',
    'E': 'leading',
    'C': 'organising',
  };
  final verb1 = verbs[top3[0].letter] ?? '';
  final verb2 = verbs[top3[1].letter] ?? '';
  final verb3 = verbs[top3[2].letter] ?? '';
  final subtitle = 'You lean toward $verb1, $verb2, and $verb3.';

  return (headline: headline, subtitle: subtitle);
}
