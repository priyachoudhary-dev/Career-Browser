// RIASEC interest items + scale metadata.
//
// The RIASEC framework is John Holland's six-type theory of vocational
// interests (Realistic, Investigative, Artistic, Social, Enterprising,
// Conventional). It is the same model that powers the U.S. Department of
// Labor's free O*NET Interest Profiler (https://www.onetcenter.org/IP.html).
//
// Following the O*NET IP format, every item is a short "would you enjoy
// doing this activity" statement; each loads onto exactly one scale and
// none are reverse-keyed. The items below are original phrasings written
// for this app — India-aware, teen-friendly, jargon-free — that match the
// O*NET IP construct definitions for each scale. The Holland framework
// itself is academic (Holland, 1959; 1997) and not copyrighted.
//
// 60 items total (10 per scale), matching the size of the O*NET IP Short
// Form. Item ids are stable strings (`r1`…`c10`) so saved progress could
// later be re-keyed without depending on list order.

import 'package:flutter/material.dart';

import '../assessment_models.dart';

/// One RIASEC scale's user-facing metadata.
@immutable
class RiasecScale {
  const RiasecScale({
    required this.letter,
    required this.name,
    required this.friendlyName,
    required this.tagline,
    required this.description,
    required this.icon,
    required this.color,
  });

  /// 'R', 'I', 'A', 'S', 'E', or 'C'.
  final String letter;

  /// Academic name, e.g. "Investigative".
  final String name;

  /// Plain-language label used in result cards, e.g. "Thinkers".
  final String friendlyName;

  /// One-line vibe, e.g. "Curious, analytical, loves to figure things out."
  final String tagline;

  /// 2-3 sentence description shown on the result page next to the bar.
  final String description;

  final IconData icon;

  /// Bar / chip accent color. Distinct hues across the six scales so the
  /// chart stays readable; brand colors still come from [AppTokens] for
  /// everything else.
  final Color color;
}

/// Ordered R-I-A-S-E-C metadata table. The order matches Holland's hexagon
/// and is how the result bar chart and Holland-code letters are displayed.
const List<RiasecScale> kRiasecScales = [
  RiasecScale(
    letter: 'R',
    name: 'Realistic',
    friendlyName: 'Builders',
    tagline: 'Hands-on, practical, loves to make and fix things.',
    description:
        'You like working with your hands, tools, machines, plants, or '
        'animals. You enjoy concrete problems where the answer is something '
        'you can see, touch, or test in the real world.',
    icon: Icons.handyman_outlined,
    color: Color(0xFFD97706),
  ),
  RiasecScale(
    letter: 'I',
    name: 'Investigative',
    friendlyName: 'Thinkers',
    tagline: 'Curious, analytical, loves to figure things out.',
    description:
        'You are drawn to ideas, research, and figuring out why things work '
        'the way they do. You enjoy digging into data, running experiments, '
        'and solving problems with logic.',
    icon: Icons.science_outlined,
    color: Color(0xFF2563EB),
  ),
  RiasecScale(
    letter: 'A',
    name: 'Artistic',
    friendlyName: 'Creators',
    tagline: 'Imaginative, expressive, loves to make something new.',
    description:
        'You think in colors, sounds, stories, or movement. You enjoy work '
        'that has room for self-expression and prefer open-ended projects '
        'over rigid rules.',
    icon: Icons.palette_outlined,
    color: Color(0xFFDB2777),
  ),
  RiasecScale(
    letter: 'S',
    name: 'Social',
    friendlyName: 'Helpers',
    tagline: 'Warm, supportive, loves to be there for people.',
    description:
        'You feel energised by helping, teaching, caring for, or listening '
        'to other people. You enjoy work where the impact on a real human '
        'is the whole point.',
    icon: Icons.volunteer_activism_outlined,
    color: Color(0xFF16A34A),
  ),
  RiasecScale(
    letter: 'E',
    name: 'Enterprising',
    friendlyName: 'Persuaders',
    tagline: 'Bold, persuasive, loves to lead and start things.',
    description:
        'You like leading, persuading, and getting things done. You enjoy '
        'taking risks, pitching ideas, and rallying people toward a shared '
        'goal — whether in business, politics, or your own venture.',
    icon: Icons.campaign_outlined,
    color: Color(0xFFDC2626),
  ),
  RiasecScale(
    letter: 'C',
    name: 'Conventional',
    friendlyName: 'Organizers',
    tagline: 'Careful, structured, loves order and accuracy.',
    description:
        'You like clear systems, neat records, and tasks where accuracy '
        'matters. You enjoy bringing order to messy information and making '
        'sure nothing important slips through the cracks.',
    icon: Icons.checklist_rounded,
    color: Color(0xFF0891B2),
  ),
];

/// Lookup by letter — useful when reading saved scores back from storage.
RiasecScale riasecScaleOf(String letter) => kRiasecScales.firstWhere(
      (s) => s.letter == letter.toUpperCase(),
      orElse: () => kRiasecScales.first,
    );

/// Stem shown before each item statement on the quiz screens.
const String kRiasecQuestionPrompt = 'Would you enjoy this?';

/// The 60-item RIASEC bank. Order is deliberately not grouped by scale —
/// items are interleaved so the user sees a mix of activity types rather
/// than 10 in a row of the same flavour.
const List<AssessmentItem> kRiasecItems = [
  // ── R: Realistic — hands-on / mechanical / outdoor / physical ────────
  AssessmentItem(id: 'r1',  scaleId: 'R', text: 'Repair a bicycle that has stopped shifting gears.'),
  AssessmentItem(id: 'r2',  scaleId: 'R', text: 'Build a wooden bookshelf from raw planks.'),
  AssessmentItem(id: 'r3',  scaleId: 'R', text: 'Install electrical wiring in a new room.'),
  AssessmentItem(id: 'r4',  scaleId: 'R', text: 'Service the engine of a motorcycle.'),
  AssessmentItem(id: 'r5',  scaleId: 'R', text: 'Drive a tractor and plough a field.'),
  AssessmentItem(id: 'r6',  scaleId: 'R', text: 'Train and care for working farm animals.'),
  AssessmentItem(id: 'r7',  scaleId: 'R', text: 'Use power tools to shape a metal part.'),
  AssessmentItem(id: 'r8',  scaleId: 'R', text: 'Lay tiles in a kitchen until the pattern is perfect.'),
  AssessmentItem(id: 'r9',  scaleId: 'R', text: 'Lead a multi-day trek through forest terrain.'),
  AssessmentItem(id: 'r10', scaleId: 'R', text: 'Assemble and test a small drone from a kit.'),

  // ── I: Investigative — research / analytical / scientific ───────────
  AssessmentItem(id: 'i1',  scaleId: 'I', text: 'Run an experiment in a chemistry lab.'),
  AssessmentItem(id: 'i2',  scaleId: 'I', text: 'Study how a virus spreads through a community.'),
  AssessmentItem(id: 'i3',  scaleId: 'I', text: 'Solve advanced math problems for the fun of it.'),
  AssessmentItem(id: 'i4',  scaleId: 'I', text: 'Investigate fossils to learn about ancient life.'),
  AssessmentItem(id: 'i5',  scaleId: 'I', text: 'Analyse a large dataset to test a hypothesis.'),
  AssessmentItem(id: 'i6',  scaleId: 'I', text: 'Design a study to understand human behaviour.'),
  AssessmentItem(id: 'i7',  scaleId: 'I', text: 'Write code that solves a tricky algorithm.'),
  AssessmentItem(id: 'i8',  scaleId: 'I', text: 'Examine the structure of a distant galaxy.'),
  AssessmentItem(id: 'i9',  scaleId: 'I', text: 'Sift through evidence to figure out a mystery.'),
  AssessmentItem(id: 'i10', scaleId: 'I', text: 'Compare two new medicines in a clinical trial.'),

  // ── A: Artistic — creative / expressive / imaginative ───────────────
  AssessmentItem(id: 'a1',  scaleId: 'A', text: 'Write a short story from a single image.'),
  AssessmentItem(id: 'a2',  scaleId: 'A', text: 'Compose original music for a short film.'),
  AssessmentItem(id: 'a3',  scaleId: 'A', text: 'Paint a portrait of someone you know.'),
  AssessmentItem(id: 'a4',  scaleId: 'A', text: 'Direct a short film with a small crew.'),
  AssessmentItem(id: 'a5',  scaleId: 'A', text: 'Design outfits for a fashion show.'),
  AssessmentItem(id: 'a6',  scaleId: 'A', text: 'Photograph street life around your city.'),
  AssessmentItem(id: 'a7',  scaleId: 'A', text: 'Choreograph a dance for a school festival.'),
  AssessmentItem(id: 'a8',  scaleId: 'A', text: 'Sculpt a figure out of clay.'),
  AssessmentItem(id: 'a9',  scaleId: 'A', text: 'Illustrate a children\u2019s storybook.'),
  AssessmentItem(id: 'a10', scaleId: 'A', text: 'Write spoken-word poetry about daily life.'),

  // ── S: Social — helping / teaching / caring ─────────────────────────
  AssessmentItem(id: 's1',  scaleId: 'S', text: 'Teach younger kids how to read.'),
  AssessmentItem(id: 's2',  scaleId: 'S', text: 'Tutor classmates who are stuck on a topic.'),
  AssessmentItem(id: 's3',  scaleId: 'S', text: 'Help patients recover movement after surgery.'),
  AssessmentItem(id: 's4',  scaleId: 'S', text: 'Counsel students who are choosing a career.'),
  AssessmentItem(id: 's5',  scaleId: 'S', text: 'Volunteer regularly at an old-age home.'),
  AssessmentItem(id: 's6',  scaleId: 'S', text: 'Mediate an argument between two friends.'),
  AssessmentItem(id: 's7',  scaleId: 'S', text: 'Lead an awareness drive about mental health.'),
  AssessmentItem(id: 's8',  scaleId: 'S', text: 'Coach a school sports team through a season.'),
  AssessmentItem(id: 's9',  scaleId: 'S', text: 'Run workshops for first-generation learners.'),
  AssessmentItem(id: 's10', scaleId: 'S', text: 'Help families affected by a flood get back on their feet.'),

  // ── E: Enterprising — leading / persuading / business ───────────────
  AssessmentItem(id: 'e1',  scaleId: 'E', text: 'Start a small business of your own.'),
  AssessmentItem(id: 'e2',  scaleId: 'E', text: 'Pitch a startup idea to investors.'),
  AssessmentItem(id: 'e3',  scaleId: 'E', text: 'Negotiate the price of a large purchase.'),
  AssessmentItem(id: 'e4',  scaleId: 'E', text: 'Manage a clothing store and its team.'),
  AssessmentItem(id: 'e5',  scaleId: 'E', text: 'Convince classmates to vote for you in a school election.'),
  AssessmentItem(id: 'e6',  scaleId: 'E', text: 'Run a fundraising campaign for a cause you believe in.'),
  AssessmentItem(id: 'e7',  scaleId: 'E', text: 'Host a podcast and interview interesting people.'),
  AssessmentItem(id: 'e8',  scaleId: 'E', text: 'Lead a team on an inter-college project.'),
  AssessmentItem(id: 'e9',  scaleId: 'E', text: 'Plan and launch a new product in the market.'),
  AssessmentItem(id: 'e10', scaleId: 'E', text: 'Speak on stage to a large audience.'),

  // ── C: Conventional — organising / detail / data / structured ───────
  AssessmentItem(id: 'c1',  scaleId: 'C', text: 'Keep accurate records of a club\u2019s expenses.'),
  AssessmentItem(id: 'c2',  scaleId: 'C', text: 'Organise a library by topic and author.'),
  AssessmentItem(id: 'c3',  scaleId: 'C', text: 'Maintain spreadsheets of a small shop\u2019s sales.'),
  AssessmentItem(id: 'c4',  scaleId: 'C', text: 'Proofread a long report for errors.'),
  AssessmentItem(id: 'c5',  scaleId: 'C', text: 'Schedule appointments for a busy clinic.'),
  AssessmentItem(id: 'c6',  scaleId: 'C', text: 'Audit the accounts of a non-profit.'),
  AssessmentItem(id: 'c7',  scaleId: 'C', text: 'Update a customer database every week.'),
  AssessmentItem(id: 'c8',  scaleId: 'C', text: 'Help a family file their income tax return.'),
  AssessmentItem(id: 'c9',  scaleId: 'C', text: 'Track inventory across a warehouse.'),
  AssessmentItem(id: 'c10', scaleId: 'C', text: 'Format a 50-page report so every chapter looks neat.'),
];

/// Sanity asserts — kept as a function rather than a top-level assert so it
/// runs only in debug builds without affecting startup time.
void assertRiasecBankShape() {
  assert(kRiasecItems.length == 60, 'expected 60 RIASEC items');
  for (final scale in kRiasecScales) {
    final n = kRiasecItems.where((it) => it.scaleId == scale.letter).length;
    assert(n == 10, 'expected 10 items for scale ${scale.letter}, got $n');
  }
  final ids = kRiasecItems.map((it) => it.id).toSet();
  assert(ids.length == kRiasecItems.length, 'duplicate RIASEC item ids');
}
