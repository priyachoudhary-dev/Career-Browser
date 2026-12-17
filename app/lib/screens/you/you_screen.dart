// "You" tab — the unified self-portrait built from all 11 assessments.
//
// Layout (top → bottom, inside a single scroll view):
//   1. Hero card     — avatar + "Your profile so far" + progress bar.
//   2. Trait chips   — horizontal strip of dominant traits (≤ 8).
//   3. Narrative card — Gemini-generated paragraph, with Generate /
//                       Regenerate affordances and an inline spinner.
//   4. Themed sections — three groups matching the assessments_home
//                        catalogue. Each completed quiz renders a one-line
//                        summary; incomplete ones are faded with a
//                        "Take this — 5 min" CTA pointing at the catalogue.
//
// A pinned "Share my profile" bar lives at the bottom of the screen.
//
// All colours come from [AppTokens.of(context).colors] — no hardcoded
// hex anywhere in this file. (PDF colour constants live inside
// pdf_export.dart for the same reason.)

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../assessments/assessment_models.dart';
import '../../assessments/assessment_storage.dart';
import '../../assessments/assessments_home.dart';
import '../../data/api_errors.dart';
import '../../data/profile_synthesis.dart';
import '../../services/narrative_service.dart';
import '../../services/pdf_export.dart';
import '../../theme/app_theme.dart';
import '../../theme/theme_config.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/error_view.dart';
import '../../widgets/skeleton.dart';
import '../onboarding/onboarding_state.dart';

class YouScreen extends StatefulWidget {
  const YouScreen({super.key});

  @override
  State<YouScreen> createState() => _YouScreenState();
}

class _YouScreenState extends State<YouScreen> {
  String? _narrative;
  DateTime? _narrativeAt;
  bool _loadingNarrative = false;
  ApiError? _narrativeError;
  bool _sharing = false;
  String? _firstName;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await AssessmentStorage.instance.warmUp();
    final cached = await NarrativeService.cached();
    final at = await NarrativeService.cachedAt();
    final profile = await OnboardingState.readProfile();
    if (!mounted) return;
    setState(() {
      _narrative = cached;
      _narrativeAt = at;
      _firstName = profile?.firstName;
    });
  }

  Future<void> _generate({bool regenerate = false}) async {
    setState(() {
      _loadingNarrative = true;
      _narrativeError = null;
      if (regenerate) _narrative = null;
    });
    try {
      final text = await NarrativeService.generate();
      final at = await NarrativeService.cachedAt();
      if (!mounted) return;
      setState(() {
        _narrative = text;
        _narrativeAt = at;
        _loadingNarrative = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _narrativeError = asApiError(e);
        _loadingNarrative = false;
      });
    }
  }

  Future<void> _share() async {
    setState(() => _sharing = true);
    try {
      await PdfExport.generateAndShare(context);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  void _openCatalogue() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AssessmentsHomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('You')),
      body: SafeArea(
        child: ValueListenableBuilder<int>(
          valueListenable: AssessmentStorage.instance.revision,
          builder: (context, _, _) {
            final synthesis = buildSynthesis();
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                    children: [
                      _HeroCard(synthesis: synthesis, firstName: _firstName),
                      const SizedBox(height: 16),
                      if (synthesis.topTraits.isNotEmpty) ...[
                        _TraitsStrip(traits: synthesis.topTraits),
                        const SizedBox(height: 18),
                      ],
                      _NarrativeBlock(
                        narrative: _narrative,
                        narrativeAt: _narrativeAt,
                        loading: _loadingNarrative,
                        error: _narrativeError,
                        canGenerate: synthesis.completedCount > 0,
                        onGenerate: _generate,
                        onRegenerate: () => _generate(regenerate: true),
                      ),
                      const SizedBox(height: 22),
                      ..._buildThemedSections(synthesis),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
                _ShareBar(
                  enabled: synthesis.completedCount >= 1 && !_sharing,
                  loading: _sharing,
                  onShare: _share,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── Themed sections ─────────────────────────────────────────────────

  static const _groups = <_ThemeGroup>[
    _ThemeGroup(
      title: 'What pulls you',
      subtitle: 'Interests and values',
      kinds: [AssessmentKind.riasec, AssessmentKind.workValues],
    ),
    _ThemeGroup(
      title: 'Who you are',
      subtitle: 'Personality, strengths, ways of thinking',
      kinds: [
        AssessmentKind.bigFive,
        AssessmentKind.strengths,
        AssessmentKind.multipleIntelligences,
        AssessmentKind.emotionalIntelligence,
      ],
    ),
    _ThemeGroup(
      title: 'How you decide & persist',
      subtitle: 'Mindset, action, and confidence',
      kinds: [
        AssessmentKind.grit,
        AssessmentKind.selfEfficacy,
        AssessmentKind.careerDecisionEfficacy,
        AssessmentKind.decisionStyle,
        AssessmentKind.growthMindset,
      ],
    ),
  ];

  List<Widget> _buildThemedSections(ProfileSynthesis synthesis) {
    final widgets = <Widget>[];
    for (final group in _groups) {
      widgets.add(_SectionHeader(title: group.title, subtitle: group.subtitle));
      for (final kind in group.kinds) {
        final completed = synthesis.isComplete(kind);
        final summary = synthesis.oneLineSummaries[kind];
        widgets.add(Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _KindRow(
            kind: kind,
            completed: completed,
            summary: summary,
            onTap: _openCatalogue,
          ),
        ));
      }
      widgets.add(const SizedBox(height: 8));
    }
    return widgets;
  }
}

// ── Hero ────────────────────────────────────────────────────────────────

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.synthesis, this.firstName});

  final ProfileSynthesis synthesis;
  final String? firstName;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final fraction = synthesis.totalCount == 0
        ? 0.0
        : synthesis.completedCount / synthesis.totalCount;
    final name = firstName?.trim();
    final title = (name != null && name.isNotEmpty)
        ? 'Hello, $name!'
        : 'Your profile so far';
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        color: tc.cardSurface,
        borderRadius: BorderRadius.circular(tokens.shape.radiusLarge * 0.65),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            offset: const Offset(0, 6),
            blurRadius: 18,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: tc.appBackground,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              _heroEmoji(synthesis.completedCount),
              style: const TextStyle(fontSize: 30),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: tc.appBackgroundDeep,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${synthesis.completedCount} of ${synthesis.totalCount}'
                  ' assessments completed',
                  style: TextStyle(
                    color: tc.bodyOnPrimary.withValues(alpha: 0.78),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: Stack(
                    children: [
                      Container(
                        height: 8,
                        color: tc.bodyOnPrimary.withValues(alpha: 0.08),
                      ),
                      FractionallySizedBox(
                        widthFactor: fraction.clamp(0.0, 1.0),
                        child: Container(
                          height: 8,
                          color: tc.cardBackAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _heroEmoji(int completed) {
    if (completed == 0) return '🌱';
    if (completed < 4) return '🌿';
    if (completed < 8) return '🌳';
    return '🌟';
  }
}

// ── Traits strip ────────────────────────────────────────────────────────

class _TraitsStrip extends StatelessWidget {
  const _TraitsStrip({required this.traits});
  final List<String> traits;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TOP TRAITS',
          style: TextStyle(
            color: tc.heading,
            fontWeight: FontWeight.w800,
            fontSize: 12.5,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: traits.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final t = traits[i];
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: tc.chipBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  t,
                  style: TextStyle(
                    color: tc.chipFg,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Narrative ───────────────────────────────────────────────────────────

class _NarrativeBlock extends StatelessWidget {
  const _NarrativeBlock({
    required this.narrative,
    required this.narrativeAt,
    required this.loading,
    required this.error,
    required this.canGenerate,
    required this.onGenerate,
    required this.onRegenerate,
  });

  final String? narrative;
  final DateTime? narrativeAt;
  final bool loading;
  final ApiError? error;
  final bool canGenerate;
  final VoidCallback onGenerate;
  final VoidCallback onRegenerate;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final radius = BorderRadius.circular(tokens.shape.radiusLarge * 0.65);

    if (loading) {
      return _frame(
        tc: tc,
        radius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome_rounded,
                      size: 18, color: tc.appBackgroundDeep),
                  const SizedBox(width: 6),
                  Text(
                    'Weaving your story…',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: tc.appBackgroundDeep,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const SkeletonText(lines: 8, fontSize: 14.5, spacing: 10),
            ],
          ),
        ),
      );
    }

    if (error != null) {
      return _frame(
        tc: tc,
        radius: radius,
        child: ErrorView(
          error: error!,
          onRetry: canGenerate ? onGenerate : null,
          compact: true,
        ),
      );
    }

    final text = narrative;
    if (text == null || text.trim().isEmpty) {
      return _frame(
        tc: tc,
        radius: radius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your story, in your words',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: tc.appBackgroundDeep,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              canGenerate
                  ? 'Let AI turn your quiz results into a short narrative '
                      'about how you see the world and what energises you.'
                  : 'Complete at least one quiz to unlock your '
                      'personalised AI narrative.',
              style: TextStyle(
                color: tc.bodyOnPrimary.withValues(alpha: 0.78),
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: canGenerate ? onGenerate : null,
                icon: const Icon(Icons.auto_awesome_rounded),
                label: const Text('Generate my narrative'),
              ),
            ),
          ],
        ),
      );
    }

    return _frame(
      tc: tc,
      radius: radius,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded,
                  size: 18, color: tc.appBackgroundDeep),
              const SizedBox(width: 6),
              Text(
                'Your story so far',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: tc.appBackgroundDeep,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: SingleChildScrollView(
              child: Text(
                text.trim(),
                style: GoogleFonts.lora(
                  color: tc.bodyOnPrimary,
                  fontSize: 14.5,
                  height: 1.6,
                  letterSpacing: 0.1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (narrativeAt != null)
                Expanded(
                  child: Text(
                    'Generated ${_relative(narrativeAt!)}',
                    style: TextStyle(
                      color: tc.bodyOnPrimary.withValues(alpha: 0.55),
                      fontSize: 11.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                )
              else
                const Spacer(),
              TextButton.icon(
                onPressed: onRegenerate,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Regenerate'),
                style: TextButton.styleFrom(
                  foregroundColor: tc.appBackgroundDeep,
                  visualDensity: VisualDensity.compact,
                  textStyle: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _frame({
    required ThemeColors tc,
    required BorderRadius radius,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: tc.cardSurface,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            offset: const Offset(0, 6),
            blurRadius: 16,
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: child,
    );
  }

  String _relative(DateTime when) {
    final now = DateTime.now();
    final diff = now.difference(when);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    if (diff.inDays < 30) return '${diff.inDays} d ago';
    return when.toIso8601String().substring(0, 10);
  }
}

// ── Themed group ─────────────────────────────────────────────────────────

class _ThemeGroup {
  const _ThemeGroup({
    required this.title,
    required this.subtitle,
    required this.kinds,
  });
  final String title;
  final String subtitle;
  final List<AssessmentKind> kinds;
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 6, 0, 10),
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
              color: tc.heading.withValues(alpha: 0.78),
              fontSize: 12.5,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _KindRow extends StatelessWidget {
  const _KindRow({
    required this.kind,
    required this.completed,
    required this.summary,
    required this.onTap,
  });

  final AssessmentKind kind;
  final bool completed;
  final String? summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final radius = BorderRadius.circular(tokens.shape.radiusLarge * 0.55);
    final meta = _meta(kind);

    return Material(
      color: completed
          ? tc.cardSurface
          : tc.cardSurface.withValues(alpha: 0.55),
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(meta.emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meta.title,
                      style:
                          Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: tc.appBackgroundDeep,
                                fontWeight: FontWeight.w800,
                                fontSize: 14.5,
                              ),
                    ),
                    const SizedBox(height: 2),
                    if (completed && (summary?.trim().isNotEmpty ?? false))
                      Text(
                        summary!.trim(),
                        style: TextStyle(
                          color: tc.heading.withValues(alpha: 0.88),
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      )
                    else
                      Text(
                        meta.subtitle,
                        style: TextStyle(
                          color: tc.heading.withValues(alpha: 0.85),
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              completed
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: tc.cardBackAccent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_rounded,
                              size: 14, color: tc.cardBackAccent),
                          const SizedBox(width: 2),
                          Text(
                            'Done',
                            style: TextStyle(
                              color: tc.cardBackAccent,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: tc.appBackgroundDeep.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Take this · ${meta.duration}',
                        style: TextStyle(
                          color: tc.appBackgroundDeep,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  static _KindMeta _meta(AssessmentKind k) {
    switch (k) {
      case AssessmentKind.riasec:
        return const _KindMeta('🧭', 'Interest profile',
            'What activities pull you in?', '5 min');
      case AssessmentKind.workValues:
        return const _KindMeta('🧱', 'Work values',
            'What kind of work life do you want?', '5 min');
      case AssessmentKind.bigFive:
        return const _KindMeta('🌱', 'Personality',
            'How you tend to think, feel and act.', '7 min');
      case AssessmentKind.strengths:
        return const _KindMeta('⭐', 'Character strengths',
            'What you naturally do best.', '10 min');
      case AssessmentKind.multipleIntelligences:
        return const _KindMeta('🧠', 'Multiple intelligences',
            'The 8 ways your mind works best.', '6 min');
      case AssessmentKind.emotionalIntelligence:
        return const _KindMeta('💗', 'Emotional intelligence',
            'How you understand and manage feelings.', '5 min');
      case AssessmentKind.grit:
        return const _KindMeta('🔥', 'Grit',
            'Perseverance and passion for long goals.', '3 min');
      case AssessmentKind.selfEfficacy:
        return const _KindMeta('💪', 'Confidence',
            'How sure you are you can handle things.', '2 min');
      case AssessmentKind.careerDecisionEfficacy:
        return const _KindMeta('🧗', 'Career readiness',
            'How ready you feel to choose a path.', '5 min');
      case AssessmentKind.decisionStyle:
        return const _KindMeta('🎯', 'Decision style',
            'How you tend to make important choices.', '5 min');
      case AssessmentKind.growthMindset:
        return const _KindMeta('🌳', 'Mindset & control',
            'Do you believe abilities grow?', '3 min');
    }
  }
}

class _KindMeta {
  const _KindMeta(this.emoji, this.title, this.subtitle, this.duration);
  final String emoji;
  final String title;
  final String subtitle;
  final String duration;
}

// ── Pinned bottom share bar ─────────────────────────────────────────────

class _ShareBar extends StatelessWidget {
  const _ShareBar({
    required this.enabled,
    required this.loading,
    required this.onShare,
  });

  final bool enabled;
  final bool loading;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    return Container(
      decoration: BoxDecoration(
        color: tc.appBackgroundDeep,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            offset: const Offset(0, -2),
            blurRadius: 10,
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              enabled
                  ? 'Save a copy or share with a mentor.'
                  : 'Take at least one quiz to enable sharing.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.90),
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 10),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: tc.appBackgroundDeep,
              disabledBackgroundColor: Colors.white.withValues(alpha: 0.12),
              disabledForegroundColor: Colors.white.withValues(alpha: 0.35),
              elevation: 0,
            ),
            onPressed: enabled ? onShare : null,
            icon: loading
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: tc.appBackgroundDeep,
                    ),
                  )
                : const Icon(Icons.ios_share_rounded, size: 18),
            label: Text(loading ? 'Preparing…' : 'Share my profile'),
          ),
        ],
      ),
    );
  }
}
