// 72-item bank (3 items per strength) for the 24 VIA character strengths.
//
// SOURCE / LICENSING NOTE
// ────────────────────────
// The proprietary VIA-IS instrument (240 items) authored by the VIA Institute
// on Character is NOT used here — its items are not in the public domain.
//
// These 72 items are ORIGINAL, behaviorally-anchored self-statements written
// specifically for this app. They are adapted in spirit from the public-domain
// IPIP-VIA framework (Goldberg, ipip.ori.org) for self-reflection purposes
// only — not as a clinical instrument. Items follow the same conventions the
// IPIP project uses:
//   - First-person present-tense statements.
//   - Rated on a 5-point "Very inaccurate ↔ Very accurate" Likert scale.
//   - A mix of positively- and negatively-keyed items per strength to control
//     for acquiescence bias.
//
// Each strength has 3 items: two positively-keyed and one reverse-scored.
// Item ids follow the pattern `{strengthKey}_{n}` and are stable across
// shuffles — never reorder or renumber them once a result has been persisted.

import '../assessment_models.dart' show AssessmentItem;

/// The full 72-item bank. Order here is the canonical (un-shuffled) order
/// used only as a stable identity for items; the runtime UI shuffles them.
const List<AssessmentItem> kStrengthsItems = [
  // ── Creativity ────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'creativity_1',
    text: "I often come up with ideas other people haven't thought of.",
    scaleId: 'creativity',
  ),
  AssessmentItem(
    id: 'creativity_2',
    text: 'I enjoy finding new ways to do everyday things.',
    scaleId: 'creativity',
  ),
  AssessmentItem(
    id: 'creativity_3',
    text: 'Coming up with original ideas is hard for me.',
    scaleId: 'creativity',
    reverseScored: true,
  ),

  // ── Curiosity ─────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'curiosity_1',
    text: "I'm always asking questions about how things work.",
    scaleId: 'curiosity',
  ),
  AssessmentItem(
    id: 'curiosity_2',
    text: 'I love exploring new places, topics, or activities.',
    scaleId: 'curiosity',
  ),
  AssessmentItem(
    id: 'curiosity_3',
    text: "I get bored quickly when I'm learning about something new.",
    scaleId: 'curiosity',
    reverseScored: true,
  ),

  // ── Judgment ──────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'judgment_1',
    text: 'I weigh the evidence carefully before making up my mind.',
    scaleId: 'judgment',
  ),
  AssessmentItem(
    id: 'judgment_2',
    text: 'I try to see both sides of an argument before deciding.',
    scaleId: 'judgment',
  ),
  AssessmentItem(
    id: 'judgment_3',
    text: 'I jump to conclusions without thinking things through.',
    scaleId: 'judgment',
    reverseScored: true,
  ),

  // ── Love of Learning ──────────────────────────────────────────────────
  AssessmentItem(
    id: 'love-of-learning_1',
    text: "I love learning new things, even when there's no test to pass.",
    scaleId: 'love-of-learning',
  ),
  AssessmentItem(
    id: 'love-of-learning_2',
    text: 'When I find a topic I like, I want to dive deep into it.',
    scaleId: 'love-of-learning',
  ),
  AssessmentItem(
    id: 'love-of-learning_3',
    text: "I'd rather stick to what I already know than learn something new.",
    scaleId: 'love-of-learning',
    reverseScored: true,
  ),

  // ── Perspective ───────────────────────────────────────────────────────
  AssessmentItem(
    id: 'perspective_1',
    text: 'People come to me for advice when they have problems.',
    scaleId: 'perspective',
  ),
  AssessmentItem(
    id: 'perspective_2',
    text: 'I can help others see the bigger picture in a situation.',
    scaleId: 'perspective',
  ),
  AssessmentItem(
    id: 'perspective_3',
    text: "I'm not the person friends turn to when they need wisdom.",
    scaleId: 'perspective',
    reverseScored: true,
  ),

  // ── Bravery ───────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'bravery_1',
    text: "I speak up for what I believe in, even when it's unpopular.",
    scaleId: 'bravery',
  ),
  AssessmentItem(
    id: 'bravery_2',
    text: "I do what I think is right, even when I'm scared.",
    scaleId: 'bravery',
  ),
  AssessmentItem(
    id: 'bravery_3',
    text: 'I avoid situations where I might have to face my fears.',
    scaleId: 'bravery',
    reverseScored: true,
  ),

  // ── Perseverance ──────────────────────────────────────────────────────
  AssessmentItem(
    id: 'perseverance_1',
    text: 'I finish what I start, even when it gets hard.',
    scaleId: 'perseverance',
  ),
  AssessmentItem(
    id: 'perseverance_2',
    text: 'I keep working at something until I get it right.',
    scaleId: 'perseverance',
  ),
  AssessmentItem(
    id: 'perseverance_3',
    text: 'I tend to give up when things become difficult.',
    scaleId: 'perseverance',
    reverseScored: true,
  ),

  // ── Honesty ───────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'honesty_1',
    text: "I tell the truth even when it's uncomfortable.",
    scaleId: 'honesty',
  ),
  AssessmentItem(
    id: 'honesty_2',
    text: 'Friends would describe me as someone who is genuine.',
    scaleId: 'honesty',
  ),
  AssessmentItem(
    id: 'honesty_3',
    text: 'I sometimes pretend to be someone I am not, to fit in.',
    scaleId: 'honesty',
    reverseScored: true,
  ),

  // ── Zest ──────────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'zest_1',
    text: 'I throw myself into things with energy and excitement.',
    scaleId: 'zest',
  ),
  AssessmentItem(
    id: 'zest_2',
    text: 'I wake up most mornings feeling ready for the day.',
    scaleId: 'zest',
  ),
  AssessmentItem(
    id: 'zest_3',
    text: 'I often feel tired and low on motivation.',
    scaleId: 'zest',
    reverseScored: true,
  ),

  // ── Love ──────────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'love_1',
    text: 'There are people in my life I can fully be myself with.',
    scaleId: 'love',
  ),
  AssessmentItem(
    id: 'love_2',
    text: 'I show the people I love that they matter to me.',
    scaleId: 'love',
  ),
  AssessmentItem(
    id: 'love_3',
    text: 'I find it hard to feel close to people.',
    scaleId: 'love',
    reverseScored: true,
  ),

  // ── Kindness ──────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'kindness_1',
    text: 'I go out of my way to help people, even strangers.',
    scaleId: 'kindness',
  ),
  AssessmentItem(
    id: 'kindness_2',
    text: 'I look for the good in people.',
    scaleId: 'kindness',
  ),
  AssessmentItem(
    id: 'kindness_3',
    text: "Other people's problems are not my concern.",
    scaleId: 'kindness',
    reverseScored: true,
  ),

  // ── Social Intelligence ───────────────────────────────────────────────
  AssessmentItem(
    id: 'social-intelligence_1',
    text: "I can usually tell how someone is feeling, even when they don't say.",
    scaleId: 'social-intelligence',
  ),
  AssessmentItem(
    id: 'social-intelligence_2',
    text: 'I know what to say to put people at ease in a group.',
    scaleId: 'social-intelligence',
  ),
  AssessmentItem(
    id: 'social-intelligence_3',
    text: "I often misread other people's emotions.",
    scaleId: 'social-intelligence',
    reverseScored: true,
  ),

  // ── Teamwork ──────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'teamwork_1',
    text: "I do my fair share of the work when I'm part of a group.",
    scaleId: 'teamwork',
  ),
  AssessmentItem(
    id: 'teamwork_2',
    text: "I genuinely care about the success of teams I'm part of.",
    scaleId: 'teamwork',
  ),
  AssessmentItem(
    id: 'teamwork_3',
    text: "I'd rather work alone than as part of a team.",
    scaleId: 'teamwork',
    reverseScored: true,
  ),

  // ── Fairness ──────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'fairness_1',
    text: 'I treat everyone equally, regardless of who they are.',
    scaleId: 'fairness',
  ),
  AssessmentItem(
    id: 'fairness_2',
    text: 'I try to be fair, even when nobody is watching.',
    scaleId: 'fairness',
  ),
  AssessmentItem(
    id: 'fairness_3',
    text: 'I let my personal feelings decide who deserves what.',
    scaleId: 'fairness',
    reverseScored: true,
  ),

  // ── Leadership ────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'leadership_1',
    text: 'People look to me to organize group activities.',
    scaleId: 'leadership',
  ),
  AssessmentItem(
    id: 'leadership_2',
    text: "I'm good at helping a team work together toward a common goal.",
    scaleId: 'leadership',
  ),
  AssessmentItem(
    id: 'leadership_3',
    text: 'I avoid taking charge when a group needs direction.',
    scaleId: 'leadership',
    reverseScored: true,
  ),

  // ── Forgiveness ───────────────────────────────────────────────────────
  AssessmentItem(
    id: 'forgiveness_1',
    text: 'I let go of grudges quickly.',
    scaleId: 'forgiveness',
  ),
  AssessmentItem(
    id: 'forgiveness_2',
    text: 'When people hurt me, I try to understand why before judging them.',
    scaleId: 'forgiveness',
  ),
  AssessmentItem(
    id: 'forgiveness_3',
    text: 'I hold on to anger long after someone wrongs me.',
    scaleId: 'forgiveness',
    reverseScored: true,
  ),

  // ── Humility ──────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'humility_1',
    text: 'I let my accomplishments speak for themselves.',
    scaleId: 'humility',
  ),
  AssessmentItem(
    id: 'humility_2',
    text: "I'm comfortable when others get the credit for shared work.",
    scaleId: 'humility',
  ),
  AssessmentItem(
    id: 'humility_3',
    text: 'I like to make sure people know about my achievements.',
    scaleId: 'humility',
    reverseScored: true,
  ),

  // ── Prudence ──────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'prudence_1',
    text: 'I think carefully before making important decisions.',
    scaleId: 'prudence',
  ),
  AssessmentItem(
    id: 'prudence_2',
    text: 'I avoid taking risks that could backfire.',
    scaleId: 'prudence',
  ),
  AssessmentItem(
    id: 'prudence_3',
    text: 'I often act before thinking things through.',
    scaleId: 'prudence',
    reverseScored: true,
  ),

  // ── Self-Regulation ───────────────────────────────────────────────────
  AssessmentItem(
    id: 'self-regulation_1',
    text: "I can manage my emotions, even when I'm upset.",
    scaleId: 'self-regulation',
  ),
  AssessmentItem(
    id: 'self-regulation_2',
    text: "I stick to plans I make for myself, even when I don't feel like it.",
    scaleId: 'self-regulation',
  ),
  AssessmentItem(
    id: 'self-regulation_3',
    text: 'I lose my temper easily.',
    scaleId: 'self-regulation',
    reverseScored: true,
  ),

  // ── Appreciation of Beauty ────────────────────────────────────────────
  AssessmentItem(
    id: 'appreciation_1',
    text: 'I stop to notice beautiful things — a song, a sunset, a piece of art.',
    scaleId: 'appreciation',
  ),
  AssessmentItem(
    id: 'appreciation_2',
    text: 'I feel awed by people who are truly excellent at what they do.',
    scaleId: 'appreciation',
  ),
  AssessmentItem(
    id: 'appreciation_3',
    text: "I'm rarely moved by beauty or skill.",
    scaleId: 'appreciation',
    reverseScored: true,
  ),

  // ── Gratitude ─────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'gratitude_1',
    text: 'I often pause to feel thankful for what I have.',
    scaleId: 'gratitude',
  ),
  AssessmentItem(
    id: 'gratitude_2',
    text: "I make sure to tell people when they've helped me.",
    scaleId: 'gratitude',
  ),
  AssessmentItem(
    id: 'gratitude_3',
    text: "I focus more on what's missing than on what I've got.",
    scaleId: 'gratitude',
    reverseScored: true,
  ),

  // ── Hope ──────────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'hope_1',
    text: 'I believe things will turn out well, even when they look tough.',
    scaleId: 'hope',
  ),
  AssessmentItem(
    id: 'hope_2',
    text: 'I expect the best from my future.',
    scaleId: 'hope',
  ),
  AssessmentItem(
    id: 'hope_3',
    text: 'I find it hard to imagine good things coming my way.',
    scaleId: 'hope',
    reverseScored: true,
  ),

  // ── Humor ─────────────────────────────────────────────────────────────
  AssessmentItem(
    id: 'humor_1',
    text: 'I love making people laugh.',
    scaleId: 'humor',
  ),
  AssessmentItem(
    id: 'humor_2',
    text: 'I can find something funny in almost any situation.',
    scaleId: 'humor',
  ),
  AssessmentItem(
    id: 'humor_3',
    text: 'I take life and myself very seriously.',
    scaleId: 'humor',
    reverseScored: true,
  ),

  // ── Spirituality ──────────────────────────────────────────────────────
  AssessmentItem(
    id: 'spirituality_1',
    text: 'I feel my life has a deeper purpose.',
    scaleId: 'spirituality',
  ),
  AssessmentItem(
    id: 'spirituality_2',
    text: 'My beliefs about life give me a sense of direction.',
    scaleId: 'spirituality',
  ),
  AssessmentItem(
    id: 'spirituality_3',
    text: 'I find meaning in something bigger than myself.',
    scaleId: 'spirituality',
  ),
];
