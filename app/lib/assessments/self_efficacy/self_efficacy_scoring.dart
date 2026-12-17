// Scoring for the General Self-Efficacy Scale (GSE).
//
// Each of the 10 items is answered on a 4-point Likert scale (1–4). The
// raw score is the sum (range 10–40); we additionally normalise to 0–100
// for display so the result number is easier to read at a glance:
//
//   normalised = ((raw - 10) / 30) * 100
//
// Bands are framed positively at every level — self-efficacy is a *state*
// that grows with experience, not a fixed trait.

import 'package:flutter/foundation.dart';

import 'self_efficacy_items.dart';

/// Result of a completed GSE quiz.
@immutable
class SelfEfficacyResult {
  const SelfEfficacyResult({
    required this.raw,
    required this.normalised,
    required this.band,
    required this.headline,
    required this.subtitle,
  });

  /// Raw GSE total (sum of 10 items, each 1–4). Range: 10–40.
  final int raw;

  /// Normalised 0–100 score. Range: 0–100, integer-rounded.
  final int normalised;

  /// Band label for the [normalised] score (e.g. "Solid confidence").
  final String band;

  /// Short result headline for the storage card (e.g. "Solid confidence · 73/100").
  final String headline;

  /// One-line subtitle giving slightly more context.
  final String subtitle;
}

/// Compute the scored result from the user's 10 raw answers (each 1–4, in
/// the order shown to the user).
///
/// Throws an [ArgumentError] if any answer is outside 1–4 or the wrong
/// number of answers was supplied — both should be impossible from the
/// quiz UI but are cheap to assert.
SelfEfficacyResult scoreSelfEfficacy(List<int> answers) {
  if (answers.length != kSelfEfficacyItemCount) {
    throw ArgumentError(
      'Expected $kSelfEfficacyItemCount answers, got ${answers.length}.',
    );
  }
  var raw = 0;
  for (final a in answers) {
    if (a < 1 || a > 4) {
      throw ArgumentError('Answer out of range (1–4): $a');
    }
    raw += a;
  }
  final normalised = (((raw - 10) / 30.0) * 100).round().clamp(0, 100);
  final band = bandFor(normalised);
  return SelfEfficacyResult(
    raw: raw,
    normalised: normalised,
    band: band,
    headline: '$band · $normalised/100',
    subtitle: subtitleFor(band),
  );
}

/// Band labels follow the spec:
///   normalised < 40            → Building confidence
///   40 ≤ normalised < 60       → Steady confidence
///   60 ≤ normalised < 80       → Solid confidence
///   normalised ≥ 80            → High confidence
String bandFor(int normalised) {
  if (normalised < 40) return 'Building confidence';
  if (normalised < 60) return 'Steady confidence';
  if (normalised < 80) return 'Solid confidence';
  return 'High confidence';
}

/// Short subtitle saved alongside each band — shown on the assessments
/// landing card so the user remembers their result at a glance.
String subtitleFor(String band) {
  switch (band) {
    case 'Building confidence':
      return "You're growing your sense that you can shape what's next.";
    case 'Steady confidence':
      return 'You meet most situations with a workable, level-headed belief in yourself.';
    case 'Solid confidence':
      return 'You generally trust your ability to handle what comes.';
    case 'High confidence':
      return 'You bring a strong, dependable belief in your own capability.';
    default:
      return '';
  }
}

/// Two- to three-sentence result interpretation. Frames the score in a
/// career context and reminds the user it's a *state*, not a fixed trait.
String interpretationFor(String band) {
  switch (band) {
    case 'Building confidence':
      return "Right now, big career moves can feel a little daunting — and "
          'that is completely normal. Self-efficacy is not a fixed trait; '
          'it grows every time you tackle something hard and come out the '
          'other side. Treat this score as a starting line, not a verdict.';
    case 'Steady confidence':
      return 'You bring a fair, level-headed belief that you can handle '
          'most challenges that come your way. In careers, that quiet '
          'confidence helps you start things, finish things, and keep '
          "going through setbacks. It's a state you can keep growing.";
    case 'Solid confidence':
      return "You generally back yourself to figure things out — a real "
          'asset when career paths get ambiguous or new skills are needed. '
          "Confidence isn't a fixed personality trait though; keep "
          'stretching into challenges and your sense of capability keeps '
          'compounding.';
    case 'High confidence':
      return 'You carry a strong, durable belief that you can shape '
          "outcomes through effort. That's a powerful career asset — it "
          "fuels initiative, recovery from setbacks, and ambitious goals. "
          "Just remember confidence is a state you maintain, not a trophy: "
          'keep seeking real challenges that test it.';
    default:
      return '';
  }
}

/// Three actionable suggestions drawn from Bandura's four sources of
/// self-efficacy: mastery experiences, vicarious experiences (role
/// models), and verbal persuasion / self-talk. Same 3 for every band —
/// per the spec, framing is positive at every level.
const List<SelfEfficacySuggestion> kSelfEfficacySuggestions = [
  SelfEfficacySuggestion(
    icon: SuggestionIcon.mastery,
    title: 'Stack small wins',
    body: "Pick one challenge this week that's a little beyond easy and "
        'finish it. Each completed-but-stretchy task gives your brain '
        "concrete evidence — Bandura's #1 source of self-efficacy.",
  ),
  SelfEfficacySuggestion(
    icon: SuggestionIcon.roleModel,
    title: 'Find someone like you, succeeding',
    body: 'Watching a person whose path resembles yours navigate a hard '
        'thing quietly raises your sense of what is possible. Read, '
        "follow, or DM one person whose career you admire this week.",
  ),
  SelfEfficacySuggestion(
    icon: SuggestionIcon.selfTalk,
    title: 'Reframe the inner voice',
    body: "Catch yourself saying 'I can't' and add 'yet'. Small language "
        "shifts compound: persuasive, kind self-talk is the third pillar "
        'of how confidence grows.',
  ),
];

/// Categorical icon pick (kept enum-side so the View layer owns the
/// actual [IconData] mapping, keeping this file widget-free).
enum SuggestionIcon { mastery, roleModel, selfTalk }

/// One bullet on the result page.
@immutable
class SelfEfficacySuggestion {
  const SelfEfficacySuggestion({
    required this.icon,
    required this.title,
    required this.body,
  });

  final SuggestionIcon icon;
  final String title;
  final String body;
}
