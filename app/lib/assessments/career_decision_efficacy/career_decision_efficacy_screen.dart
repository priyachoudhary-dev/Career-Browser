// Career Decision-Making Self-Efficacy (CDMSE) — Flutter entry point.
//
// Owns the phase machine (intro → quiz → celebration → result) and
// persists the completed result through [AssessmentStorage]. The actual
// UI for each phase lives in sibling files; scoring is in
// career_decision_efficacy_scoring.dart.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import '../assessment_models.dart';
import '../assessment_storage.dart';
import 'career_decision_efficacy_intro.dart';
import 'career_decision_efficacy_items.dart';
import 'career_decision_efficacy_quiz.dart';
import 'career_decision_efficacy_result.dart';
import 'career_decision_efficacy_scoring.dart';

enum _Phase { intro, quiz, celebrating, result }

class CareerDecisionEfficacyAssessmentScreen extends StatefulWidget {
  const CareerDecisionEfficacyAssessmentScreen({super.key});

  @override
  State<CareerDecisionEfficacyAssessmentScreen> createState() =>
      _CareerDecisionEfficacyAssessmentScreenState();
}

class _CareerDecisionEfficacyAssessmentScreenState
    extends State<CareerDecisionEfficacyAssessmentScreen> {
  _Phase _phase = _Phase.intro;
  CdmseScores? _scores;
  bool _hasPreviousResult = false;

  @override
  void initState() {
    super.initState();
    assertCdmseBankShape();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final prev = await AssessmentStorage.instance
        .load(AssessmentKind.careerDecisionEfficacy);
    if (!mounted) return;
    setState(() {
      _hasPreviousResult = prev != null;
      if (prev != null) {
        _scores = _scoresFromJson(prev);
        _phase = _Phase.result;
      }
    });
  }

  /// Rehydrate scores from a saved payload. Defensive — if a key is
  /// missing or malformed, falls back to 0 for that subscale and
  /// recomputes derived fields.
  CdmseScores _scoresFromJson(Map<String, dynamic> json) {
    final raw = (json['scores'] as Map?) ?? const {};
    final bySubscale = <String, int>{
      for (final sid in CdmseSubscale.displayOrder)
        sid: (raw[sid] as num?)?.toInt() ?? 0,
    };
    final total = (raw['total'] as num?)?.toInt() ??
        (bySubscale.values.fold<int>(0, (a, b) => a + b) /
                bySubscale.length)
            .round();
    final band = (json['band'] as String?) ?? bandFor(total);

    // Re-derive strongest / growth-area from the stored bySubscale rather
    // than trusting the snapshot, so the result page stays consistent if
    // the schema evolves.
    final orderIdx = {
      for (var i = 0; i < CdmseSubscale.displayOrder.length; i++)
        CdmseSubscale.displayOrder[i]: i,
    };
    final entries = bySubscale.entries.toList()
      ..sort((a, b) {
        final cmp = b.value.compareTo(a.value);
        if (cmp != 0) return cmp;
        return orderIdx[a.key]!.compareTo(orderIdx[b.key]!);
      });

    return CdmseScores(
      bySubscale: bySubscale,
      total: total,
      band: band,
      strongest: (json['strongest'] as String?) ?? entries.first.key,
      growthArea: (json['growth_area'] as String?) ?? entries.last.key,
    );
  }

  Future<void> _onComplete(Map<String, LikertResponse> responses) async {
    final scores = scoreCdmse(responses);
    final copy = buildCdmseSummaryCopy(scores);

    HapticFeedback.mediumImpact();
    setState(() {
      _scores = scores;
      _phase = _Phase.celebrating;
    });

    await AssessmentStorage.instance.save(
      AssessmentKind.careerDecisionEfficacy,
      {
        'kind': AssessmentKind.careerDecisionEfficacy.storageKey,
        'completedAt': DateTime.now().toIso8601String(),
        'scores': {
          'total': scores.total,
          for (final sid in CdmseSubscale.displayOrder)
            sid: scores[sid],
        },
        'band': scores.band,
        'strongest': scores.strongest,
        'growth_area': scores.growthArea,
        'headline': copy.headline,
        'subtitle': copy.subtitle,
      },
    );

    // Hold the celebration ~1.2s as required by the spec, then slide
    // straight to the result.
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() {
      _phase = _Phase.result;
      _hasPreviousResult = true;
    });
  }

  void _startQuiz() {
    setState(() {
      _scores = null;
      _phase = _Phase.quiz;
    });
  }

  void _retake() {
    setState(() {
      _scores = null;
      _phase = _Phase.intro;
    });
  }

  void _saveAndContinue() {
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _phase != _Phase.quiz,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _confirmAbandon();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Career readiness'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(anim),
              child: child,
            ),
          ),
          child: _buildPhase(),
        ),
      ),
    );
  }

  Widget _buildPhase() {
    switch (_phase) {
      case _Phase.intro:
        return KeyedSubtree(
          key: const ValueKey('intro'),
          child: CareerDecisionEfficacyIntro(
            onStart: _startQuiz,
            hasPreviousResult: _hasPreviousResult,
          ),
        );
      case _Phase.quiz:
        return KeyedSubtree(
          key: const ValueKey('quiz'),
          child: CareerDecisionEfficacyQuiz(onComplete: _onComplete),
        );
      case _Phase.celebrating:
        return const KeyedSubtree(
          key: ValueKey('celebrate'),
          child: _Celebration(),
        );
      case _Phase.result:
        final scores = _scores;
        if (scores == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return KeyedSubtree(
          key: const ValueKey('result'),
          child: CareerDecisionEfficacyResult(
            scores: scores,
            onSaveAndContinue: _saveAndContinue,
            onRetake: _retake,
          ),
        );
    }
  }

  Future<void> _confirmAbandon() async {
    final shouldPop = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave the quiz?'),
        content: const Text(
          "You haven\u2019t finished yet \u2014 your answers won\u2019t be "
          'saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (shouldPop == true && mounted) {
      Navigator.of(context).pop();
    }
  }
}

// ── Completion celebration ─────────────────────────────────────────────

/// Brief celebratory animation — a ring scales in, a check pops, then a
/// supportive caption fades up. Held ~1.2s by the parent.
class _Celebration extends StatefulWidget {
  const _Celebration();

  @override
  State<_Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<_Celebration>
    with TickerProviderStateMixin {
  late final AnimationController _ringController;
  late final AnimationController _checkController;
  late final Animation<double> _ringScale;
  late final Animation<double> _checkScale;
  late final Animation<double> _textFade;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _ringScale = CurvedAnimation(
      parent: _ringController,
      curve: Curves.elasticOut,
    );
    _checkScale = CurvedAnimation(
      parent: _checkController,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOutBack),
    );
    _textFade = CurvedAnimation(
      parent: _checkController,
      curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      _ringController.forward();
      await Future<void>.delayed(const Duration(milliseconds: 200));
      if (!mounted) return;
      _checkController.forward();
    });
  }

  @override
  void dispose() {
    _ringController.dispose();
    _checkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(
            scale: _ringScale,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: tc.cardBackBg,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: ScaleTransition(
                scale: _checkScale,
                child: Icon(
                  Icons.check_rounded,
                  color: tc.success,
                  size: 72,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          FadeTransition(
            opacity: _textFade,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  Text(
                    'Nicely done.',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pulling together your career-confidence profile\u2026',
                    style: TextStyle(
                      color: tc.heading.withValues(alpha: 0.85),
                      fontSize: 14.5,
                      height: 1.45,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
