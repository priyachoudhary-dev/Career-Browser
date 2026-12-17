// 48-item bank (6 per intelligence) for Gardner's Multiple Intelligences.
//
// SOURCE / LICENSING NOTE
// ────────────────────────
// There is no universally accepted public-domain MI inventory. These 48
// items are ORIGINAL self-statements written specifically for this app —
// behaviorally-anchored, teen-friendly, and framed as "real activities you
// might enjoy or be good at" rather than abstract claims about "intelligence".
// Items are positively-keyed (no reverse-scored items) — the construct is
// closer to "where do you feel strong and energised" than to a personality
// dimension where acquiescence-bias correction is essential.
//
// Item ids follow the pattern `{intelligenceKey}_{n}` and are stable across
// shuffles — never reorder or renumber them once a result has been persisted.

import '../assessment_models.dart' show AssessmentItem;

/// The full 48-item bank. Order here is the canonical (un-shuffled) order
/// — items are also presented in this order at runtime, since each section
/// is a single intelligence and shuffling within would only cost variety
/// without buying psychometric value.
const List<AssessmentItem> kMIItems = [
  // ── Linguistic ───────────────────────────────────────────────────────
  AssessmentItem(
    id: 'linguistic_1',
    text: 'I enjoy writing stories, essays, or articles for fun.',
    scaleId: 'linguistic',
  ),
  AssessmentItem(
    id: 'linguistic_2',
    text: 'I love reading books or long articles in my spare time.',
    scaleId: 'linguistic',
  ),
  AssessmentItem(
    id: 'linguistic_3',
    text: 'I pick up new words and expressions quickly.',
    scaleId: 'linguistic',
  ),
  AssessmentItem(
    id: 'linguistic_4',
    text: 'I enjoy debates, word games, or puzzles like crosswords.',
    scaleId: 'linguistic',
  ),
  AssessmentItem(
    id: 'linguistic_5',
    text: 'I find it easy to explain complicated ideas in clear words.',
    scaleId: 'linguistic',
  ),
  AssessmentItem(
    id: 'linguistic_6',
    text: 'I sometimes write poems, lyrics, or journal entries.',
    scaleId: 'linguistic',
  ),

  // ── Logical-Mathematical ─────────────────────────────────────────────
  AssessmentItem(
    id: 'logical_math_1',
    text: 'I can usually find a logical solution to a puzzle.',
    scaleId: 'logical_math',
  ),
  AssessmentItem(
    id: 'logical_math_2',
    text: 'I enjoy working through math problems or coding challenges.',
    scaleId: 'logical_math',
  ),
  AssessmentItem(
    id: 'logical_math_3',
    text: 'I like to spot patterns in numbers, data, or systems.',
    scaleId: 'logical_math',
  ),
  AssessmentItem(
    id: 'logical_math_4',
    text: "I notice when someone's argument doesn't add up logically.",
    scaleId: 'logical_math',
  ),
  AssessmentItem(
    id: 'logical_math_5',
    text: 'I enjoy strategy games like chess or planning-based video games.',
    scaleId: 'logical_math',
  ),
  AssessmentItem(
    id: 'logical_math_6',
    text: "I'm comfortable thinking in 'if this, then that' steps.",
    scaleId: 'logical_math',
  ),

  // ── Spatial ──────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'spatial_1',
    text: 'I can picture how furniture will fit in a room before moving it.',
    scaleId: 'spatial',
  ),
  AssessmentItem(
    id: 'spatial_2',
    text: 'I have a good sense of direction in new places.',
    scaleId: 'spatial',
  ),
  AssessmentItem(
    id: 'spatial_3',
    text: 'I enjoy drawing, painting, or designing things visually.',
    scaleId: 'spatial',
  ),
  AssessmentItem(
    id: 'spatial_4',
    text: 'I can rotate shapes or maps in my head pretty easily.',
    scaleId: 'spatial',
  ),
  AssessmentItem(
    id: 'spatial_5',
    text: 'I notice colour, layout, and composition in things around me.',
    scaleId: 'spatial',
  ),
  AssessmentItem(
    id: 'spatial_6',
    text: "I'd rather see a diagram than read a long explanation.",
    scaleId: 'spatial',
  ),

  // ── Bodily-Kinesthetic ───────────────────────────────────────────────
  AssessmentItem(
    id: 'bodily_kinesthetic_1',
    text: 'I learn dance moves or sports skills faster than most people.',
    scaleId: 'bodily_kinesthetic',
  ),
  AssessmentItem(
    id: 'bodily_kinesthetic_2',
    text: 'I enjoy building, fixing, or making things with my hands.',
    scaleId: 'bodily_kinesthetic',
  ),
  AssessmentItem(
    id: 'bodily_kinesthetic_3',
    text: "I think better when I'm moving — walking, pacing, or fidgeting.",
    scaleId: 'bodily_kinesthetic',
  ),
  AssessmentItem(
    id: 'bodily_kinesthetic_4',
    text: 'I have good coordination in physical activities.',
    scaleId: 'bodily_kinesthetic',
  ),
  AssessmentItem(
    id: 'bodily_kinesthetic_5',
    text: 'I pick up new physical skills (a sport, an instrument) quickly.',
    scaleId: 'bodily_kinesthetic',
  ),
  AssessmentItem(
    id: 'bodily_kinesthetic_6',
    text:
        'I enjoy activities that use my body — sports, dance, yoga, martial arts.',
    scaleId: 'bodily_kinesthetic',
  ),

  // ── Musical ──────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'musical_1',
    text: 'I can usually hear when an instrument is out of tune.',
    scaleId: 'musical',
  ),
  AssessmentItem(
    id: 'musical_2',
    text: 'Songs get stuck in my head easily, sometimes for days.',
    scaleId: 'musical',
  ),
  AssessmentItem(
    id: 'musical_3',
    text: 'I enjoy making music — singing, playing, or composing.',
    scaleId: 'musical',
  ),
  AssessmentItem(
    id: 'musical_4',
    text: 'I can keep a steady rhythm or beat without much effort.',
    scaleId: 'musical',
  ),
  AssessmentItem(
    id: 'musical_5',
    text: 'I notice the music in films, ads, or shows more than my friends do.',
    scaleId: 'musical',
  ),
  AssessmentItem(
    id: 'musical_6',
    text: 'I can pick up a melody after hearing it a few times.',
    scaleId: 'musical',
  ),

  // ── Interpersonal ────────────────────────────────────────────────────
  AssessmentItem(
    id: 'interpersonal_1',
    text: 'I notice when a friend is upset before they say anything.',
    scaleId: 'interpersonal',
  ),
  AssessmentItem(
    id: 'interpersonal_2',
    text: 'People often come to me to talk through their problems.',
    scaleId: 'interpersonal',
  ),
  AssessmentItem(
    id: 'interpersonal_3',
    text: "I'm good at reading the mood of a group.",
    scaleId: 'interpersonal',
  ),
  AssessmentItem(
    id: 'interpersonal_4',
    text: 'I find it easy to make new friends in unfamiliar settings.',
    scaleId: 'interpersonal',
  ),
  AssessmentItem(
    id: 'interpersonal_5',
    text: 'I can usually tell when someone is hiding how they really feel.',
    scaleId: 'interpersonal',
  ),
  AssessmentItem(
    id: 'interpersonal_6',
    text: 'I enjoy working in teams more than working alone.',
    scaleId: 'interpersonal',
  ),

  // ── Intrapersonal ────────────────────────────────────────────────────
  AssessmentItem(
    id: 'intrapersonal_1',
    text: 'I spend time reflecting on why I feel a certain way.',
    scaleId: 'intrapersonal',
  ),
  AssessmentItem(
    id: 'intrapersonal_2',
    text: 'I have a clear sense of my values and what matters to me.',
    scaleId: 'intrapersonal',
  ),
  AssessmentItem(
    id: 'intrapersonal_3',
    text: 'I know my own strengths and weaknesses well.',
    scaleId: 'intrapersonal',
  ),
  AssessmentItem(
    id: 'intrapersonal_4',
    text: 'I keep a journal or think back over my day.',
    scaleId: 'intrapersonal',
  ),
  AssessmentItem(
    id: 'intrapersonal_5',
    text: 'I notice my emotions early, before they take over.',
    scaleId: 'intrapersonal',
  ),
  AssessmentItem(
    id: 'intrapersonal_6',
    text:
        'When I make a decision, I can usually explain my real reasons to myself.',
    scaleId: 'intrapersonal',
  ),

  // ── Naturalist ───────────────────────────────────────────────────────
  AssessmentItem(
    id: 'naturalist_1',
    text: 'I notice subtle changes in nature like weather, plants, or birds.',
    scaleId: 'naturalist',
  ),
  AssessmentItem(
    id: 'naturalist_2',
    text: 'I can identify many trees, flowers, or animals by sight.',
    scaleId: 'naturalist',
  ),
  AssessmentItem(
    id: 'naturalist_3',
    text: 'I enjoy spending time outdoors — hiking, gardening, or just being out.',
    scaleId: 'naturalist',
  ),
  AssessmentItem(
    id: 'naturalist_4',
    text: 'I find it interesting how ecosystems and living things connect.',
    scaleId: 'naturalist',
  ),
  AssessmentItem(
    id: 'naturalist_5',
    text: 'I notice patterns in nature, like seasons or animal behaviour.',
    scaleId: 'naturalist',
  ),
  AssessmentItem(
    id: 'naturalist_6',
    text: 'I care about the environment and want to understand it better.',
    scaleId: 'naturalist',
  ),
];
