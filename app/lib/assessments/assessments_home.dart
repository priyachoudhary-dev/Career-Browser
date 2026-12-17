import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import 'assessment_models.dart';
import 'assessment_storage.dart';
import 'big_five/big_five_screen.dart';
import 'career_decision_efficacy/career_decision_efficacy_screen.dart';
import 'decision_style/decision_style_screen.dart';
import 'emotional_intelligence/emotional_intelligence_screen.dart';
import 'grit/grit_screen.dart';
import 'growth_mindset/growth_mindset_screen.dart';
import 'multiple_intelligences/multiple_intelligences_screen.dart';
import 'riasec/riasec_screen.dart';
import 'self_efficacy/self_efficacy_screen.dart';
import 'strengths/strengths_screen.dart';
import 'work_values/work_values_screen.dart';

/// Landing screen for the assessments tab.
///
/// Cards are grouped into three themes so the (now 11-strong) catalogue
/// stays scannable:
///   1. What pulls you   — interests & values
///   2. Who you are      — personality, strengths, intelligences
///   3. How you decide   — mindset, action & confidence
///
/// Each card shows its purpose, time estimate, and (if already taken) a
/// short headline + subtitle saved by that assessment's result page.
class AssessmentsHomeScreen extends StatefulWidget {
  const AssessmentsHomeScreen({super.key});

  @override
  State<AssessmentsHomeScreen> createState() => _AssessmentsHomeScreenState();
}

@immutable
class _CardSpec {
  const _CardSpec({
    required this.kind,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.basedOn,
    required this.build,
  });

  final AssessmentKind kind;
  final String emoji;
  final String title;
  final String subtitle;
  final String duration;
  final String basedOn;
  final Widget Function() build;
}

@immutable
class _ThemeGroup {
  const _ThemeGroup({
    required this.title,
    required this.subtitle,
    required this.cards,
  });

  final String title;
  final String subtitle;
  final List<_CardSpec> cards;
}

/// Static catalogue of every shipping assessment, grouped by theme.
final _catalogue = <_ThemeGroup>[
  _ThemeGroup(
    title: 'What pulls you',
    subtitle: 'Interests and values that energise you',
    cards: [
      _CardSpec(
        kind: AssessmentKind.riasec,
        emoji: '🧭',
        title: 'Interest profile',
        subtitle: 'What kinds of activities pull you in?',
        duration: '~5 min · 60 questions',
        basedOn: "O*NET Interest Profiler · Holland's RIASEC",
        build: () => const RiasecAssessmentScreen(),
      ),
      _CardSpec(
        kind: AssessmentKind.workValues,
        emoji: '🧱',
        title: 'Work values',
        subtitle: 'What kind of work LIFE do you want?',
        duration: '~5 min · 30–40 questions',
        basedOn: "Super's Work Values · public domain",
        build: () => const WorkValuesAssessmentScreen(),
      ),
    ],
  ),
  _ThemeGroup(
    title: 'Who you are',
    subtitle: 'Personality, strengths, ways of thinking',
    cards: [
      _CardSpec(
        kind: AssessmentKind.bigFive,
        emoji: '🌱',
        title: 'Personality',
        subtitle: 'How you tend to think, feel and act',
        duration: '~7 min · 50 questions',
        basedOn: 'IPIP Big Five (OCEAN) · public domain',
        build: () => const BigFiveAssessmentScreen(),
      ),
      _CardSpec(
        kind: AssessmentKind.strengths,
        emoji: '⭐',
        title: 'Character strengths',
        subtitle: 'What you naturally do best',
        duration: '~10 min · 72 questions',
        basedOn: 'IPIP-VIA Character Strengths · public domain',
        build: () => const StrengthsAssessmentScreen(),
      ),
      _CardSpec(
        kind: AssessmentKind.multipleIntelligences,
        emoji: '🧠',
        title: 'Multiple intelligences',
        subtitle: 'The 8 ways your mind works best',
        duration: '~6 min · 40–48 questions',
        basedOn: "Gardner's MI framework (see caveat inside)",
        build: () => const MultipleIntelligencesAssessmentScreen(),
      ),
      _CardSpec(
        kind: AssessmentKind.emotionalIntelligence,
        emoji: '💗',
        title: 'Emotional intelligence',
        subtitle: 'How you understand & manage feelings',
        duration: '~5 min · 33 questions',
        basedOn: 'Schutte SSREI · public domain',
        build: () => const EmotionalIntelligenceAssessmentScreen(),
      ),
    ],
  ),
  _ThemeGroup(
    title: 'How you decide & persist',
    subtitle: 'Mindset, action, and confidence',
    cards: [
      _CardSpec(
        kind: AssessmentKind.grit,
        emoji: '🔥',
        title: 'Grit',
        subtitle: 'Perseverance and passion for long goals',
        duration: '~3 min · 12 questions',
        basedOn: 'Duckworth Grit Scale · public domain',
        build: () => const GritAssessmentScreen(),
      ),
      _CardSpec(
        kind: AssessmentKind.selfEfficacy,
        emoji: '💪',
        title: 'Confidence',
        subtitle: 'How sure you are you can handle things',
        duration: '~2 min · 10 questions',
        basedOn: 'Schwarzer–Jerusalem GSE · public domain',
        build: () => const SelfEfficacyAssessmentScreen(),
      ),
      _CardSpec(
        kind: AssessmentKind.careerDecisionEfficacy,
        emoji: '🧗',
        title: 'Career readiness',
        subtitle: 'How ready you feel to choose a path',
        duration: '~5 min · 25 questions',
        basedOn: 'CDMSE-SF · Betz, Klein & Taylor',
        build: () => const CareerDecisionEfficacyAssessmentScreen(),
      ),
      _CardSpec(
        kind: AssessmentKind.decisionStyle,
        emoji: '🎯',
        title: 'Decision style',
        subtitle: 'How you tend to make important choices',
        duration: '~5 min · 25 questions',
        basedOn: 'Scott & Bruce GDMS · public domain',
        build: () => const DecisionStyleAssessmentScreen(),
      ),
      _CardSpec(
        kind: AssessmentKind.growthMindset,
        emoji: '🌳',
        title: 'Mindset & control',
        subtitle: 'Do you believe abilities grow? Who shapes outcomes?',
        duration: '~3 min · 12 questions',
        basedOn: 'Dweck Mindset + Rotter Locus of Control',
        build: () => const GrowthMindsetAssessmentScreen(),
      ),
    ],
  ),
];

class _AssessmentsHomeScreenState extends State<AssessmentsHomeScreen> {
  @override
  void initState() {
    super.initState();
    AssessmentStorage.instance.warmUp();
  }

  Future<void> _open(_CardSpec spec) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => spec.build()),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('Discover yourself')),
      body: SafeArea(
        child: ValueListenableBuilder<int>(
          valueListenable: AssessmentStorage.instance.revision,
          builder: (context, _, _) {
            final tc = AppTokens.of(context).colors;
            final children = <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 4, 0, 20),
                child: Text(
                  'Science-backed quizzes — each takes a few minutes. '
                  'Together they paint a richer picture of what you '
                  'enjoy, who you are, and how you act. All results '
                  'stay on your phone.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: tc.heading.withValues(alpha: 0.88),
                        height: 1.4,
                      ),
                ),
              ),
            ];

            for (final group in _catalogue) {
              children.add(_GroupHeader(title: group.title, subtitle: group.subtitle));
              for (final spec in group.cards) {
                children.add(Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _AssessmentCard(spec: spec, onStart: () => _open(spec)),
                ));
              }
              children.add(const SizedBox(height: 12));
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: children,
            );
          },
        ),
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 4, 0, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              color: tc.heading,
              fontWeight: FontWeight.w800,
              fontSize: 13,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              color: tc.heading.withValues(alpha: 0.88),
              fontSize: 12.5,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _AssessmentCard extends StatelessWidget {
  const _AssessmentCard({required this.spec, required this.onStart});

  final _CardSpec spec;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final cached = AssessmentStorage.instance.peek(spec.kind);
    final hasResult = cached != null;
    final headline = cached?['headline'] as String?;
    final subtitleText = cached?['subtitle'] as String?;

    return Material(
      color: tc.cardBackBg,
      borderRadius: BorderRadius.circular(tokens.shape.radiusLarge * 0.7),
      child: InkWell(
        borderRadius: BorderRadius.circular(tokens.shape.radiusLarge * 0.7),
        onTap: onStart,
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(spec.emoji, style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          spec.title,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: tc.cardBackHeading,
                                fontSize: 17,
                              ),
                        ),
                        Text(
                          spec.subtitle,
                          style: TextStyle(
                            color: tc.heading.withValues(alpha: 0.88),
                            fontSize: 12.5,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (hasResult) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
                  decoration: BoxDecoration(
                    color: tc.cardBackAccent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(tokens.shape.radiusMedium),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        headline ?? 'Completed',
                        style: TextStyle(
                          color: tc.cardBackAccent,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      if ((subtitleText ?? '').isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            subtitleText!,
                            style: TextStyle(
                              color: tc.heading.withValues(alpha: 0.90),
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.schedule_rounded,
                      size: 13, color: tc.heading.withValues(alpha: 0.80)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      spec.duration,
                      style: TextStyle(
                        color: tc.heading.withValues(alpha: 0.85),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: onStart,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    icon: Icon(
                      hasResult ? Icons.replay_rounded : Icons.play_arrow_rounded,
                      size: 16,
                    ),
                    label: Text(hasResult ? 'Retake' : 'Start'),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                spec.basedOn,
                style: TextStyle(
                  color: tc.heading.withValues(alpha: 0.80),
                  fontSize: 10,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
