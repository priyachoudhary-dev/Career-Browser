// Scoring for the IPIP Big Five 50-item bank.
//
// Pipeline:
//   1. The respondent answers every item with a [LikertResponse] (1..5).
//   2. For each scale, sum the (reverse-adjusted) contributions of its 10
//      items → raw score in [10..50].
//   3. Linear rescale to a 0..100 "display score" purely for UX:
//        display = ((raw - 10) / 40 * 100).round()
//      This is NOT a normed T-score — we have no normative sample and this
//      product is for self-reflection, not clinical assessment. Documented
//      explicitly so future readers don't mistake it for a percentile.
//   4. Neuroticism is inverted to Emotional Stability ('S') for display:
//        rawS = 60 - rawN          (raw S also in [10..50])
//        displayS = ((rawS - 10) / 40 * 100).round()
//
// Headline / subtitle / career-hint lookups also live here so the screen
// can be a thin presenter.

import '../assessment_models.dart';
import 'big_five_items.dart';

/// Result of scoring a completed 50-item bank.
class BigFiveScores {
  const BigFiveScores({
    required this.raw,
    required this.display,
  });

  /// Raw Likert sums, keyed by INPUT scale id (O, C, E, A, N). Each in
  /// [10..50]. Note: this preserves 'N' (Neuroticism) for completeness.
  final Map<String, int> raw;

  /// 0..100 display scores keyed by DISPLAY scale id (O, C, E, A, S).
  /// Note: 'S' (Emotional Stability) is the inverse of 'N'.
  final Map<String, int> display;
}

/// Compute raw + display scores from a complete map of responses.
///
/// [responses] must contain a [LikertResponse] for every item in
/// [kBigFiveItems], keyed by `AssessmentItem.id`.
BigFiveScores scoreBigFive(Map<String, LikertResponse> responses) {
  final rawSums = <String, int>{'O': 0, 'C': 0, 'E': 0, 'A': 0, 'N': 0};

  for (final item in kBigFiveItems) {
    final r = responses[item.id];
    assert(r != null, 'Missing response for item ${item.id}');
    rawSums[item.scaleId] = (rawSums[item.scaleId] ?? 0) +
        scoreContribution(r!, reverseScored: item.reverseScored);
  }

  // Invert N → S for display. Raw N is in [10..50]; the inverse is the same
  // range (a respondent scoring 50 on N maps to 10 on S, and vice versa).
  final rawStability = 60 - (rawSums['N'] ?? 30);

  int toDisplay(int raw) =>
      (((raw - 10) / 40.0) * 100).round().clamp(0, 100);

  final display = <String, int>{
    'O': toDisplay(rawSums['O']!),
    'C': toDisplay(rawSums['C']!),
    'E': toDisplay(rawSums['E']!),
    'A': toDisplay(rawSums['A']!),
    'S': toDisplay(rawStability),
  };

  return BigFiveScores(raw: rawSums, display: display);
}

/// The top two display-scale ids in [scores.display], highest first.
/// Ties are broken by [BigFiveScale.displayOrder] for stable output.
List<String> topTwoScales(BigFiveScores scores) {
  final ordered = [...BigFiveScale.displayOrder]
    ..sort((a, b) {
      final da = scores.display[a] ?? 0;
      final db = scores.display[b] ?? 0;
      if (da != db) return db.compareTo(da);
      return BigFiveScale.displayOrder.indexOf(a)
          .compareTo(BigFiveScale.displayOrder.indexOf(b));
    });
  return ordered.take(2).toList(growable: false);
}

// ── Headline / subtitle / hints lookups ──────────────────────────────────
//
// Top-two display traits map to a friendly personality headline and three
// career hints. Pairs are unordered; we look up by canonicalised key.

String _pairKey(String a, String b) {
  // Canonical order so {E, O} and {O, E} collide.
  final ids = [a, b]..sort();
  return '${ids[0]}+${ids[1]}';
}

/// Friendly 1-line personality headline keyed by the top-two pair.
/// All 10 unordered pairs of {O, C, E, A, S} are covered.
const Map<String, String> _kHeadlines = {
  'C+O': 'Thoughtful planner',
  'E+O': 'Open-minded explorer',
  'A+O': 'Warm dreamer',
  'O+S': 'Calm and curious thinker',
  'C+E': 'Driven achiever',
  'A+C': 'Steady and caring',
  'C+S': 'Grounded and reliable',
  'A+E': 'Warm connector',
  'E+S': 'Easy-going and sociable',
  'A+S': 'Calm and caring',
};

/// Three career hints per unordered pair (top-two traits).
const Map<String, List<String>> _kCareerHints = {
  'C+O': [
    'Roles that mix big ideas with disciplined execution — research, '
        'design, product strategy, architecture.',
    'You may enjoy work where you turn complex problems into clear plans — '
        'engineering, data science, UX research.',
    'Long-form crafts reward your blend of imagination and grit — writing, '
        'film-making, academia.',
  ],
  'E+O': [
    'Try fields where you explore ideas and share them with people — '
        'journalism, teaching, content creation, public speaking.',
    'You may thrive in roles that need fresh thinking and persuasion — '
        'marketing, advertising, entrepreneurship, politics.',
    'Travel, storytelling and discovery-heavy work suit you — diplomacy, '
        'documentary, hospitality.',
  ],
  'A+O': [
    'Helping people think and grow could be a great fit — counselling, '
        'coaching, art therapy, teaching.',
    'You may enjoy creative work with a human cause — design for social '
        'good, illustration, healthcare communication.',
    'Look at NGO and policy roles where empathy meets imagination — public '
        'health, education reform, community design.',
  ],
  'O+S': [
    'Calm and curious is a researcher\'s mindset — science, data analysis, '
        'law, philosophy, engineering R&D.',
    'You can hold complex problems without panicking — try strategy, '
        'consulting, software architecture.',
    'Long, focused, intellectual crafts suit you — chess, mathematics, '
        'writing, music composition.',
  ],
  'C+E': [
    'You could lead and deliver — operations, project management, business '
        'development, civil services.',
    'Look at performance-driven team roles — sales leadership, sports '
        'coaching, event production, entrepreneurship.',
    'Fields where reliability earns trust shine for you — banking, law, '
        'consulting, hospitality management.',
  ],
  'A+C': [
    'You\'re a dream teammate for care professions — medicine, nursing, '
        'social work, teaching, paediatrics.',
    'Roles where you organise help for others suit you — non-profit '
        'leadership, HR, school administration.',
    'Long-term service careers reward your steadiness — public sector, '
        'civil services, child development.',
  ],
  'C+S': [
    'High-stakes precision careers fit your calm focus — surgery, '
        'aviation, accounting, audit, software engineering.',
    'You can run things smoothly when others panic — operations, supply '
        'chain, defence, emergency services.',
    'Long-term roles built on discipline reward you — research, law, '
        'finance, classical arts.',
  ],
  'A+E': [
    'People-facing roles light you up — teaching, healthcare, hospitality, '
        'HR, customer success.',
    'You\'d shine in jobs that need warmth and persuasion — sales, '
        'fundraising, community organising, public relations.',
    'Look at coaching, mentoring or front-line care — counselling, '
        'paediatric medicine, social work.',
  ],
  'E+S': [
    'Pressure-cooker, people-heavy roles suit you — emergency response, '
        'live performance, broadcasting, trading.',
    'You can lead in chaos — politics, crisis communications, sports '
        'captaincy, event production.',
    'Public-facing leadership roles fit your steady, social energy — law, '
        'business, civil services.',
  ],
  'A+S': [
    'You bring calm care wherever you go — medicine, nursing, counselling, '
        'paediatrics, hospice work.',
    'Mediator-style roles suit you — HR, diplomacy, mediation, community '
        'leadership.',
    'Long-term helping crafts reward your steady warmth — teaching, '
        'social work, therapy, NGO leadership.',
  ],
};

/// Pick a friendly 1-line headline from the top-two display scales.
String headlineFor(BigFiveScores scores) {
  final top = topTwoScales(scores);
  final key = _pairKey(top[0], top[1]);
  return _kHeadlines[key] ?? 'A unique mix';
}

/// "High in X and Y." subtitle, using the canonical trait names. Matches
/// the example phrasing in the assessment spec.
String subtitleFor(BigFiveScores scores) {
  final top = topTwoScales(scores);
  final a = kBigFiveMeta[top[0]]!.shortName;
  final b = kBigFiveMeta[top[1]]!.shortName;
  return 'High in $a and $b.';
}

/// Three short career hints for the top-two pair. Falls back to a generic
/// strengths-first prompt if the pair somehow isn't in the lookup.
List<String> careerHintsFor(BigFiveScores scores) {
  final top = topTwoScales(scores);
  final key = _pairKey(top[0], top[1]);
  final hints = _kCareerHints[key];
  if (hints != null) return hints;
  return const [
    'Look at careers that let you use your top strengths daily.',
    'Try job-shadowing or short internships in fields you find curious.',
    'Re-take this in a year — your personality can keep developing!',
  ];
}
