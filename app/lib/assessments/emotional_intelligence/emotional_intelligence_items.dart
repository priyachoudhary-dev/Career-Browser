// Schutte Self-Report Emotional Intelligence Test (SSREI / SREIT) —
// 33-item teen-friendly adaptation.
//
// The SSREI is a 33-item self-report measure of trait Emotional
// Intelligence developed by Schutte and colleagues. We follow the
// four-factor structure validated by Petrides & Furnham:
//
//   • Perception of Emotion        (PER) — 10 items
//   • Managing Own Emotions        (MGS) —  9 items
//   • Managing Others' Emotions    (MGO) —  8 items
//   • Utilization of Emotion       (UTL) —  6 items
//                                          ──
//                                          33 items total
//
// Two items are reverse-keyed for psychometric integrity (high agreement
// → LOWER EI on that subscale). `scoreContribution()` in
// `assessment_models.dart` flips them before scoring.
//
// Items below are ORIGINAL wording — not Schutte's copyrighted item
// text. They are written in the spirit of the SSREI / four-factor
// framework and grounded in concrete teen-life moments (school,
// friends, family, online) so they're relatable to the audience.
//
// Citation:
//   Schutte, N. S., Malouff, J. M., Hall, L. E., Haggerty, D. J.,
//   Cooper, J. T., Golden, C. J., & Dornheim, L. (1998). "Development
//   and validation of a measure of emotional intelligence."
//   Personality and Individual Differences, 25, 167–177.
//
//   Petrides, K. V., & Furnham, A. (2000). On the dimensional
//   structure of emotional intelligence. Personality and Individual
//   Differences, 29, 313–320.
//
// The construct + factor structure are reused; the item text is
// original to this app.

import '../assessment_models.dart';

/// Subscale ids used by [AssessmentItem.scaleId] and the scoring layer.
class EIScale {
  /// Perception of emotion — noticing emotion in self + others.
  static const String perception = 'PER';

  /// Managing own emotions — regulating mood, bouncing back.
  static const String managingOwn = 'MGS';

  /// Managing others' emotions — comforting, motivating, defusing tension.
  static const String managingOthers = 'MGO';

  /// Utilization of emotion — using mood to fuel creativity & action.
  static const String utilization = 'UTL';

  /// Stable display order for sections + sub-bars on the result screen.
  static const List<String> displayOrder = [
    perception,
    managingOwn,
    managingOthers,
    utilization,
  ];

  /// Maps internal scaleId → snake_case JSON key persisted in storage.
  static const Map<String, String> jsonKey = {
    perception: 'perception',
    managingOwn: 'managing_own',
    managingOthers: 'managing_others',
    utilization: 'utilization',
  };

  /// Reverse: snake_case JSON key → internal scaleId.
  static const Map<String, String> fromJsonKey = {
    'perception': perception,
    'managing_own': managingOwn,
    'managing_others': managingOthers,
    'utilization': utilization,
  };
}

/// Friendly metadata shown on the result screen and pause cards.
class EIScaleMeta {
  const EIScaleMeta({
    required this.id,
    required this.shortName,
    required this.fullName,
    required this.tagline,
    required this.emoji,
    required this.intro,
  });

  final String id;

  /// e.g. "Perception" — used as a sub-bar label.
  final String shortName;

  /// e.g. "Perception of emotion" — used as a section heading.
  final String fullName;

  /// One-line description of what the subscale measures.
  final String tagline;

  /// Emoji shown on intro + section pause cards.
  final String emoji;

  /// One-liner shown on the pause screen previewing the next theme.
  final String intro;
}

const Map<String, EIScaleMeta> kEIScaleMeta = {
  EIScale.perception: EIScaleMeta(
    id: EIScale.perception,
    shortName: 'Perception',
    fullName: 'Perception of emotion',
    tagline: 'Noticing what you and other people are feeling.',
    emoji: '👁️',
    intro: "How well you read emotions in faces, voices, and yourself.",
  ),
  EIScale.managingOwn: EIScaleMeta(
    id: EIScale.managingOwn,
    shortName: 'Manage own',
    fullName: 'Managing your own emotions',
    tagline: 'Steering your own moods instead of being steered by them.',
    emoji: '🌊',
    intro: "How well you steer your own moods and bounce back.",
  ),
  EIScale.managingOthers: EIScaleMeta(
    id: EIScale.managingOthers,
    shortName: 'Manage others',
    fullName: "Managing others' emotions",
    tagline: 'Helping people around you settle, refocus, or feel seen.',
    emoji: '🤝',
    intro: "How you steady, comfort, and motivate the people around you.",
  ),
  EIScale.utilization: EIScaleMeta(
    id: EIScale.utilization,
    shortName: 'Use mood',
    fullName: 'Using your emotions',
    tagline: 'Channelling moods into focus, creativity, and action.',
    emoji: '⚡',
    intro: "How you turn moods into fuel for creative and hard work.",
  ),
};

/// One quiz section — a contiguous run of items belonging to the same
/// subscale. Sections appear in [EIScale.displayOrder] order so the
/// quiz feels themed and the pause screens can preview what's next.
class EISection {
  const EISection({
    required this.scaleId,
    required this.itemIds,
  });

  final String scaleId;
  final List<String> itemIds;

  EIScaleMeta get meta => kEIScaleMeta[scaleId]!;
}

/// All 33 items, grouped by subscale in the order shown to the user.
const List<AssessmentItem> kEIItems = <AssessmentItem>[
  // ── Perception of Emotion (PER) — 10 items ─────────────────────────────
  AssessmentItem(
    id: 'PER1',
    scaleId: EIScale.perception,
    text: "I can tell when a friend's smile doesn't quite reach their eyes.",
  ),
  AssessmentItem(
    id: 'PER2',
    scaleId: EIScale.perception,
    text: "I usually notice when someone's tone of voice doesn't match their words.",
  ),
  AssessmentItem(
    id: 'PER3',
    scaleId: EIScale.perception,
    text: "I sense when the mood of a group has shifted, even before anyone says anything.",
  ),
  AssessmentItem(
    id: 'PER4',
    scaleId: EIScale.perception,
    text: "I pick up on small changes in how my parents look or sound when something's bothering them.",
  ),
  AssessmentItem(
    id: 'PER5',
    scaleId: EIScale.perception,
    text: "When friends post or text something, I can usually tell whether they're really okay.",
  ),
  AssessmentItem(
    id: 'PER6',
    scaleId: EIScale.perception,
    text: "I can name what I'm feeling more specifically than just 'good' or 'bad'.",
  ),
  AssessmentItem(
    id: 'PER7',
    scaleId: EIScale.perception,
    text: "I often notice my own emotions building up before they spill over.",
  ),
  AssessmentItem(
    id: 'PER8',
    scaleId: EIScale.perception,
    text: "I can usually tell why I'm feeling a certain way, not just that I am.",
  ),
  AssessmentItem(
    id: 'PER9',
    scaleId: EIScale.perception,
    text: "I read body language well — folded arms, fidgeting, eye contact all tell me something.",
  ),
  AssessmentItem(
    id: 'PER10',
    scaleId: EIScale.perception,
    reverseScored: true,
    text: "I'm often surprised when someone tells me how they really felt about a conversation we had.",
  ),

  // ── Managing Own Emotions (MGS) — 9 items ──────────────────────────────
  AssessmentItem(
    id: 'MGS1',
    scaleId: EIScale.managingOwn,
    text: "When I'm stressed, I have a few go-to things that reliably calm me down.",
  ),
  AssessmentItem(
    id: 'MGS2',
    scaleId: EIScale.managingOwn,
    text: "After getting upset, I can usually pull myself back to normal in a reasonable time.",
  ),
  AssessmentItem(
    id: 'MGS3',
    scaleId: EIScale.managingOwn,
    text: "When I'm anxious before a test, I know how to settle my nerves enough to focus.",
  ),
  AssessmentItem(
    id: 'MGS4',
    scaleId: EIScale.managingOwn,
    text: "I can stop a small annoyance from snowballing into a bad day.",
  ),
  AssessmentItem(
    id: 'MGS5',
    scaleId: EIScale.managingOwn,
    text: "I have ways to pump myself up when I have to do something I don't feel like doing.",
  ),
  AssessmentItem(
    id: 'MGS6',
    scaleId: EIScale.managingOwn,
    text: "When something disappointing happens, I can usually find a way to look at it that helps me move on.",
  ),
  AssessmentItem(
    id: 'MGS7',
    scaleId: EIScale.managingOwn,
    text: "I notice when I'm spiralling and can pull out of it before it gets bad.",
  ),
  AssessmentItem(
    id: 'MGS8',
    scaleId: EIScale.managingOwn,
    text: "I rarely take out a bad mood on the people around me.",
  ),
  AssessmentItem(
    id: 'MGS9',
    scaleId: EIScale.managingOwn,
    reverseScored: true,
    text: "When a strong feeling hits me, I get stuck in it for hours and can't shake it.",
  ),

  // ── Managing Others' Emotions (MGO) — 8 items ──────────────────────────
  AssessmentItem(
    id: 'MGO1',
    scaleId: EIScale.managingOthers,
    text: "When a friend is panicking before a test, I know how to help them calm down.",
  ),
  AssessmentItem(
    id: 'MGO2',
    scaleId: EIScale.managingOthers,
    text: "People come to me when they're upset because I make them feel a bit better.",
  ),
  AssessmentItem(
    id: 'MGO3',
    scaleId: EIScale.managingOthers,
    text: "I can tell what kind of support a friend needs — advice, distraction, or just to be heard.",
  ),
  AssessmentItem(
    id: 'MGO4',
    scaleId: EIScale.managingOthers,
    text: "When two of my friends are arguing, I can usually help cool things down.",
  ),
  AssessmentItem(
    id: 'MGO5',
    scaleId: EIScale.managingOthers,
    text: "I know how to cheer someone up when they're stuck in a bad mood.",
  ),
  AssessmentItem(
    id: 'MGO6',
    scaleId: EIScale.managingOthers,
    text: "I can motivate teammates when our group project is falling apart.",
  ),
  AssessmentItem(
    id: 'MGO7',
    scaleId: EIScale.managingOthers,
    text: "When someone's nervous, I can say something that genuinely steadies them.",
  ),
  AssessmentItem(
    id: 'MGO8',
    scaleId: EIScale.managingOthers,
    text: "I read a room and adjust how I'm acting so other people feel more comfortable.",
  ),

  // ── Utilization of Emotion (UTL) — 6 items ─────────────────────────────
  AssessmentItem(
    id: 'UTL1',
    scaleId: EIScale.utilization,
    text: "When I'm in a good mood, I use the energy to tackle the hardest stuff first.",
  ),
  AssessmentItem(
    id: 'UTL2',
    scaleId: EIScale.utilization,
    text: "Certain feelings — like excitement or curiosity — help me come up with better ideas.",
  ),
  AssessmentItem(
    id: 'UTL3',
    scaleId: EIScale.utilization,
    text: "I treat frustration as a signal that I need to change my approach, not give up.",
  ),
  AssessmentItem(
    id: 'UTL4',
    scaleId: EIScale.utilization,
    text: "When I feel inspired, I act on it instead of waiting for the feeling to fade.",
  ),
  AssessmentItem(
    id: 'UTL5',
    scaleId: EIScale.utilization,
    text: "My emotions help me figure out what actually matters to me.",
  ),
  AssessmentItem(
    id: 'UTL6',
    scaleId: EIScale.utilization,
    text: "When I'm calm, I deliberately use that headspace to make the harder decisions.",
  ),
];

/// Lookup an item by its id (debug-friendly assertions in scoring code).
final Map<String, AssessmentItem> kEIItemById = {
  for (final item in kEIItems) item.id: item,
};

/// The 4 quiz sections, in display order. Each section runs all of one
/// subscale's items contiguously so the quiz feels themed.
final List<EISection> kEISections = () {
  final sections = <EISection>[];
  for (final scaleId in EIScale.displayOrder) {
    final ids = kEIItems
        .where((item) => item.scaleId == scaleId)
        .map((item) => item.id)
        .toList(growable: false);
    sections.add(EISection(scaleId: scaleId, itemIds: ids));
  }
  return sections;
}();

/// Defensive runtime check — verifies the bank shape matches the contract
/// (33 items, 10/9/8/6 split, 2 reverse-keyed).
void assertEIBankShape() {
  assert(kEIItems.length == 33,
      'EI bank must have 33 items, found ${kEIItems.length}');
  assert(kEIItems.where((i) => i.scaleId == EIScale.perception).length == 10,
      'Perception must have 10 items');
  assert(kEIItems.where((i) => i.scaleId == EIScale.managingOwn).length == 9,
      'Managing own must have 9 items');
  assert(kEIItems.where((i) => i.scaleId == EIScale.managingOthers).length == 8,
      "Managing others must have 8 items");
  assert(kEIItems.where((i) => i.scaleId == EIScale.utilization).length == 6,
      'Utilization must have 6 items');
  assert(kEIItems.where((i) => i.reverseScored).length >= 2,
      'EI bank must include at least 2 reverse-keyed items');
}
