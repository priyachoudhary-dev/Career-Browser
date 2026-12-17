// IPIP Big Five Factor Markers — 50-item key (Goldberg, 1992).
//
// Item bank reproduced verbatim from the International Personality Item Pool:
// https://ipip.ori.org/newBigFive5broadKey.htm
//
// IPIP materials are in the PUBLIC DOMAIN: "Items in the International
// Personality Item Pool are in the public domain ... they can be used for
// any purpose without permission or fee." (IPIP front page, Goldberg et al.)
//
// Five scales, ten items each:
//   E — Extraversion              (Factor I)
//   A — Agreeableness             (Factor II)
//   C — Conscientiousness         (Factor III)
//   N — Neuroticism               (Factor IV — IPIP labels this "Emotional
//                                  Stability"; we store the raw scale as N
//                                  and INVERT it at display time to keep the
//                                  framing positive: "Calm under stress")
//   O — Openness / Intellect      (Factor V)
//
// `reverseScored` mirrors the official IPIP key (lines marked "– keyed"
// on the source page). Each item's raw 1–5 Likert response is converted to a
// 1–5 contribution via `scoreContribution()` in `assessment_models.dart`,
// then summed to a raw scale score in [10..50]. See `big_five_scoring.dart`.

import '../assessment_models.dart';

/// Scale id constants (single letters keep the storage JSON compact).
class BigFiveScale {
  static const String openness = 'O';
  static const String conscientiousness = 'C';
  static const String extraversion = 'E';
  static const String agreeableness = 'A';
  static const String neuroticism = 'N';

  /// Synthetic id used in `displayScores` for the N-inverted "Emotional
  /// Stability" display value. Not a real input scale.
  static const String stability = 'S';

  /// Iteration order used everywhere in the UI (intro chips, bar charts).
  /// Picked for a friendly reading order — not psychometrically significant.
  static const List<String> displayOrder = [
    openness,
    conscientiousness,
    extraversion,
    agreeableness,
    stability,
  ];
}

/// All 50 IPIP Big-Five Factor Marker items, in scale-grouped order.
///
/// At runtime the quiz UI shuffles a copy of this list (with a per-session
/// seed) before showing items, so the respondent never sees them grouped by
/// scale.
const List<AssessmentItem> kBigFiveItems = <AssessmentItem>[
  // ── Extraversion (E) ── 5 forward + 5 reverse ──────────────────────────
  AssessmentItem(id: 'E1',  scaleId: 'E', text: 'I am the life of the party.'),
  AssessmentItem(id: 'E2',  scaleId: 'E', text: "I don't talk a lot.",
      reverseScored: true),
  AssessmentItem(id: 'E3',  scaleId: 'E', text: 'I feel comfortable around people.'),
  AssessmentItem(id: 'E4',  scaleId: 'E', text: 'I keep in the background.',
      reverseScored: true),
  AssessmentItem(id: 'E5',  scaleId: 'E', text: 'I start conversations.'),
  AssessmentItem(id: 'E6',  scaleId: 'E', text: 'I have little to say.',
      reverseScored: true),
  AssessmentItem(id: 'E7',  scaleId: 'E',
      text: 'I talk to a lot of different people at parties.'),
  AssessmentItem(id: 'E8',  scaleId: 'E',
      text: "I don't like to draw attention to myself.",
      reverseScored: true),
  AssessmentItem(id: 'E9',  scaleId: 'E',
      text: "I don't mind being the centre of attention."),
  AssessmentItem(id: 'E10', scaleId: 'E', text: 'I am quiet around strangers.',
      reverseScored: true),

  // ── Agreeableness (A) ── 6 forward + 4 reverse ─────────────────────────
  AssessmentItem(id: 'A1', scaleId: 'A',
      text: 'I feel little concern for others.', reverseScored: true),
  AssessmentItem(id: 'A2', scaleId: 'A', text: 'I am interested in people.'),
  AssessmentItem(id: 'A3', scaleId: 'A', text: 'I insult people.',
      reverseScored: true),
  AssessmentItem(id: 'A4', scaleId: 'A',
      text: "I sympathise with others' feelings."),
  AssessmentItem(id: 'A5', scaleId: 'A',
      text: "I am not interested in other people's problems.",
      reverseScored: true),
  AssessmentItem(id: 'A6', scaleId: 'A', text: 'I have a soft heart.'),
  AssessmentItem(id: 'A7', scaleId: 'A',
      text: 'I am not really interested in others.', reverseScored: true),
  AssessmentItem(id: 'A8', scaleId: 'A', text: 'I take time out for others.'),
  AssessmentItem(id: 'A9', scaleId: 'A', text: "I feel others' emotions."),
  AssessmentItem(id: 'A10', scaleId: 'A', text: 'I make people feel at ease.'),

  // ── Conscientiousness (C) ── 6 forward + 4 reverse ─────────────────────
  AssessmentItem(id: 'C1', scaleId: 'C', text: 'I am always prepared.'),
  AssessmentItem(id: 'C2', scaleId: 'C', text: 'I leave my belongings around.',
      reverseScored: true),
  AssessmentItem(id: 'C3', scaleId: 'C', text: 'I pay attention to details.'),
  AssessmentItem(id: 'C4', scaleId: 'C', text: 'I make a mess of things.',
      reverseScored: true),
  AssessmentItem(id: 'C5', scaleId: 'C', text: 'I get chores done right away.'),
  AssessmentItem(id: 'C6', scaleId: 'C',
      text: 'I often forget to put things back in their proper place.',
      reverseScored: true),
  AssessmentItem(id: 'C7', scaleId: 'C', text: 'I like order.'),
  AssessmentItem(id: 'C8', scaleId: 'C', text: 'I shirk my duties.',
      reverseScored: true),
  AssessmentItem(id: 'C9', scaleId: 'C', text: 'I follow a schedule.'),
  AssessmentItem(id: 'C10', scaleId: 'C', text: 'I am exacting in my work.'),

  // ── Neuroticism (N) ── 8 forward + 2 reverse ───────────────────────────
  // Reverse-keyed items load on Emotional Stability per IPIP; when stored
  // as raw N, "Am relaxed" and "Seldom feel blue" must be inverted so high
  // agreement contributes a LOW raw N score.
  AssessmentItem(id: 'N1', scaleId: 'N', text: 'I get stressed out easily.'),
  AssessmentItem(id: 'N2', scaleId: 'N', text: 'I am relaxed most of the time.',
      reverseScored: true),
  AssessmentItem(id: 'N3', scaleId: 'N', text: 'I worry about things.'),
  AssessmentItem(id: 'N4', scaleId: 'N', text: 'I seldom feel blue.',
      reverseScored: true),
  AssessmentItem(id: 'N5', scaleId: 'N', text: 'I am easily disturbed.'),
  AssessmentItem(id: 'N6', scaleId: 'N', text: 'I get upset easily.'),
  AssessmentItem(id: 'N7', scaleId: 'N', text: 'I change my mood a lot.'),
  AssessmentItem(id: 'N8', scaleId: 'N', text: 'I have frequent mood swings.'),
  AssessmentItem(id: 'N9', scaleId: 'N', text: 'I get irritated easily.'),
  AssessmentItem(id: 'N10', scaleId: 'N', text: 'I often feel blue.'),

  // ── Openness / Intellect (O) ── 7 forward + 3 reverse ──────────────────
  AssessmentItem(id: 'O1', scaleId: 'O', text: 'I have a rich vocabulary.'),
  AssessmentItem(id: 'O2', scaleId: 'O',
      text: 'I have difficulty understanding abstract ideas.',
      reverseScored: true),
  AssessmentItem(id: 'O3', scaleId: 'O', text: 'I have a vivid imagination.'),
  AssessmentItem(id: 'O4', scaleId: 'O',
      text: 'I am not interested in abstract ideas.', reverseScored: true),
  AssessmentItem(id: 'O5', scaleId: 'O', text: 'I have excellent ideas.'),
  AssessmentItem(id: 'O6', scaleId: 'O',
      text: 'I do not have a good imagination.', reverseScored: true),
  AssessmentItem(id: 'O7', scaleId: 'O',
      text: 'I am quick to understand things.'),
  AssessmentItem(id: 'O8', scaleId: 'O', text: 'I use difficult words.'),
  AssessmentItem(id: 'O9', scaleId: 'O',
      text: 'I spend time reflecting on things.'),
  AssessmentItem(id: 'O10', scaleId: 'O', text: 'I am full of ideas.'),
];

/// Friendly metadata for each displayed scale (O, C, E, A, S).
///
/// All five traits are framed as STRENGTHS at both ends. Low scores are not
/// pathologised — e.g. low Extraversion is "reflective", not "shy"; high
/// Neuroticism (= low Stability) is "tuned-in to emotions", not "anxious".
class BigFiveScaleMeta {
  const BigFiveScaleMeta({
    required this.id,
    required this.shortName,
    required this.friendlyName,
    required this.tagline,
    required this.highLine,
    required this.lowLine,
    required this.emoji,
  });

  /// Scale id used in `displayScores` (O/C/E/A/S — note S, not N).
  final String id;

  /// Plain trait name ("Openness").
  final String shortName;

  /// Friendlier name shown as the bar's title ("Curiosity & imagination").
  final String friendlyName;

  /// Sub-heading shown on the intro chip — 2-3 word teaser.
  final String tagline;

  /// One-line strength-framed interpretation when displayScore ≥ 50.
  final String highLine;

  /// One-line strength-framed interpretation when displayScore < 50.
  final String lowLine;

  /// Decorative emoji for the bar header.
  final String emoji;
}

const Map<String, BigFiveScaleMeta> kBigFiveMeta = {
  'O': BigFiveScaleMeta(
    id: 'O',
    shortName: 'Openness',
    friendlyName: 'Curiosity & imagination',
    tagline: 'New ideas, art, big questions',
    highLine: 'You love new ideas, fresh perspectives, and dreaming up '
        'what could be.',
    lowLine: "You're practical and grounded — you trust what already works.",
    emoji: '🎨',
  ),
  'C': BigFiveScaleMeta(
    id: 'C',
    shortName: 'Conscientiousness',
    friendlyName: 'Organisation & follow-through',
    tagline: 'Plans, focus, getting it done',
    highLine: 'You plan ahead, finish what you start, and people can count '
        'on you.',
    lowLine: "You're flexible and spontaneous — great at improvising when "
        'plans change.',
    emoji: '🗂️',
  ),
  'E': BigFiveScaleMeta(
    id: 'E',
    shortName: 'Extraversion',
    friendlyName: 'Energy from people',
    tagline: 'Talking, leading, being out there',
    highLine: 'Being around people fires you up — you love to talk, lead and '
        'connect.',
    lowLine: "You're reflective and recharge in quiet — your best thinking "
        'happens in focused, calm spaces.',
    emoji: '🗣️',
  ),
  'A': BigFiveScaleMeta(
    id: 'A',
    shortName: 'Agreeableness',
    friendlyName: 'Warmth & cooperation',
    tagline: 'Caring, listening, helping',
    highLine: "You're warm and tuned-in to others — people feel safe around "
        'you.',
    lowLine: "You're direct and willing to push back — honest feedback is "
        'your gift.',
    emoji: '🤝',
  ),
  // Emotional Stability — N-inverted, framed positively at BOTH ends.
  'S': BigFiveScaleMeta(
    id: 'S',
    shortName: 'Emotional Stability',
    friendlyName: 'Calm under stress',
    tagline: 'Cool head, steady mood',
    highLine: 'You stay calm under pressure and roll with setbacks.',
    lowLine: 'You feel things deeply and are tuned-in to emotions — a real '
        'superpower for art, story, and connection.',
    emoji: '🧘',
  ),
};
