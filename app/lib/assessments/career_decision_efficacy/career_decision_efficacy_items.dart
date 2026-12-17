// Career Decision-Making Self-Efficacy — original item bank.
//
// We DELIBERATELY do not reproduce the proprietary CDMSE-SF (Betz, Klein &
// Taylor 1996, Mind Garden) instrument. Instead, this is an original
// teen-friendly battery written in the spirit of its 5-factor framework
// (which derives from Crites' Career Maturity model). The framework itself
// is the public conceptual model; the 25 items below are freshly authored
// in plain language for an Indian school/college audience.
//
// Each item is a confidence task framed implicitly by the screen heading
// ("How confident are you that you could…"), so the response scale is
// confidence — NOT agreement.

import '../assessment_models.dart';

/// The five subscales. Order here is also the order the user sees them
/// during the paginated quiz — knowing-yourself first, then outward into
/// information, choosing, planning and finally handling problems. The
/// arc mirrors the actual career-decision journey.
class CdmseSubscale {
  static const String selfAppraisal     = 'self_appraisal';
  static const String occInfo           = 'occupational_info';
  static const String goalSelection     = 'goal_selection';
  static const String planning          = 'planning';
  static const String problemSolving    = 'problem_solving';

  static const List<String> displayOrder = [
    selfAppraisal,
    occInfo,
    goalSelection,
    planning,
    problemSolving,
  ];
}

/// Friendly per-subscale metadata used by intro, quiz pages and result.
class CdmseSubscaleMeta {
  const CdmseSubscaleMeta({
    required this.id,
    required this.shortName,
    required this.pageTitle,
    required this.pageHint,
    required this.emoji,
    required this.strongLine,
    required this.growthLine,
    required this.nextActions,
  });

  /// Subscale id — stable across schema versions.
  final String id;

  /// Plain-English label shown in result bars ("Knowing yourself").
  final String shortName;

  /// Heading that anchors the quiz page ("Knowing yourself").
  final String pageTitle;

  /// One-line teaser under the page heading ("Confidence in reading your
  /// own strengths, interests and values.").
  final String pageHint;

  /// Decorative emoji for the page header / result bar.
  final String emoji;

  /// Positively framed paragraph shown when this is the user's strongest
  /// subscale.
  final String strongLine;

  /// Positively framed paragraph shown when this is the user's growth
  /// area. Frames a low score as "the easy next step", never a deficit.
  final String growthLine;

  /// 2–3 concrete things the user can do this week to grow this subscale.
  /// Bullet list, no terminating period needed (UI adds its own).
  final List<String> nextActions;
}

const Map<String, CdmseSubscaleMeta> kCdmseMeta = {
  CdmseSubscale.selfAppraisal: CdmseSubscaleMeta(
    id: CdmseSubscale.selfAppraisal,
    shortName: 'Knowing yourself',
    pageTitle: 'Knowing yourself',
    pageHint: "How sure you are about your own strengths, interests and "
        'values.',
    emoji: '🪞',
    strongLine: "You know yourself well — your strengths, what excites you "
        "and what you care about. That's the foundation everything else "
        'builds on; use it to filter career options ruthlessly.',
    growthLine: "A little more self-reflection is your easy next step. Once "
        'you can name what you love, hate and value, every other career '
        'choice gets simpler.',
    nextActions: [
      'List three activities that make you lose track of time — those are '
          'signal',
      "Write one paragraph about a moment you felt 'this is so me' and what "
          'it tells you',
      'Ask two people who know you well: "What do you think I am naturally '
          'good at?"',
    ],
  ),
  CdmseSubscale.occInfo: CdmseSubscaleMeta(
    id: CdmseSubscale.occInfo,
    shortName: 'Finding info',
    pageTitle: 'Finding info',
    pageHint: 'How sure you are that you can dig up real information about '
        'careers.',
    emoji: '🔎',
    strongLine: 'You know how to find out what a job is actually like — '
        'who to ask, what to read, where to look. That is a rare skill '
        'and it will keep your choices grounded in reality, not myths.',
    growthLine: 'Getting better at researching careers is the quickest win '
        'here — most "I don\'t know what to do" feelings melt once you '
        'know what each path actually looks like day-to-day.',
    nextActions: [
      'Pick 3 careers from your swipes and read one "day in the life" '
          'article for each this week',
      "Watch one long-form interview with someone in a field you're curious "
          'about',
      'Message one working professional on LinkedIn or through family — '
          'ask three honest questions',
    ],
  ),
  CdmseSubscale.goalSelection: CdmseSubscaleMeta(
    id: CdmseSubscale.goalSelection,
    shortName: 'Choosing',
    pageTitle: 'Choosing',
    pageHint: 'How sure you are about picking a career goal that fits you.',
    emoji: '🎯',
    strongLine: 'You are good at committing. You can hear all the options '
        'and still pick one — that is the move that turns "thinking about '
        'a career" into actually getting somewhere.',
    growthLine: 'Picking one direction (even just for this year) is the '
        'unlock. You do not need the forever answer — just enough '
        'commitment to try one path long enough to learn something.',
    nextActions: [
      'Shortlist three careers you find most interesting today',
      'Pick ONE to seriously explore for the next 4 weeks — others go on a '
          '"later" list',
      "Tell one person out loud what you're trying — it makes it real",
    ],
  ),
  CdmseSubscale.planning: CdmseSubscaleMeta(
    id: CdmseSubscale.planning,
    shortName: 'Planning',
    pageTitle: 'Planning',
    pageHint: 'How sure you are about laying out the steps to get there.',
    emoji: '🗺️',
    strongLine: 'You are a planner — you can break a big "what do I want '
        'to be?" into small steps and actually start walking. That is the '
        'difference between dreamers and doers.',
    growthLine: 'A simple plan would carry you a long way. You do not '
        'need a 5-year roadmap — just the next 3 steps written down on a '
        'page where you can see them.',
    nextActions: [
      'Write the 5 steps between you and one career you like — start with '
          'the next 1',
      "Find one college, course or programme that's a real path into it",
      'Block 30 minutes a week on your calendar called "career exploration"',
    ],
  ),
  CdmseSubscale.problemSolving: CdmseSubscaleMeta(
    id: CdmseSubscale.problemSolving,
    shortName: 'Solving problems',
    pageTitle: 'Solving problems',
    pageHint: 'How sure you are about handling setbacks along the way.',
    emoji: '🛠️',
    strongLine: "You don't fall apart when things wobble. You handle "
        'rejections, plan changes and pressure with a level head — that '
        'resilience is half the battle of a long career.',
    growthLine: 'Building your "Plan B muscle" is the easy lift. Almost no '
        'career goes straight — knowing you can adjust without panicking '
        'changes everything.',
    nextActions: [
      "Imagine your top career didn't work out — write down 2 close-by "
          'alternatives',
      'Talk to someone who switched careers and ask how they did it',
      'Next time you fail something, give yourself 24 hours of frustration, '
          'then write what you learned',
    ],
  ),
};

/// 25 ORIGINAL items — 5 per subscale.
///
/// Items are deliberately concrete tasks ("Find out…", "Pick…", "Map "
/// out…") so the user is rating confidence in *doing the thing*, not
/// agreement with an abstract statement. The screen frames each item with
/// "How confident are you that you could…" to lock the response set as
/// confidence, not agreement.
const List<AssessmentItem> kCdmseItems = <AssessmentItem>[
  // ── Self-appraisal — knowing yourself ──────────────────────────────────
  AssessmentItem(
    id: 'SA1', scaleId: CdmseSubscale.selfAppraisal,
    text: 'Honestly name your top three strengths if asked in an interview.',
  ),
  AssessmentItem(
    id: 'SA2', scaleId: CdmseSubscale.selfAppraisal,
    text: "Tell which school subjects truly excite you (not just the ones "
        "you're good at).",
  ),
  AssessmentItem(
    id: 'SA3', scaleId: CdmseSubscale.selfAppraisal,
    text: 'Decide whether a particular career fits the kind of person you '
        'are.',
  ),
  AssessmentItem(
    id: 'SA4', scaleId: CdmseSubscale.selfAppraisal,
    text: 'List the activities that make you lose track of time.',
  ),
  AssessmentItem(
    id: 'SA5', scaleId: CdmseSubscale.selfAppraisal,
    text: 'Explain in your own words what you really value in life.',
  ),

  // ── Occupational information — finding info ────────────────────────────
  AssessmentItem(
    id: 'OI1', scaleId: CdmseSubscale.occInfo,
    text: 'Find out what a Product Designer actually does on a normal '
        'Tuesday.',
  ),
  AssessmentItem(
    id: 'OI2', scaleId: CdmseSubscale.occInfo,
    text: "Reach out to someone working in a career you're curious about.",
  ),
  AssessmentItem(
    id: 'OI3', scaleId: CdmseSubscale.occInfo,
    text: 'Compare two careers on pay, work hours and what the day '
        'actually looks like.',
  ),
  AssessmentItem(
    id: 'OI4', scaleId: CdmseSubscale.occInfo,
    text: 'Track down which colleges or courses lead into a specific job.',
  ),
  AssessmentItem(
    id: 'OI5', scaleId: CdmseSubscale.occInfo,
    text: 'Read a long "day in the life" piece and pull out three real '
        'details you did not know.',
  ),

  // ── Goal selection — choosing ──────────────────────────────────────────
  AssessmentItem(
    id: 'GS1', scaleId: CdmseSubscale.goalSelection,
    text: 'Pick one career path to seriously explore this year.',
  ),
  AssessmentItem(
    id: 'GS2', scaleId: CdmseSubscale.goalSelection,
    text: 'Choose between two careers that both look good to you.',
  ),
  AssessmentItem(
    id: 'GS3', scaleId: CdmseSubscale.goalSelection,
    text: 'Decide on a stream, major or specialisation that fits you.',
  ),
  AssessmentItem(
    id: 'GS4', scaleId: CdmseSubscale.goalSelection,
    text: "Drop a popular option that doesn't feel right for you, even if "
        'others love it.',
  ),
  AssessmentItem(
    id: 'GS5', scaleId: CdmseSubscale.goalSelection,
    text: 'Commit to one direction without flip-flopping every other week.',
  ),

  // ── Planning — mapping the path ────────────────────────────────────────
  AssessmentItem(
    id: 'PL1', scaleId: CdmseSubscale.planning,
    text: 'Map out the steps to become what you want to be in 5 years.',
  ),
  AssessmentItem(
    id: 'PL2', scaleId: CdmseSubscale.planning,
    text: 'Find a college, course or training programme that fits your '
        'goal.',
  ),
  AssessmentItem(
    id: 'PL3', scaleId: CdmseSubscale.planning,
    text: 'Break one big career goal into small weekly actions you can '
        'actually do.',
  ),
  AssessmentItem(
    id: 'PL4', scaleId: CdmseSubscale.planning,
    text: 'Figure out which exams, skills or qualifications you would '
        'need.',
  ),
  AssessmentItem(
    id: 'PL5', scaleId: CdmseSubscale.planning,
    text: 'Build a study or skill-learning routine and stick to it for a '
        'whole month.',
  ),

  // ── Problem solving — handling setbacks ────────────────────────────────
  AssessmentItem(
    id: 'PS1', scaleId: CdmseSubscale.problemSolving,
    text: 'Change direction if your first plan stops working.',
  ),
  AssessmentItem(
    id: 'PS2', scaleId: CdmseSubscale.problemSolving,
    text: 'Keep going after a big setback like a failed exam or rejection.',
  ),
  AssessmentItem(
    id: 'PS3', scaleId: CdmseSubscale.problemSolving,
    text: "Come up with a Plan B if your first choice isn't available.",
  ),
  AssessmentItem(
    id: 'PS4', scaleId: CdmseSubscale.problemSolving,
    text: 'Handle pressure from family who want a different career for you.',
  ),
  AssessmentItem(
    id: 'PS5', scaleId: CdmseSubscale.problemSolving,
    text: 'Pick yourself up after a teacher or mentor doubts your choice.',
  ),
];

/// Dev-only sanity check — 5 items per subscale, no duplicate ids.
void assertCdmseBankShape() {
  assert(kCdmseItems.length == 25, 'expected 25 items, got ${kCdmseItems.length}');
  final ids = <String>{};
  final perScale = <String, int>{};
  for (final it in kCdmseItems) {
    assert(ids.add(it.id), 'duplicate item id ${it.id}');
    perScale[it.scaleId] = (perScale[it.scaleId] ?? 0) + 1;
  }
  for (final sid in CdmseSubscale.displayOrder) {
    assert(perScale[sid] == 5,
        'expected 5 items on $sid, got ${perScale[sid] ?? 0}');
  }
}
