// Scoring for the combined Growth Mindset + Locus of Control short scale.
//
// Each subscale has 6 items (a mix of forward and reverse-keyed). For a
// completed quiz we:
//   1. Apply reverse-keying via `scoreContribution` so every contribution
//      is on the SAME 1..5 axis (5 = more growth / more internal).
//   2. Average the 6 contributions per subscale → mean in [1, 5].
//   3. Linear-rescale to 0..100 for display:
//        score = ((mean - 1) / 4 * 100).round()
//   4. Threshold both subscales at 50 to assign a quadrant label.
//
// This is a self-reflection score, NOT a clinical or normed measure. The
// 50 threshold is a visual midpoint, not a population norm.

import '../assessment_models.dart';
import 'growth_mindset_items.dart';

/// Result of scoring the 12-item combined scale.
class GrowthMindsetScores {
  const GrowthMindsetScores({
    required this.growth,
    required this.internal,
  });

  /// 0..100 — higher means more growth-oriented (abilities are malleable).
  final int growth;

  /// 0..100 — higher means more internal locus (you steer outcomes).
  final int internal;

  /// Quadrant label derived from the two scores. Threshold strictly > 50.
  GrowthMindsetQuadrant get quadrant {
    final g = growth > 50;
    final i = internal > 50;
    if (g && i) return GrowthMindsetQuadrant.driver;
    if (g && !i) return GrowthMindsetQuadrant.believer;
    if (!g && i) return GrowthMindsetQuadrant.realist;
    return GrowthMindsetQuadrant.spectator;
  }
}

/// The four labelled quadrants of the (growth × internal) plane.
///
/// Every quadrant carries a positive readback — the framing is "where
/// you're standing today", never "the bad one".
enum GrowthMindsetQuadrant {
  /// growth > 50 AND internal > 50.
  driver(
    label: 'Driver',
    headline: 'Driver mindset',
    subtitle: 'You believe you can grow and that you steer the wheel.',
    interpretation:
        "You see ability as something you build, and outcomes as something "
        "you shape. That combination is rocket fuel for any career: when "
        "things get hard, you reach for effort and a plan instead of "
        "pulling back. The work now is to keep stretching — pick goals "
        "that scare you a little and trust your ability to grow into them.",
    hints: [
      'Set a challenging 3-month learning goal that matters to you, write '
          'down weekly checkpoints, and review honestly each Sunday.',
      'Find a mentor who is two steps ahead of where you want to be — '
          'their feedback will accelerate growth more than going solo.',
      'When you hit a setback, ask "what is this trying to teach me?" '
          'before "whose fault is this?". Reflection turns failures into '
          "data you'll use later.",
    ],
  ),

  /// growth > 50 AND internal ≤ 50.
  believer(
    label: 'Believer',
    headline: 'Believer mindset',
    subtitle: 'You trust that growth is possible — now grab the wheel.',
    interpretation:
        "You believe people can get smarter, kinder, and more skilled with "
        "effort — that's a genuine advantage. Right now, though, you may "
        "feel that bigger forces (luck, gatekeepers, circumstance) decide "
        "the actual outcomes. The most actionable shift in this report is "
        "yours to make: prove to yourself, in small ways, that your "
        "actions move the needle.",
    hints: [
      'Pick one outcome you currently feel is "out of your hands" and '
          'list three concrete actions you fully control that would push '
          "it 5% in your favour. Do one this week.",
      'Track effort vs. result for two weeks — note what you tried and '
          'what happened. The pattern usually shows your influence is '
          'larger than it feels in the moment.',
      "Replace passive phrases (\"I hope\", \"if it works out\") with "
          "active ones (\"I'll try\", \"I'll prepare for X\") in your "
          "self-talk for a week and notice the difference.",
    ],
  ),

  /// growth ≤ 50 AND internal > 50.
  realist(
    label: 'Realist',
    headline: 'Realist mindset',
    subtitle: 'You take responsibility — now expand what you can grow into.',
    interpretation:
        "You take ownership of your choices and don't blame the world when "
        "things go wrong — that's a rare and powerful trait. The growth "
        "edge here is your own ceiling: you may quietly assume some skills "
        "(maths, public speaking, art, leadership) just aren't \"you\". "
        "Decades of learning research say otherwise. Treat ability as "
        "something you can build, and your already-strong sense of "
        "agency turns into compounding progress.",
    hints: [
      'Pick one skill you tell yourself you "just aren\'t good at" and '
          "commit to 20 focused minutes a day for two weeks. Watch what "
          "happens before you judge yourself.",
      'Notice your inner voice — when you say "I\'m not a maths person" '
          "or \"I'm bad at speaking\", swap it for \"I haven't learned "
          "this yet\".",
      'Read Carol Dweck\'s "Mindset" or watch one of her short talks. '
          "Hearing the research first-hand often loosens the fixed beliefs "
          "we picked up at school.",
    ],
  ),

  /// growth ≤ 50 AND internal ≤ 50.
  spectator(
    label: 'Spectator',
    headline: 'Spectator mindset',
    subtitle: "Here's the most freeing mindset shift you can make.",
    interpretation:
        "Right now, life can feel like a movie you're watching rather "
        "than one you're directing — abilities seem fixed, outcomes seem "
        "decided elsewhere. Almost every adult who feels in charge of "
        "their life today started somewhere on this side of the chart. "
        "The shift starts with one small, daily, fully-controlled action — "
        "and a willingness to let that action change what you believe "
        "about yourself.",
    hints: [
      'Start with one small thing you fully control — a 10-minute daily '
          'habit (reading, walking, coding, sketching). Track it for 30 '
          'days and watch what changes about how you see yourself.',
      'Keep a "wins log" — even tiny ones. "I asked the question in '
          'class." "I finished a tough chapter." Reviewing it weekly '
          'rebuilds your sense of agency faster than any pep talk.',
      'Find one story of someone who came from your kind of background '
          "and built a life they love. Read or watch it slowly — proof "
          "stories are how the brain updates beliefs.",
    ],
  );

  const GrowthMindsetQuadrant({
    required this.label,
    required this.headline,
    required this.subtitle,
    required this.interpretation,
    required this.hints,
  });

  /// Short label used on the chart (e.g. "Driver").
  final String label;

  /// Result-page headline (e.g. "Driver mindset").
  final String headline;

  /// One-line subtitle stored alongside the result.
  final String subtitle;

  /// 3-4 sentence positive interpretation of being in this quadrant.
  final String interpretation;

  /// Two-to-three evidence-flavoured "how to grow" hints.
  final List<String> hints;
}

/// Compute subscale scores from a complete map of responses.
///
/// [responses] must contain a [LikertResponse] for every item in
/// [kGrowthMindsetItems], keyed by `AssessmentItem.id`.
GrowthMindsetScores scoreGrowthMindset(Map<String, LikertResponse> responses) {
  var growthSum = 0;
  var growthCount = 0;
  var locusSum = 0;
  var locusCount = 0;

  for (final item in kGrowthMindsetItems) {
    final r = responses[item.id];
    assert(r != null, 'Missing response for item ${item.id}');
    final c = scoreContribution(r!, reverseScored: item.reverseScored);
    if (item.scaleId == GrowthMindsetScale.growth) {
      growthSum += c;
      growthCount += 1;
    } else if (item.scaleId == GrowthMindsetScale.locus) {
      locusSum += c;
      locusCount += 1;
    }
  }

  int rescale(int sum, int count) {
    if (count == 0) return 0;
    final mean = sum / count; // [1, 5]
    return (((mean - 1) / 4.0) * 100).round().clamp(0, 100);
  }

  return GrowthMindsetScores(
    growth: rescale(growthSum, growthCount),
    internal: rescale(locusSum, locusCount),
  );
}
