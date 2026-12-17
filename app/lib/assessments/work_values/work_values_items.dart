// Work Values / Career Drivers item bank.
//
// Framework: O*NET Work Importance Profiler (Super–Dawis Theory of Work
// Adjustment). Six broad work values, each measured by 6 short Likert
// statements about what would matter to the user in a job. The framework
// itself is in the public domain (U.S. Department of Labor / O*NET); the
// items below are original teen-friendly phrasings written for this app
// and inspired by the published O*NET WIP scale descriptors.
//
// 36 items, 6 per scale. Item ids are stable strings so storage stays
// portable if items get reshuffled later. None are reverse-keyed —
// importance ratings don't invert cleanly the way agreement ratings do.

import 'package:flutter/material.dart';

import '../assessment_models.dart';

/// One work-value scale's user-facing metadata.
@immutable
class WorkValueScale {
  const WorkValueScale({
    required this.id,
    required this.storageKey,
    required this.name,
    required this.shortName,
    required this.emoji,
    required this.tagline,
    required this.description,
    required this.icon,
    required this.color,
    required this.careerHint,
    required this.lessCrucialHint,
  });

  /// Internal id used inside [AssessmentItem.scaleId] (e.g. 'ach').
  final String id;

  /// Snake-case key persisted in storage (e.g. 'achievement').
  final String storageKey;

  /// Headline name (e.g. "Achievement").
  final String name;

  /// Short name used in headlines / chips when space is tight.
  final String shortName;

  /// Single emoji used on the result hero + bar chart row.
  final String emoji;

  /// One-line vibe shown beside the bar.
  final String tagline;

  /// 2-3 sentence description shown on the result hero card.
  final String description;

  final IconData icon;

  /// Bar / chip accent color, distinct across the six scales.
  final Color color;

  /// Single-sentence career hint shown on the result page when this value
  /// lands in the top 3.
  final String careerHint;

  /// Encouraging "easier to compromise on" line shown when this value
  /// lands in the bottom 1.
  final String lessCrucialHint;
}

/// Canonical order: Achievement, Independence, Recognition, Relationships,
/// Support, Working Conditions. Used as the stable tie-break order on the
/// scoring side, and as the display order on the bars / intro chips.
const List<WorkValueScale> kWorkValueScales = [
  WorkValueScale(
    id: 'ach',
    storageKey: 'achievement',
    name: 'Achievement',
    shortName: 'Achievement',
    emoji: '🏆',
    tagline: 'Use your abilities and feel proud of what you do.',
    description:
        'You want work where you can stretch your skills, see the results, '
        'and walk away with a real sense of accomplishment. Mastery and '
        'visible progress matter to you.',
    icon: Icons.emoji_events_outlined,
    color: Color(0xFFD97706),
    careerHint:
        'Look for paths where mastery and visible results matter — research, '
        'engineering, surgery, design, athletics.',
    lessCrucialHint:
        'Constant proof of accomplishment isn\u2019t a must for you, so '
        'you\u2019re free to enjoy work that quietly does the job well.',
  ),
  WorkValueScale(
    id: 'ind',
    storageKey: 'independence',
    name: 'Independence',
    shortName: 'Independence',
    emoji: '🦅',
    tagline: 'Make your own calls and try your own ideas.',
    description:
        'You like the freedom to plan your own days, decide how to tackle '
        'problems, and try out the ideas you believe in. You do your best '
        'work when nobody\u2019s breathing down your neck.',
    icon: Icons.air_rounded,
    color: Color(0xFF2563EB),
    careerHint:
        'Aim for roles with high autonomy — entrepreneurship, freelance '
        'creative, scientist, writer, niche specialist.',
    lessCrucialHint:
        'You don\u2019t need lots of solo control to feel good at work, so '
        'team-led or structured environments suit you fine.',
  ),
  WorkValueScale(
    id: 'rec',
    storageKey: 'recognition',
    name: 'Recognition',
    shortName: 'Recognition',
    emoji: '🌟',
    tagline: 'Advance, lead, and earn respect for what you do.',
    description:
        'You want a job with room to climb — bigger roles, visible '
        'leadership, and respect for what you achieve. Being noticed for '
        'your work matters to you.',
    icon: Icons.workspace_premium_outlined,
    color: Color(0xFFB91C1C),
    careerHint:
        'Aim for tracks with clear ladders and visible influence — '
        'management, performing arts, sales leadership, politics, law.',
    lessCrucialHint:
        'You don\u2019t need to be the loudest in the room to feel good '
        'about your work, so quieter roles suit you just fine.',
  ),
  WorkValueScale(
    id: 'rel',
    storageKey: 'relationships',
    name: 'Relationships',
    shortName: 'Relationships',
    emoji: '🤝',
    tagline: 'People you like, and work that helps others.',
    description:
        'You want coworkers who feel like a team, and work that genuinely '
        'helps the people it touches. You\u2019d rather pass on a job than '
        'do something that feels wrong to you.',
    icon: Icons.diversity_3_outlined,
    color: Color(0xFFDB2777),
    careerHint:
        'Aim for service-rooted, team-first paths — teaching, healthcare, '
        'social work, NGOs, counselling, community roles.',
    lessCrucialHint:
        'You don\u2019t need a tight-knit team to thrive, so solo or quiet '
        'roles also work well for you.',
  ),
  WorkValueScale(
    id: 'sup',
    storageKey: 'support',
    name: 'Support',
    shortName: 'Support',
    emoji: '🛟',
    tagline: 'Good managers, training, and fair policies.',
    description:
        'You want a workplace that has your back — a fair system, real '
        'training, and managers who help you grow rather than just judge '
        'you. A safety net lets you do bolder work.',
    icon: Icons.support_outlined,
    color: Color(0xFF0E7490),
    careerHint:
        'Look for stable employers known for training and culture — '
        'government, large companies, established firms, reputable colleges.',
    lessCrucialHint:
        'You don\u2019t need a heavy support structure to perform well, so '
        'lean teams or scrappy startups won\u2019t scare you.',
  ),
  WorkValueScale(
    id: 'wc',
    storageKey: 'working_conditions',
    name: 'Working conditions',
    shortName: 'Working Conditions',
    emoji: '🏖️',
    tagline: 'Pay, security, comfort, and a schedule that fits.',
    description:
        'You care about the practical side of work — fair pay, steady '
        'hours, a comfortable place to work, and a schedule that leaves '
        'room for the rest of your life.',
    icon: Icons.beach_access_outlined,
    color: Color(0xFF16A34A),
    careerHint:
        'Prioritise roles with strong pay-and-stability profiles — finance, '
        'tech, established trades, regulated professions, civil service.',
    lessCrucialHint:
        'Comfort and pay aren\u2019t deal-breakers for you, so you can take '
        'risks others avoid for the sake of more meaningful work.',
  ),
];

/// O(1) lookup helper.
WorkValueScale workValueOf(String id) {
  for (final s in kWorkValueScales) {
    if (s.id == id || s.storageKey == id) return s;
  }
  throw ArgumentError('Unknown work value: $id');
}

/// Likert labels specific to the work-values context. Maps 1:1 onto
/// [LikertResponse.value] (1..5).
const List<String> kImportanceLabels = <String>[
  'Not important',
  'Slightly important',
  'Moderately important',
  'Very important',
  'Extremely important',
];

/// Compact labels for the in-quiz Likert chips (limited horizontal space).
const List<String> kImportanceLabelsShort = <String>[
  'Not',
  'A bit',
  'Some',
  'Very',
  'Extremely',
];

// ── 36-item bank ────────────────────────────────────────────────────────

const List<AssessmentItem> kWorkValueItems = <AssessmentItem>[
  // Achievement (ach) — uses abilities, sense of accomplishment.
  AssessmentItem(
    id: 'ach1',
    text: 'I want a job that uses my best skills every day.',
    scaleId: 'ach',
  ),
  AssessmentItem(
    id: 'ach2',
    text: 'It would matter to me to feel proud of what I accomplish at work.',
    scaleId: 'ach',
  ),
  AssessmentItem(
    id: 'ach3',
    text: 'I want work that pushes me to do my best.',
    scaleId: 'ach',
  ),
  AssessmentItem(
    id: 'ach4',
    text: 'I want to take on tasks that make full use of my abilities.',
    scaleId: 'ach',
  ),
  AssessmentItem(
    id: 'ach5',
    text: 'It would matter to me that my work has results I can point to.',
    scaleId: 'ach',
  ),
  AssessmentItem(
    id: 'ach6',
    text: 'I want a job that lets me grow into something bigger over time.',
    scaleId: 'ach',
  ),

  // Independence (ind) — autonomy, deciding, trying ideas.
  AssessmentItem(
    id: 'ind1',
    text: 'I want a job where I can make my own decisions.',
    scaleId: 'ind',
  ),
  AssessmentItem(
    id: 'ind2',
    text: 'It would matter to me to try out my own ideas at work.',
    scaleId: 'ind',
  ),
  AssessmentItem(
    id: 'ind3',
    text: 'I want freedom to plan my work my own way.',
    scaleId: 'ind',
  ),
  AssessmentItem(
    id: 'ind4',
    text: 'I want a job that lets me work without someone watching over me.',
    scaleId: 'ind',
  ),
  AssessmentItem(
    id: 'ind5',
    text: 'It would matter to me to choose how I get my work done.',
    scaleId: 'ind',
  ),
  AssessmentItem(
    id: 'ind6',
    text: 'I want to be trusted to figure things out for myself.',
    scaleId: 'ind',
  ),

  // Recognition (rec) — advancement, prestige, leadership.
  AssessmentItem(
    id: 'rec1',
    text: 'I want a job where I can advance to higher positions.',
    scaleId: 'rec',
  ),
  AssessmentItem(
    id: 'rec2',
    text: 'It would matter to me that people look up to my work.',
    scaleId: 'rec',
  ),
  AssessmentItem(
    id: 'rec3',
    text: 'I want chances to lead a team or project.',
    scaleId: 'rec',
  ),
  AssessmentItem(
    id: 'rec4',
    text: 'I want a job that brings respect and prestige.',
    scaleId: 'rec',
  ),
  AssessmentItem(
    id: 'rec5',
    text: 'It would matter to me that my achievements get noticed.',
    scaleId: 'rec',
  ),
  AssessmentItem(
    id: 'rec6',
    text: 'I want to be seen as someone who really matters at work.',
    scaleId: 'rec',
  ),

  // Relationships (rel) — colleagues, service, no moral conflict.
  AssessmentItem(
    id: 'rel1',
    text: 'I want to work with people I genuinely like.',
    scaleId: 'rel',
  ),
  AssessmentItem(
    id: 'rel2',
    text: 'It would matter to me that my work helps other people.',
    scaleId: 'rel',
  ),
  AssessmentItem(
    id: 'rel3',
    text: 'I want a job that never asks me to do something that feels wrong.',
    scaleId: 'rel',
  ),
  AssessmentItem(
    id: 'rel4',
    text: 'I want coworkers who feel like a team, not just colleagues.',
    scaleId: 'rel',
  ),
  AssessmentItem(
    id: 'rel5',
    text: 'It would matter to me to feel good about how my work affects others.',
    scaleId: 'rel',
  ),
  AssessmentItem(
    id: 'rel6',
    text: 'I want to spend my days around people I can trust.',
    scaleId: 'rel',
  ),

  // Support (sup) — supportive supervision, training, policies.
  AssessmentItem(
    id: 'sup1',
    text: 'I want a manager who has my back when things get tough.',
    scaleId: 'sup',
  ),
  AssessmentItem(
    id: 'sup2',
    text: 'It would matter to me that my workplace trains me well.',
    scaleId: 'sup',
  ),
  AssessmentItem(
    id: 'sup3',
    text: 'I want a job with fair, clear company policies.',
    scaleId: 'sup',
  ),
  AssessmentItem(
    id: 'sup4',
    text: 'I want supervisors who help me grow, not just judge me.',
    scaleId: 'sup',
  ),
  AssessmentItem(
    id: 'sup5',
    text: 'It would matter to me to feel supported in how I do my role.',
    scaleId: 'sup',
  ),
  AssessmentItem(
    id: 'sup6',
    text: "I want a company that helps me when I'm still learning the ropes.",
    scaleId: 'sup',
  ),

  // Working conditions (wc) — pay, security, variety, comfort, schedule.
  AssessmentItem(
    id: 'wc1',
    text: 'I want a job that pays well.',
    scaleId: 'wc',
  ),
  AssessmentItem(
    id: 'wc2',
    text: 'It would matter to me to have steady, secure work.',
    scaleId: 'wc',
  ),
  AssessmentItem(
    id: 'wc3',
    text: 'I want a comfortable place to do my work.',
    scaleId: 'wc',
  ),
  AssessmentItem(
    id: 'wc4',
    text: 'I want a schedule that fits the rest of my life.',
    scaleId: 'wc',
  ),
  AssessmentItem(
    id: 'wc5',
    text: "It would matter to me that no two days feel exactly the same.",
    scaleId: 'wc',
  ),
  AssessmentItem(
    id: 'wc6',
    text: 'I want good working hours and a healthy workload.',
    scaleId: 'wc',
  ),
];

/// Cheap sanity check — keeps us honest if items get edited later.
void assertWorkValueBankShape() {
  assert(kWorkValueItems.length == 36,
      'Work-values bank must have 36 items, got ${kWorkValueItems.length}');
  for (final s in kWorkValueScales) {
    final n = kWorkValueItems.where((it) => it.scaleId == s.id).length;
    assert(n == 6, 'Scale ${s.id} must have 6 items, got $n');
  }
}
