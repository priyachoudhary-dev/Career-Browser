// Metadata for the 8 intelligences in Howard Gardner's Multiple Intelligences
// framework (1983, 1999).
//
// IMPORTANT scientific note (also surfaced in the UI):
// MI is a popular self-development framework but is *debated* in academic
// psychology — there is no universally accepted self-report inventory and
// recent research suggests these "intelligences" may reflect interests +
// preferences more than separable cognitive abilities. We deliberately omit
// the contested 9th "existential" intelligence and frame the result as a
// fun map of where you feel strong, not a measure of innate IQ.
//
// This file holds only the static, presentation-layer metadata. Items live
// in `multiple_intelligences_items.dart`; scoring lives in
// `multiple_intelligences_scoring.dart`.

import 'package:flutter/foundation.dart';

/// The single, app-wide caveat shown both on the intro screen and as a
/// banner above the result. Wording is fixed so it never gets diluted.
const String kMICaveat =
    "Multiple Intelligences is a popular theory but is debated in academic "
    "psychology. There's no universally accepted self-report inventory. "
    "Treat this as a fun map of where you feel strong — not a measure of "
    "innate IQ. Recent research suggests these 'intelligences' may reflect "
    "interests + preferences more than separable cognitive abilities.";

/// Metadata for one of the 8 intelligences.
@immutable
class IntelligenceInfo {
  const IntelligenceInfo({
    required this.key,
    required this.name,
    required this.shortName,
    required this.emoji,
    required this.tagline,
    required this.description,
    required this.energising,
    required this.careerHints,
  });

  /// Stable string id used in scores map, persisted JSON, and item scaleIds.
  /// Matches the keys called out in the task contract:
  /// linguistic, logical_math, spatial, bodily_kinesthetic, musical,
  /// interpersonal, intrapersonal, naturalist.
  final String key;

  /// Display name (e.g. "Linguistic", "Bodily-Kinesthetic").
  final String name;

  /// Short name used in two-up headlines like "Interpersonal + Linguistic".
  final String shortName;

  /// Emoji shown next to the intelligence everywhere.
  final String emoji;

  /// Single-noun tag used in the subtitle template — "people", "language",
  /// "movement". Keeps the auto-generated subtitle compact and readable.
  final String tagline;

  /// One-line description shown on the section-intro screen so the user
  /// has context before answering 6 items.
  final String description;

  /// "What activities energise you" paragraph — shown on the result page.
  final String energising;

  /// Career / study hint bullets shown on the result page (2–3 each).
  final List<String> careerHints;
}

/// Stable canonical order — the section order the user walks through and
/// the tie-break order for the ranked result.
const List<IntelligenceInfo> kIntelligences = [
  IntelligenceInfo(
    key: 'linguistic',
    name: 'Linguistic',
    shortName: 'Linguistic',
    emoji: '📚',
    tagline: 'language',
    description: 'Words, reading, writing, languages.',
    energising:
        'Reading deeply, writing stories or essays, debating ideas, learning '
        'new languages, and explaining things clearly with words.',
    careerHints: [
      'Journalism, writing and editing',
      'Law, policy and advocacy',
      'Teaching languages or literature',
    ],
  ),
  IntelligenceInfo(
    key: 'logical_math',
    name: 'Logical-Mathematical',
    shortName: 'Logical',
    emoji: '🧮',
    tagline: 'logic',
    description: 'Logic, numbers, patterns, abstract reasoning.',
    energising:
        'Solving puzzles, coding, working through math problems, analysing '
        'data, and building logical step-by-step arguments.',
    careerHints: [
      'Software engineering and data science',
      'Finance, accounting and actuarial work',
      'Scientific research and analytics',
    ],
  ),
  IntelligenceInfo(
    key: 'spatial',
    name: 'Spatial',
    shortName: 'Spatial',
    emoji: '🎨',
    tagline: 'images',
    description: 'Visualising, art, design, mental rotation.',
    energising:
        'Drawing, painting, designing, navigating new places, photography, '
        'and solving problems by seeing them in your head first.',
    careerHints: [
      'Architecture, interior and product design',
      'Graphic design, animation and UX',
      'Photography, film and game art',
    ],
  ),
  IntelligenceInfo(
    key: 'bodily_kinesthetic',
    name: 'Bodily-Kinesthetic',
    shortName: 'Bodily',
    emoji: '🏃',
    tagline: 'movement',
    description: 'Sports, dance, building things, fine motor skills.',
    energising:
        "Sports, dance, performing, building or fixing with your hands, and "
        'learning by doing rather than reading.',
    careerHints: [
      'Sports, coaching and physical therapy',
      'Performing arts — dance, theatre, circus',
      'Skilled crafts, surgery and dentistry',
    ],
  ),
  IntelligenceInfo(
    key: 'musical',
    name: 'Musical',
    shortName: 'Musical',
    emoji: '🎵',
    tagline: 'sound',
    description: 'Rhythm, melody, sound, composition.',
    energising:
        'Singing, playing an instrument, composing, producing tracks, and '
        'noticing sound and rhythm everywhere — in films, ads, life.',
    careerHints: [
      'Music performance and composition',
      'Audio engineering and music production',
      'Sound design for film, games and theatre',
    ],
  ),
  IntelligenceInfo(
    key: 'interpersonal',
    name: 'Interpersonal',
    shortName: 'Interpersonal',
    emoji: '🤝',
    tagline: 'people',
    description: 'Understanding and working with people.',
    energising:
        'Group work, mentoring, leading teams, listening to friends, and '
        'building communities.',
    careerHints: [
      'Teaching, counselling and coaching',
      'HR, people operations and team management',
      'Sales, account management and consulting',
    ],
  ),
  IntelligenceInfo(
    key: 'intrapersonal',
    name: 'Intrapersonal',
    shortName: 'Intrapersonal',
    emoji: '🪞',
    tagline: 'reflection',
    description: 'Self-awareness, reflection, inner life.',
    energising:
        'Journaling, reflecting on your feelings, planning your future, and '
        'doing focused solo work where you set your own pace.',
    careerHints: [
      'Therapy, counselling and life coaching',
      'Writing, philosophy and contemplative work',
      'Founding a solo venture or independent practice',
    ],
  ),
  IntelligenceInfo(
    key: 'naturalist',
    name: 'Naturalist',
    shortName: 'Naturalist',
    emoji: '🌿',
    tagline: 'nature',
    description: 'Patterns in nature, plants, animals, ecosystems.',
    energising:
        'Spending time outdoors, observing plants and animals, gardening, '
        'and noticing patterns in seasons, weather and ecosystems.',
    careerHints: [
      'Environmental science, ecology and conservation',
      'Veterinary medicine and wildlife biology',
      'Sustainable agriculture and outdoor education',
    ],
  ),
];

/// Quick `key -> IntelligenceInfo` lookup.
final Map<String, IntelligenceInfo> kIntelligenceByKey = {
  for (final m in kIntelligences) m.key: m,
};

/// Number of items per intelligence (= per section).
const int kItemsPerIntelligence = 6;

/// Number of intelligences (= number of sections).
const int kIntelligenceCount = 8;
