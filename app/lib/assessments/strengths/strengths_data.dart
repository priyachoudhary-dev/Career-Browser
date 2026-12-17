// Metadata for the 24 VIA character strengths, organized into the 6 classical
// virtues (Peterson & Seligman, 2004 — "Character Strengths and Virtues").
//
// This file is *just* the names, virtue groupings, plain-language definitions
// and presentation helpers. The actual self-report items live in
// `strengths_items.dart`. Scoring lives in `strengths_scoring.dart`.
//
// Source: the VIA framework itself (the 6 virtues and 24 strengths taxonomy)
// is part of the open scientific literature and is freely cited. The
// proprietary VIA-IS survey items are NOT used here — see strengths_items.dart
// for our item-bank source comment.

import 'package:flutter/foundation.dart';

/// One of the six classical virtues the 24 strengths cluster under.
enum StrengthVirtue {
  wisdom('Wisdom & Knowledge', 'Cognitive strengths for acquiring and using knowledge.'),
  courage('Courage', 'Emotional strengths to exercise will in the face of resistance.'),
  humanity('Humanity', 'Interpersonal strengths for tending and befriending others.'),
  justice('Justice', 'Civic strengths that underlie healthy community life.'),
  temperance('Temperance', 'Strengths that protect against excess.'),
  transcendence('Transcendence', 'Strengths that connect us to the larger universe and give meaning.');

  const StrengthVirtue(this.label, this.description);
  final String label;
  final String description;
}

/// Metadata for one of the 24 character strengths.
@immutable
class StrengthInfo {
  const StrengthInfo({
    required this.key,
    required this.name,
    required this.virtue,
    required this.emoji,
    required this.definition,
    required this.inPractice,
    required this.adjective,
    required this.noun,
    required this.careerHints,
  });

  /// Stable string id used in scores map, persisted JSON, item scaleIds, etc.
  final String key;

  /// Human-readable name (e.g. "Love of Learning").
  final String name;

  final StrengthVirtue virtue;

  /// Small consistent emoji shown next to the strength.
  final String emoji;

  /// One-sentence plain-language definition.
  final String definition;

  /// One-sentence "what this might look like in your life" example.
  final String inPractice;

  /// Lower-case adjective used to compose the result headline
  /// (e.g. "curious", "brave").
  final String adjective;

  /// Lower-case noun used to compose the result headline
  /// (e.g. "explorer", "leader").
  final String noun;

  /// Short career-hint bullets that this strength tends to support.
  /// Kept short and India-aware where relevant.
  final List<String> careerHints;
}

/// All 24 strengths, in the canonical virtue-grouped order.
///
/// Order matters for the result chart (we render virtues in this order) and
/// for deterministic tie-breaking in scoring.
const List<StrengthInfo> kStrengths = [
  // ── Wisdom & Knowledge ────────────────────────────────────────────────
  StrengthInfo(
    key: 'creativity',
    name: 'Creativity',
    virtue: StrengthVirtue.wisdom,
    emoji: '✨',
    definition: 'Coming up with original ideas and inventive ways of doing things.',
    inPractice: 'You probably enjoy projects where you can put your own spin on things.',
    adjective: 'creative',
    noun: 'creator',
    careerHints: ['Design and the arts', 'Advertising and branding', 'Writing and content creation'],
  ),
  StrengthInfo(
    key: 'curiosity',
    name: 'Curiosity',
    virtue: StrengthVirtue.wisdom,
    emoji: '🔍',
    definition: 'Taking interest in the world — exploring, asking, finding out.',
    inPractice: 'You probably love rabbit-holes — one question leads to ten more.',
    adjective: 'curious',
    noun: 'explorer',
    careerHints: ['Research and academia', 'Journalism and storytelling', 'Science and discovery'],
  ),
  StrengthInfo(
    key: 'judgment',
    name: 'Judgment',
    virtue: StrengthVirtue.wisdom,
    emoji: '⚖️',
    definition: 'Thinking things through carefully and weighing the evidence before deciding.',
    inPractice: "You're the one friends trust to pick apart a plan and find what's missing.",
    adjective: 'thoughtful',
    noun: 'thinker',
    careerHints: ['Law and policy', 'Data and analytics', 'Strategy and consulting'],
  ),
  StrengthInfo(
    key: 'love-of-learning',
    name: 'Love of Learning',
    virtue: StrengthVirtue.wisdom,
    emoji: '📚',
    definition: 'Loving to master new skills and topics, with or without anyone asking.',
    inPractice: 'You probably have a list of things you want to learn — way longer than what you have time for.',
    adjective: 'eager',
    noun: 'learner',
    careerHints: ['Teaching and education', 'Research and academia', 'Software and engineering'],
  ),
  StrengthInfo(
    key: 'perspective',
    name: 'Perspective',
    virtue: StrengthVirtue.wisdom,
    emoji: '🧭',
    definition: 'Seeing the big picture and offering wise counsel to others.',
    inPractice: "People often come to you to make sense of something they're stuck on.",
    adjective: 'wise',
    noun: 'guide',
    careerHints: ['Counselling and psychology', 'Mentoring and coaching', 'Leadership and management'],
  ),

  // ── Courage ───────────────────────────────────────────────────────────
  StrengthInfo(
    key: 'bravery',
    name: 'Bravery',
    virtue: StrengthVirtue.courage,
    emoji: '🦁',
    definition: 'Acting on what you believe in, even when it feels scary or unpopular.',
    inPractice: "You'll speak up in a room when something feels off — even if no one else does.",
    adjective: 'brave',
    noun: 'pioneer',
    careerHints: ['Entrepreneurship', 'Defence and emergency services', 'Activism and public service'],
  ),
  StrengthInfo(
    key: 'perseverance',
    name: 'Perseverance',
    virtue: StrengthVirtue.courage,
    emoji: '🧗',
    definition: 'Finishing what you start, even when it gets hard or boring.',
    inPractice: 'You probably outlast most people on a long project — slow and steady.',
    adjective: 'determined',
    noun: 'achiever',
    careerHints: ['Engineering and operations', 'Sports and athletics', 'Long-form research'],
  ),
  StrengthInfo(
    key: 'honesty',
    name: 'Honesty',
    virtue: StrengthVirtue.courage,
    emoji: '🤍',
    definition: 'Being genuine and telling the truth, especially when it would be easier not to.',
    inPractice: "Friends know that when you give feedback, it's the real thing.",
    adjective: 'honest',
    noun: 'truth-teller',
    careerHints: ['Journalism and reporting', 'Audit and compliance', 'Counselling and therapy'],
  ),
  StrengthInfo(
    key: 'zest',
    name: 'Zest',
    virtue: StrengthVirtue.courage,
    emoji: '⚡',
    definition: 'Living with energy and excitement — treating life as an adventure.',
    inPractice: 'You bring up the energy of any room you walk into.',
    adjective: 'energetic',
    noun: 'spark',
    careerHints: ['Sales and growth roles', 'Performing arts', 'Hospitality and events'],
  ),

  // ── Humanity ──────────────────────────────────────────────────────────
  StrengthInfo(
    key: 'love',
    name: 'Love',
    virtue: StrengthVirtue.humanity,
    emoji: '❤️',
    definition: 'Valuing close relationships and being able to give and receive care.',
    inPractice: 'You probably invest a lot in your closest people — and it shows.',
    adjective: 'loving',
    noun: 'friend',
    careerHints: ['Therapy and counselling', 'Healthcare and nursing', 'Family and child services'],
  ),
  StrengthInfo(
    key: 'kindness',
    name: 'Kindness',
    virtue: StrengthVirtue.humanity,
    emoji: '🤗',
    definition: 'Looking out for others — doing favours and good deeds without being asked.',
    inPractice: "You're the friend who notices when someone's quiet and checks in on them.",
    adjective: 'kind',
    noun: 'helper',
    careerHints: ['Healthcare and nursing', 'Social work and NGOs', 'Teaching and child care'],
  ),
  StrengthInfo(
    key: 'social-intelligence',
    name: 'Social Intelligence',
    virtue: StrengthVirtue.humanity,
    emoji: '👀',
    definition: "Reading people well — knowing what's going on between people and inside them.",
    inPractice: "You pick up on the room's mood before anyone says a word.",
    adjective: 'perceptive',
    noun: 'connector',
    careerHints: ['HR and people operations', 'Sales and client roles', 'Psychology and therapy'],
  ),

  // ── Justice ───────────────────────────────────────────────────────────
  StrengthInfo(
    key: 'teamwork',
    name: 'Teamwork',
    virtue: StrengthVirtue.justice,
    emoji: '🤝',
    definition: 'Pulling your weight in a group and caring about the team, not just yourself.',
    inPractice: 'You make group projects work — even the messy ones.',
    adjective: 'loyal',
    noun: 'teammate',
    careerHints: ['Project management', 'Sports and team coaching', 'Operations and logistics'],
  ),
  StrengthInfo(
    key: 'fairness',
    name: 'Fairness',
    virtue: StrengthVirtue.justice,
    emoji: '⚖️',
    definition: 'Treating everyone equally, even when you have your own opinions about them.',
    inPractice: "You'd rather everyone get a fair shake than win at someone else's cost.",
    adjective: 'fair',
    noun: 'arbiter',
    careerHints: ['Law and judiciary', 'Public policy', 'Sports refereeing and umpiring'],
  ),
  StrengthInfo(
    key: 'leadership',
    name: 'Leadership',
    virtue: StrengthVirtue.justice,
    emoji: '🚩',
    definition: 'Organizing group activities and making sure everyone moves forward together.',
    inPractice: "You're often the one who turns a chat group's wild plans into reality.",
    adjective: 'leading',
    noun: 'leader',
    careerHints: ['Management and product', 'Politics and public service', 'Entrepreneurship'],
  ),

  // ── Temperance ────────────────────────────────────────────────────────
  StrengthInfo(
    key: 'forgiveness',
    name: 'Forgiveness',
    virtue: StrengthVirtue.temperance,
    emoji: '🕊️',
    definition: "Letting go of past hurts and giving people a second chance.",
    inPractice: "You don't hold grudges; you'd rather repair things and move on.",
    adjective: 'forgiving',
    noun: 'peacemaker',
    careerHints: ['Counselling and mediation', 'Human rights and reconciliation', 'Religious and spiritual roles'],
  ),
  StrengthInfo(
    key: 'humility',
    name: 'Humility',
    virtue: StrengthVirtue.temperance,
    emoji: '🌿',
    definition: 'Letting your work speak for itself instead of seeking the spotlight.',
    inPractice: "You happily share credit and don't need to be the loudest in the room.",
    adjective: 'humble',
    noun: 'craftsperson',
    careerHints: ['Engineering and craft', 'Research support roles', 'Service and care professions'],
  ),
  StrengthInfo(
    key: 'prudence',
    name: 'Prudence',
    virtue: StrengthVirtue.temperance,
    emoji: '🛡️',
    definition: 'Making careful choices and avoiding risks you might regret later.',
    inPractice: 'You think two moves ahead before deciding something big.',
    adjective: 'careful',
    noun: 'planner',
    careerHints: ['Finance and accounting', 'Risk and compliance', 'Engineering and safety'],
  ),
  StrengthInfo(
    key: 'self-regulation',
    name: 'Self-Regulation',
    virtue: StrengthVirtue.temperance,
    emoji: '🧘',
    definition: 'Managing your feelings and habits so they work for you, not against you.',
    inPractice: 'You stick with your routines, even when motivation dips.',
    adjective: 'steady',
    noun: 'mind',
    careerHints: ['Health and fitness coaching', 'Aviation and high-stakes operations', 'Long-form athletics'],
  ),

  // ── Transcendence ─────────────────────────────────────────────────────
  StrengthInfo(
    key: 'appreciation',
    name: 'Appreciation of Beauty',
    virtue: StrengthVirtue.transcendence,
    emoji: '🌅',
    definition: 'Noticing and feeling moved by beauty, skill, and excellence around you.',
    inPractice: 'You stop for the sunset, the great catch, the beautifully made thing.',
    adjective: 'discerning',
    noun: 'observer',
    careerHints: ['Architecture and design', 'Photography and film', 'Curating and the arts'],
  ),
  StrengthInfo(
    key: 'gratitude',
    name: 'Gratitude',
    virtue: StrengthVirtue.transcendence,
    emoji: '🙏',
    definition: 'Being aware of good things in your life and thankful for them.',
    inPractice: 'You remember to say thank you — and you mean it.',
    adjective: 'grateful',
    noun: 'soul',
    careerHints: ['Community and outreach', 'Hospitality', 'Spiritual and pastoral care'],
  ),
  StrengthInfo(
    key: 'hope',
    name: 'Hope',
    virtue: StrengthVirtue.transcendence,
    emoji: '🌱',
    definition: "Expecting good things in the future and working to bring them about.",
    inPractice: 'You keep your eyes on what could be, even when things look rough.',
    adjective: 'hopeful',
    noun: 'optimist',
    careerHints: ['Founding startups', 'Climate and social impact work', 'Coaching and motivational roles'],
  ),
  StrengthInfo(
    key: 'humor',
    name: 'Humor',
    virtue: StrengthVirtue.transcendence,
    emoji: '😄',
    definition: 'Bringing smiles to people and finding lightness in the everyday.',
    inPractice: 'You can defuse a tense moment with one well-timed joke.',
    adjective: 'witty',
    noun: 'entertainer',
    careerHints: ['Stand-up and comedy writing', 'Content creation', 'Marketing and brand'],
  ),
  StrengthInfo(
    key: 'spirituality',
    name: 'Spirituality',
    virtue: StrengthVirtue.transcendence,
    emoji: '🪔',
    definition: 'Having a sense of purpose and belief in something larger than yourself.',
    inPractice: 'You connect daily decisions back to what really matters to you.',
    adjective: 'grounded',
    noun: 'seeker',
    careerHints: ['Spiritual and religious roles', 'Yoga and wellness', 'Philosophy and ethics'],
  ),
];

/// Quick `key -> StrengthInfo` lookup.
final Map<String, StrengthInfo> kStrengthByKey = {
  for (final s in kStrengths) s.key: s,
};

/// Strengths grouped by their virtue, preserving the canonical order in
/// `kStrengths`.
Map<StrengthVirtue, List<StrengthInfo>> get kStrengthsByVirtue {
  final out = <StrengthVirtue, List<StrengthInfo>>{
    for (final v in StrengthVirtue.values) v: <StrengthInfo>[],
  };
  for (final s in kStrengths) {
    out[s.virtue]!.add(s);
  }
  return out;
}
