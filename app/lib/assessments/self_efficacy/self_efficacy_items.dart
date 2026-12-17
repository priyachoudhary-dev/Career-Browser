// Item bank + scale labels for the General Self-Efficacy Scale (GSE).
//
// Schwarzer, R., & Jerusalem, M. (1995). "Generalized Self-Efficacy scale."
// In J. Weinman, S. Wright, & M. Johnston, Measures in health psychology:
// A user's portfolio. Causal and control beliefs (pp. 35–37). NFER-Nelson.
//
// The GSE is freely distributable for non-commercial research and education
// per the authors. The 10 canonical items below are reproduced verbatim.

/// The 10 canonical GSE items in their original order.
const List<String> kSelfEfficacyItems = [
  'I can always manage to solve difficult problems if I try hard enough.',
  'If someone opposes me, I can find the means and ways to get what I want.',
  'It is easy for me to stick to my aims and accomplish my goals.',
  'I am confident that I could deal efficiently with unexpected events.',
  'Thanks to my resourcefulness, I know how to handle unforeseen situations.',
  'I can solve most problems if I invest the necessary effort.',
  'I can remain calm when facing difficulties because I can rely on my coping abilities.',
  'When I am confronted with a problem, I can usually find several solutions.',
  'If I am in trouble, I can usually think of a solution.',
  'I can usually handle whatever comes my way.',
];

/// The published 4-point response anchors. Index = score - 1.
const List<String> kSelfEfficacyLikertLabels = [
  'Not at all true',
  'Hardly true',
  'Moderately true',
  'Exactly true',
];

/// Total number of items — exposed so the quiz can size its progress dots
/// without re-importing the list everywhere.
const int kSelfEfficacyItemCount = 10;
