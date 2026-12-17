// Combined Growth Mindset (Dweck) + Locus of Control (Rotter) — 12 items.
//
// Two subscales, six items each. Items are ORIGINAL teen-friendly statements
// written in the spirit of the two frameworks; they are NOT a verbatim
// reproduction of any copyrighted scale.
//
//   GROWTH (G) — belief that abilities/intelligence are malleable.
//     • 3 growth-loaded items (high agreement = growth, forward-keyed)
//     • 3 fixed-loaded items (high agreement = fixed, REVERSE-keyed)
//     Cite: Dweck, C. S. (2006). Mindset: The New Psychology of Success.
//
//   LOCUS OF CONTROL (L) — internal vs external attribution of outcomes.
//     • 3 internal-loaded items (high agreement = internal, forward-keyed)
//     • 3 external-loaded items (high agreement = external, REVERSE-keyed)
//     Cite: Rotter, J. B. (1966). "Generalized expectancies for internal
//     versus external control of reinforcement." Psychological Monographs,
//     80, 1–28.
//
// `reverseScored` flips contribution so a HIGH numeric subscale always means
// the desirable framing (more growth-mindset / more internal-locus). See
// `growth_mindset_scoring.dart` for the rescale to 0–100.

import '../assessment_models.dart';

/// Subscale ids — single letters keep the item table compact.
class GrowthMindsetScale {
  /// Growth Mindset (Dweck).
  static const String growth = 'G';

  /// Locus of Control — internal vs external (Rotter).
  static const String locus = 'L';
}

/// Twelve items, declared in subscale-grouped order. The screen layer
/// reshuffles a copy with a deterministic seed before display so items
/// from the two subscales are interleaved.
const List<AssessmentItem> kGrowthMindsetItems = <AssessmentItem>[
  // ── Growth Mindset (G) ── 3 growth-loaded ────────────────────────────
  AssessmentItem(
    id: 'G1',
    scaleId: GrowthMindsetScale.growth,
    text: 'I can become smarter at things if I work hard.',
  ),
  AssessmentItem(
    id: 'G2',
    scaleId: GrowthMindsetScale.growth,
    text: 'Hard subjects get easier when I keep practising them.',
  ),
  AssessmentItem(
    id: 'G3',
    scaleId: GrowthMindsetScale.growth,
    text: "Failing at something just means I haven't learned how to do "
        'it yet.',
  ),

  // ── Growth Mindset (G) ── 3 fixed-loaded (REVERSE) ───────────────────
  AssessmentItem(
    id: 'G4',
    scaleId: GrowthMindsetScale.growth,
    text: 'Some people are just born good at maths.',
    reverseScored: true,
  ),
  AssessmentItem(
    id: 'G5',
    scaleId: GrowthMindsetScale.growth,
    text: "You either have a creative gene or you don't.",
    reverseScored: true,
  ),
  AssessmentItem(
    id: 'G6',
    scaleId: GrowthMindsetScale.growth,
    text: 'Your basic abilities are pretty fixed by the time you finish '
        'school.',
    reverseScored: true,
  ),

  // ── Locus of Control (L) ── 3 internal-loaded ────────────────────────
  AssessmentItem(
    id: 'L1',
    scaleId: GrowthMindsetScale.locus,
    text: 'My grades mostly reflect how much effort I put in.',
  ),
  AssessmentItem(
    id: 'L2',
    scaleId: GrowthMindsetScale.locus,
    text: 'If I prepare well, I can usually get what I aim for.',
  ),
  AssessmentItem(
    id: 'L3',
    scaleId: GrowthMindsetScale.locus,
    text: "The choices I make today will shape the kind of adult I become.",
  ),

  // ── Locus of Control (L) ── 3 external-loaded (REVERSE) ──────────────
  AssessmentItem(
    id: 'L4',
    scaleId: GrowthMindsetScale.locus,
    text: 'Whether I succeed in life depends mostly on luck.',
    reverseScored: true,
  ),
  AssessmentItem(
    id: 'L5',
    scaleId: GrowthMindsetScale.locus,
    text: 'Most things that happen to me are decided by other people.',
    reverseScored: true,
  ),
  AssessmentItem(
    id: 'L6',
    scaleId: GrowthMindsetScale.locus,
    text: "There's not much point in planning — life will turn out however "
        'it turns out.',
    reverseScored: true,
  ),
];
