// O*NET-style Interest Profiler (RIASEC) — Flutter entry point.
//
// This is the screen the assessments landing page navigates to. It owns
// the flow (intro → quiz → success animation → result), grades the quiz,
// and persists the result through [AssessmentStorage].

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import '../assessment_models.dart';
import '../assessment_storage.dart';
import '../quiz_progress_store.dart';
import 'riasec_intro.dart';
import 'riasec_items.dart';
import 'riasec_quiz.dart';
import 'riasec_result.dart';
import 'riasec_scoring.dart';

enum _Phase { intro, quiz, celebrating, result }

class RiasecAssessmentScreen extends StatefulWidget {
  const RiasecAssessmentScreen({super.key});

  @override
  State<RiasecAssessmentScreen> createState() => _RiasecAssessmentScreenState();
}

class _RiasecAssessmentScreenState extends State<RiasecAssessmentScreen> {
  _Phase _phase = _Phase.intro;
  RiasecScores? _scores;
  bool _hasPreviousResult = false;

  @override
  void initState() {
    super.initState();
    assertRiasecBankShape();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final prev = await AssessmentStorage.instance.load(AssessmentKind.riasec);
    if (!mounted) return;
    setState(() {
      _hasPreviousResult = prev != null;
      // If they already have a result, drop them straight to it. They can
      // tap "Retake" to redo the quiz.
      if (prev != null) {
        _scores = _scoresFromJson(prev);
        _phase = _Phase.result;
      }
    });
  }

  RiasecScores _scoresFromJson(Map<String, dynamic> json) {
    final raw = (json['scores'] as Map?) ?? const {};
    final byLetter = <String, int>{
      for (final s in kRiasecScales)
        s.letter: (raw[s.letter] as num?)?.toInt() ?? 0,
    };
    final code = (json['hollandCode'] as String?) ?? '';
    if (code.length == 3) {
      return RiasecScores(byLetter: byLetter, hollandCode: code);
    }
    // Recompute from scores if the stored code is missing/corrupt.
    return scoreRiasec(_dummyResponsesFromScores(byLetter));
  }

  /// Re-derive [LikertResponse]s that would sum to the stored scores,
  /// purely so [scoreRiasec] can re-derive the Holland code. Distributes
  /// the score across the 10 items per scale.
  Map<String, LikertResponse> _dummyResponsesFromScores(Map<String, int> byLetter) {
    final out = <String, LikertResponse>{};
    for (final scale in kRiasecScales) {
      final total = byLetter[scale.letter] ?? 0;
      final items =
          kRiasecItems.where((it) => it.scaleId == scale.letter).toList();
      if (items.isEmpty) continue;
      // Each item gets the average, clamped to a valid Likert value.
      final per = (total / items.length).round().clamp(1, 5);
      for (final it in items) {
        out[it.id] = LikertResponse.fromValue(per);
      }
    }
    return out;
  }

  Future<void> _onComplete(Map<String, LikertResponse> responses) async {
    final scores = scoreRiasec(responses);
    final copy = buildSummaryCopy(scores);

    HapticFeedback.mediumImpact();
    setState(() {
      _scores = scores;
      _phase = _Phase.celebrating;
    });

    await AssessmentStorage.instance.save(AssessmentKind.riasec, {
      'kind': 'riasec',
      'completedAt': DateTime.now().toIso8601String(),
      'scores': scores.byLetter,
      'hollandCode': scores.hollandCode,
      'headline': copy.headline,
      'subtitle': copy.subtitle,
    });
    await QuizProgressStore.instance.clear(AssessmentKind.riasec);

    // Hold the celebration ~1.5s so the user feels the win before the
    // result page slides in.
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() {
      _phase = _Phase.result;
      _hasPreviousResult = true;
    });
  }

  void _startQuiz() {
    setState(() => _phase = _Phase.quiz);
  }

  void _retake() {
    setState(() {
      _scores = null;
      _phase = _Phase.intro;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _phase != _Phase.quiz,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        // If they're mid-quiz, confirm before discarding answers.
        _confirmAbandon();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Interest profile'),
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
          child: RiasecIntro(
            onStart: _startQuiz,
            hasPreviousResult: _hasPreviousResult,
          ),
        );
      case _Phase.quiz:
        return KeyedSubtree(
          key: const ValueKey('quiz'),
          child: RiasecQuiz(onComplete: _onComplete),
        );
      case _Phase.celebrating:
        return const KeyedSubtree(
          key: ValueKey('celebrate'),
          child: _Celebration(),
        );
      case _Phase.result:
        final scores = _scores;
        if (scores == null) {
          // Defensive: shouldn't happen, but if storage is mid-load show a
          // spinner instead of crashing.
          return const Center(child: CircularProgressIndicator());
        }
        return KeyedSubtree(
          key: const ValueKey('result'),
          child: RiasecResult(scores: scores, onRetake: _retake),
        );
    }
  }

  Future<void> _confirmAbandon() async {
    final shouldPop = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave the quiz?'),
        content: const Text(
          "You haven\u2019t finished yet \u2014 your answers won\u2019t be saved.",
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

/// Brief celebratory micro-animation — checkmark scales up with a soft
/// haptic. No confetti, in keeping with the spec.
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
                    'All done!',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pulling together your interest profile\u2026',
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
