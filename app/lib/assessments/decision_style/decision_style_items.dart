// Item bank + scale metadata for the General Decision-Making Style (GDMS)
// assessment.
//
// Instrument:
//   Scott, S. G., & Bruce, R. A. (1995). "Decision-making style: The
//   development and assessment of a new measure." Educational and
//   Psychological Measurement, 55, 818–831.
//
// The original Scott & Bruce items are copyrighted; the 25 items below are
// ORIGINAL teen-friendly rewrites that load onto the same five subscales.
// Each scale gets exactly five items, anchored in concrete real-life
// decisions (hobbies, study, what to wear, what to spend on) so teens can
// answer accurately.
//
// All items are positively keyed — agreement always raises the user's
// score on that style. No reverse-scored items in GDMS.

import 'package:flutter/material.dart';

import '../assessment_models.dart';

/// One of the five Scott & Bruce decision-making styles. The string
/// constant on each enum is the storage key used in the persisted JSON.
enum DecisionStyle {
  rational('rational'),
  intuitive('intuitive'),
  dependent('dependent'),
  avoidant('avoidant'),
  spontaneous('spontaneous');

  const DecisionStyle(this.id);
  final String id;

  static DecisionStyle fromId(String id) =>
      DecisionStyle.values.firstWhere((s) => s.id == id);
}

/// Display + copy metadata for one decision-making style.
@immutable
class DecisionStyleMeta {
  const DecisionStyleMeta({
    required this.style,
    required this.name,
    required this.tagline,
    required this.icon,
    required this.emoji,
    required this.dominantBlurb,
    required this.weakBlurb,
  });

  final DecisionStyle style;

  /// Title-case label, e.g. "Rational".
  final String name;

  /// One-line gut sense of the style, shown on bars and chips.
  final String tagline;

  /// Icon shown next to the name on the result page.
  final IconData icon;

  /// Lightweight emoji for compact contexts (chips, headlines).
  final String emoji;

  /// Paragraph shown when this style is one of the user's top two —
  /// frames the strength + the trap so the user gets actionable insight.
  final String dominantBlurb;

  /// One sentence shown when this style is the user's notably-low one —
  /// always positively framed.
  final String weakBlurb;
}

const Map<DecisionStyle, DecisionStyleMeta> kDecisionStyleMeta = {
  DecisionStyle.rational: DecisionStyleMeta(
    style: DecisionStyle.rational,
    name: 'Rational',
    tagline: 'Careful, evidence-led, weighs every option.',
    icon: Icons.balance_rounded,
    emoji: '\u2696\uFE0F',
    dominantBlurb:
        'Rational deciders research thoroughly and weigh trade-offs '
        'before committing. Your strength is making informed, defensible '
        'choices — your trap is analysis paralysis when the data runs out '
        'and you still have to call it. For careers, this style suits '
        'roles where consequences are big and time is plentiful: research, '
        'engineering, finance, medicine.',
    weakBlurb:
        'You don\u2019t over-analyse — you\u2019re happy to act without a '
        'spreadsheet, which keeps you nimble.',
  ),
  DecisionStyle.intuitive: DecisionStyleMeta(
    style: DecisionStyle.intuitive,
    name: 'Intuitive',
    tagline: 'Trusts the gut, reads the room.',
    icon: Icons.bolt_rounded,
    emoji: '\u26A1',
    dominantBlurb:
        'Intuitive deciders read patterns fast and trust their instincts. '
        'Your strength is moving decisively when the situation is fuzzy — '
        'your trap is missing details that a slower look would catch. In '
        'careers, this style shines in fast-moving creative or '
        'people-facing work: design, sales, journalism, entrepreneurship.',
    weakBlurb:
        'You don\u2019t go on hunches alone — you double-check before you '
        'commit, which protects you from snap mistakes.',
  ),
  DecisionStyle.dependent: DecisionStyleMeta(
    style: DecisionStyle.dependent,
    name: 'Dependent',
    tagline: 'Asks trusted people, values consensus.',
    icon: Icons.people_alt_rounded,
    emoji: '\uD83E\uDD1D',
    dominantBlurb:
        'You lean on advice from people you trust before locking in a '
        'choice. Your strength is collecting wisdom and avoiding tunnel '
        'vision — your trap is letting others\u2019 opinions outweigh your '
        'own. For careers, you thrive in collaborative environments: '
        'teaching, healthcare teams, HR, consulting.',
    weakBlurb:
        'You\u2019re comfortable deciding solo — you don\u2019t need a '
        'committee to call your own shots.',
  ),
  DecisionStyle.avoidant: DecisionStyleMeta(
    style: DecisionStyle.avoidant,
    name: 'Avoidant',
    tagline: 'Postpones, lets choices breathe.',
    icon: Icons.schedule_rounded,
    emoji: '\u23F3',
    dominantBlurb:
        'You tend to defer hard choices, hoping the situation clarifies '
        'itself. Your strength is avoiding rash mistakes when the picture '
        'is unclear — your trap is letting deadlines decide for you. Try '
        'pre-committing tiny first steps so the decision starts moving '
        'before it overwhelms you.',
    weakBlurb:
        'You don\u2019t put things off — you face decisions head-on '
        'rather than letting them pile up.',
  ),
  DecisionStyle.spontaneous: DecisionStyleMeta(
    style: DecisionStyle.spontaneous,
    name: 'Spontaneous',
    tagline: 'Decides fast, moves first.',
    icon: Icons.rocket_launch_rounded,
    emoji: '\uD83D\uDE80',
    dominantBlurb:
        'Spontaneous deciders commit quickly and trust momentum to sort '
        'the rest. Your strength is shipping while others are still '
        'deliberating — your trap is regret when speed costs accuracy. In '
        'careers, this style fits fast-paced roles: emergency services, '
        'live performance, startups, hospitality.',
    weakBlurb:
        'You\u2019re less likely to make rash choices — you\u2019d rather '
        'be sure than first.',
  ),
};

/// Display order for charts + intro chips. Matches the order in the
/// original Scott & Bruce paper.
const List<DecisionStyle> kDecisionStyleDisplayOrder = [
  DecisionStyle.rational,
  DecisionStyle.intuitive,
  DecisionStyle.dependent,
  DecisionStyle.avoidant,
  DecisionStyle.spontaneous,
];

DecisionStyleMeta metaFor(DecisionStyle s) => kDecisionStyleMeta[s]!;

/// 25 items — five per style. `scaleId` matches `DecisionStyle.id`.
///
/// Items are deliberately concrete (what to wear, how to study, which club
/// to join, how to spend money) so a teen can locate themselves in each
/// scenario rather than guess at an abstract trait.
const List<AssessmentItem> kDecisionStyleItems = [
  // ── Rational ────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'ds_rat_1',
    scaleId: 'rational',
    text: 'When I have a tough call to make \u2014 like which course to '
        'pick \u2014 I list the pros and cons before deciding.',
  ),
  AssessmentItem(
    id: 'ds_rat_2',
    scaleId: 'rational',
    text: 'Before I commit to anything important, I research it carefully '
        'online or ask trusted sources.',
  ),
  AssessmentItem(
    id: 'ds_rat_3',
    scaleId: 'rational',
    text: 'I think through the long-term effects of a choice before I '
        'make it.',
  ),
  AssessmentItem(
    id: 'ds_rat_4',
    scaleId: 'rational',
    text: 'I prefer to compare several options side by side rather than '
        'picking the first one that feels okay.',
  ),
  AssessmentItem(
    id: 'ds_rat_5',
    scaleId: 'rational',
    text: 'When I spend real money on something, I weigh quality, price '
        'and reviews methodically.',
  ),

  // ── Intuitive ──────────────────────────────────────────────────────
  AssessmentItem(
    id: 'ds_int_1',
    scaleId: 'intuitive',
    text: 'When I\u2019m picking a hobby or club to join, I usually go '
        'with what feels right in my gut.',
  ),
  AssessmentItem(
    id: 'ds_int_2',
    scaleId: 'intuitive',
    text: 'I trust my instincts \u2014 even when I can\u2019t fully '
        'explain why something feels like the right choice.',
  ),
  AssessmentItem(
    id: 'ds_int_3',
    scaleId: 'intuitive',
    text: 'If something just \u201Cclicks\u201D for me, I\u2019ll go with '
        'it without overthinking.',
  ),
  AssessmentItem(
    id: 'ds_int_4',
    scaleId: 'intuitive',
    text: 'When I read about a college or career, I often know in a '
        'flash whether it\u2019s for me.',
  ),
  AssessmentItem(
    id: 'ds_int_5',
    scaleId: 'intuitive',
    text: 'My first impressions usually turn out to be the best guide '
        'for me.',
  ),

  // ── Dependent ──────────────────────────────────────────────────────
  AssessmentItem(
    id: 'ds_dep_1',
    scaleId: 'dependent',
    text: 'Before making a big choice, I ask my parents or close friends '
        'what they think I should do.',
  ),
  AssessmentItem(
    id: 'ds_dep_2',
    scaleId: 'dependent',
    text: 'I feel more confident about a decision once someone I trust '
        'agrees with it.',
  ),
  AssessmentItem(
    id: 'ds_dep_3',
    scaleId: 'dependent',
    text: 'If I\u2019m torn between two options, I usually go with what '
        'the people around me recommend.',
  ),
  AssessmentItem(
    id: 'ds_dep_4',
    scaleId: 'dependent',
    text: 'I rarely commit to a serious decision without running it by '
        'someone first.',
  ),
  AssessmentItem(
    id: 'ds_dep_5',
    scaleId: 'dependent',
    text: 'When I\u2019m unsure, I\u2019d rather follow advice from '
        'someone older or wiser than just guess on my own.',
  ),

  // ── Avoidant ───────────────────────────────────────────────────────
  AssessmentItem(
    id: 'ds_avd_1',
    scaleId: 'avoidant',
    text: 'When a decision feels heavy, I tend to put it off as long as '
        'possible.',
  ),
  AssessmentItem(
    id: 'ds_avd_2',
    scaleId: 'avoidant',
    text: 'I\u2019d rather distract myself with something else than face '
        'a hard choice today.',
  ),
  AssessmentItem(
    id: 'ds_avd_3',
    scaleId: 'avoidant',
    text: 'I sometimes wait so long to decide that the choice gets made '
        'for me.',
  ),
  AssessmentItem(
    id: 'ds_avd_4',
    scaleId: 'avoidant',
    text: 'If a decision can wait until tomorrow, I\u2019ll usually let '
        'it wait.',
  ),
  AssessmentItem(
    id: 'ds_avd_5',
    scaleId: 'avoidant',
    text: 'I avoid thinking about big upcoming choices because they '
        'stress me out.',
  ),

  // ── Spontaneous ────────────────────────────────────────────────────
  AssessmentItem(
    id: 'ds_spo_1',
    scaleId: 'spontaneous',
    text: 'I often make decisions on the spot, without much planning '
        'ahead.',
  ),
  AssessmentItem(
    id: 'ds_spo_2',
    scaleId: 'spontaneous',
    text: 'I tend to lock in my choice fast \u2014 even on things that '
        'probably deserve more thought.',
  ),
  AssessmentItem(
    id: 'ds_spo_3',
    scaleId: 'spontaneous',
    text: 'If I\u2019m vibing with an idea, I\u2019ll act on it before I '
        'can talk myself out of it.',
  ),
  AssessmentItem(
    id: 'ds_spo_4',
    scaleId: 'spontaneous',
    text: 'I\u2019ve signed up for things impulsively that other people '
        'would have planned for weeks.',
  ),
  AssessmentItem(
    id: 'ds_spo_5',
    scaleId: 'spontaneous',
    text: 'I\u2019d rather decide quickly and move on than sit with it '
        'for hours.',
  ),
];
