// Short Grit Scale (Grit-S) — 12-item teen-friendly adaptation.
//
// The Grit construct (Duckworth & colleagues) is a two-factor scale:
//   • Perseverance of Effort (PE) — forward-keyed.
//   • Consistency of Interest (CI) — reverse-keyed (high agreement on a CI
//     item means LOWER grit, so its raw 1..5 response is flipped to 6..raw
//     before scoring; see grit_scoring.dart).
//
// The original Grit-S ships as an 8-item instrument; here we expand to 12
// items (6 PE + 6 CI) so the two subscales are each anchored by enough
// observations to draw a meaningful sub-bar on the result screen, while
// the full quiz still finishes in roughly three minutes.
//
// Items below are ORIGINAL wording, written in the spirit of the Grit-S
// framework but deliberately not reproducing Duckworth's copyrighted item
// text. Construct + framework citation:
//
//   Duckworth, A. L., & Quinn, P. D. (2009). Development and validation of
//   the Short Grit Scale (Grit-S). Journal of Personality Assessment,
//   91(2), 166–174. https://doi.org/10.1080/00223890802634290
//
// The Grit-S item set itself is copyright the authors; only the underlying
// construct + 2-factor structure are reused here.

import '../assessment_models.dart';

/// Subscale ids used by [AssessmentItem.scaleId] and the scoring layer.
class GritScale {
  /// Perseverance of Effort — forward-keyed (high agreement → high grit).
  static const String perseverance = 'PE';

  /// Consistency of Interest — reverse-keyed (high agreement → LOW grit).
  static const String consistency = 'CI';

  /// Stable display order for the two sub-bars on the result screen.
  static const List<String> displayOrder = [perseverance, consistency];
}

/// Friendly metadata used by the result screen's sub-bars.
class GritScaleMeta {
  const GritScaleMeta({
    required this.id,
    required this.shortName,
    required this.friendlyName,
    required this.tagline,
    required this.emoji,
  });

  final String id;
  final String shortName;
  final String friendlyName;
  final String tagline;
  final String emoji;
}

const Map<String, GritScaleMeta> kGritMeta = {
  GritScale.perseverance: GritScaleMeta(
    id: GritScale.perseverance,
    shortName: 'Perseverance',
    friendlyName: 'Perseverance of effort',
    tagline: 'How well you push through when things get hard or boring.',
    emoji: '🔥',
  ),
  GritScale.consistency: GritScaleMeta(
    id: GritScale.consistency,
    shortName: 'Consistency',
    friendlyName: 'Consistency of interest',
    tagline: 'How steady your big goals and passions stay over time.',
    emoji: '🎯',
  ),
};

/// All 12 Grit-S items, grouped by subscale. The quiz UI shuffles a copy
/// of this list per session so items don't appear clustered by scale.
const List<AssessmentItem> kGritItems = <AssessmentItem>[
  // ── Perseverance of Effort (PE) — 6 forward items ────────────────────
  AssessmentItem(
    id: 'PE1',
    scaleId: GritScale.perseverance,
    text: 'I keep working on something even when it gets boring.',
  ),
  AssessmentItem(
    id: 'PE2',
    scaleId: GritScale.perseverance,
    text: 'When I run into setbacks, I push through and keep going.',
  ),
  AssessmentItem(
    id: 'PE3',
    scaleId: GritScale.perseverance,
    text: "I finish what I start, even when it takes months.",
  ),
  AssessmentItem(
    id: 'PE4',
    scaleId: GritScale.perseverance,
    text: "I'm willing to spend years getting really good at something I "
        'care about.',
  ),
  AssessmentItem(
    id: 'PE5',
    scaleId: GritScale.perseverance,
    text: 'I work hard on a goal even when other people around me give up.',
  ),
  AssessmentItem(
    id: 'PE6',
    scaleId: GritScale.perseverance,
    text: 'When something matters to me, I keep practising long after '
        "it stops feeling fun.",
  ),

  // ── Consistency of Interest (CI) — 6 reverse-keyed items ─────────────
  AssessmentItem(
    id: 'CI1',
    scaleId: GritScale.consistency,
    reverseScored: true,
    text: 'My interests change a lot from year to year.',
  ),
  AssessmentItem(
    id: 'CI2',
    scaleId: GritScale.consistency,
    reverseScored: true,
    text: 'I get excited about new goals but quickly lose interest in them.',
  ),
  AssessmentItem(
    id: 'CI3',
    scaleId: GritScale.consistency,
    reverseScored: true,
    text: 'Every few months I find myself chasing a brand-new dream.',
  ),
  AssessmentItem(
    id: 'CI4',
    scaleId: GritScale.consistency,
    reverseScored: true,
    text: 'When I hear about something new and exciting, I drop what '
        'I was already working on.',
  ),
  AssessmentItem(
    id: 'CI5',
    scaleId: GritScale.consistency,
    reverseScored: true,
    text: 'I have trouble sticking with the same big goal for more than '
        'a few months.',
  ),
  AssessmentItem(
    id: 'CI6',
    scaleId: GritScale.consistency,
    reverseScored: true,
    text: 'What I want to do with my life keeps shifting.',
  ),
];
