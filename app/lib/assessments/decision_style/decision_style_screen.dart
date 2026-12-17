// Entry point for the Scott & Bruce General Decision-Making Style (GDMS)
// assessment.
//
// Reference:
//   Scott, S. G., & Bruce, R. A. (1995). "Decision-making style: The
//   development and assessment of a new measure." Educational and
//   Psychological Measurement, 55, 818–831.
//
// Items in this app are original teen-friendly rewrites that load onto
// the same five subscales (rational, intuitive, dependent, avoidant,
// spontaneous). All five styles co-exist in everyone — this assessment
// finds the user's blend rather than crowning a winner.

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import '../assessment_models.dart';
import '../assessment_storage.dart';
import 'decision_style_intro.dart';
import 'decision_style_items.dart';
import 'decision_style_quiz.dart';
import 'decision_style_result.dart';
import 'decision_style_scoring.dart';

enum _Phase { intro, quiz, celebrating, result }

class DecisionStyleAssessmentScreen extends StatefulWidget {
  const DecisionStyleAssessmentScreen({super.key});

  @override
  State<DecisionStyleAssessmentScreen> createState() =>
      _DecisionStyleAssessmentScreenState();
}

class _DecisionStyleAssessmentScreenState
    extends State<DecisionStyleAssessmentScreen> {
  _Phase _phase = _Phase.intro;
  DecisionStyleScores? _scores;
  String? _headline;
  String? _subtitle;
  bool _hasPreviousResult = false;

  /// Items in the order shown to the user. Shuffled once when a quiz
  /// session begins so the five styles aren't grouped within a page.
  /// Stable for the lifetime of that quiz session — back/forward through
  /// the pages always shows the same order.
  late List<AssessmentItem> _items;

  @override
  void initState() {
    super.initState();
    _shuffleItems();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final prev = await AssessmentStorage.instance
        .load(AssessmentKind.decisionStyle);
    if (!mounted) return;
    setState(() {
      _hasPreviousResult = prev != null;
      if (prev != null) {
        final scores = _scoresFromJson(prev);
        if (scores != null) {
          _scores = scores;
          _headline = (prev['headline'] as String?) ??
              buildSummaryCopy(scores).headline;
          _subtitle = (prev['subtitle'] as String?) ??
              buildSummaryCopy(scores).subtitle;
          _phase = _Phase.result;
        }
      }
    });
  }

  /// Best-effort rehydration of a stored result. Returns null if the
  /// payload is corrupt — the user lands on the intro and can retake.
  DecisionStyleScores? _scoresFromJson(Map<String, dynamic> json) {
    final raw = (json['scores'] as Map?) ?? const {};
    final scores = <String, int>{};
    for (final s in DecisionStyle.values) {
      final v = raw[s.id];
      if (v is num) {
        scores[s.id] = v.toInt().clamp(0, 100);
      } else {
        return null;
      }
    }

    // Recompute top2 + notablyLow from the stored scores so this code
    // path stays in sync with `scoreDecisionStyle`.
    final order = {
      for (var i = 0; i < kDecisionStyleDisplayOrder.length; i++)
        kDecisionStyleDisplayOrder[i]: i,
    };
    final ranked = [...DecisionStyle.values]
      ..sort((a, b) {
        final cmp = scores[b.id]!.compareTo(scores[a.id]!);
        if (cmp != 0) return cmp;
        return order[a]!.compareTo(order[b]!);
      });
    final top2 = ranked.take(2).toList();
    final lowest = ranked.last;
    final mean =
        scores.values.fold<int>(0, (a, b) => a + b) / scores.length;
    final notablyLow = (mean - scores[lowest.id]!) > 20 ? lowest : null;

    return DecisionStyleScores(
      scores: scores,
      top2: top2,
      notablyLow: notablyLow,
    );
  }

  void _shuffleItems() {
    // One fresh shuffle per quiz session. Seed is captured when the
    // session begins so back/forward navigation stays deterministic.
    final seed = DateTime.now().microsecondsSinceEpoch;
    _items = [...kDecisionStyleItems]..shuffle(Random(seed));
  }

  Future<void> _onComplete(Map<String, LikertResponse> responses) async {
    final scores = scoreDecisionStyle(responses);
    final copy = buildSummaryCopy(scores);

    HapticFeedback.mediumImpact();
    setState(() {
      _scores = scores;
      _headline = copy.headline;
      _subtitle = copy.subtitle;
      _phase = _Phase.celebrating;
    });

    await AssessmentStorage.instance.save(AssessmentKind.decisionStyle, {
      'kind': 'decision_style',
      'completedAt': DateTime.now().toIso8601String(),
      'scores': scores.scores,
      'top2': scores.top2.map((s) => s.id).toList(),
      'headline': copy.headline,
      'subtitle': copy.subtitle,
    });

    // Hold the celebration ~1.2s so the user feels the win.
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() {
      _phase = _Phase.result;
      _hasPreviousResult = true;
    });
  }

  void _startQuiz() {
    setState(() {
      _shuffleItems();
      _phase = _Phase.quiz;
    });
  }

  void _retake() {
    setState(() {
      _scores = null;
      _phase = _Phase.intro;
    });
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
          title: const Text('Decision style'),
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
          child: DecisionStyleIntro(
            onStart: _startQuiz,
            hasPreviousResult: _hasPreviousResult,
          ),
        );
      case _Phase.quiz:
        return KeyedSubtree(
          key: const ValueKey('quiz'),
          child: DecisionStyleQuiz(
            items: _items,
            onComplete: _onComplete,
          ),
        );
      case _Phase.celebrating:
        return const KeyedSubtree(
          key: ValueKey('celebrate'),
          child: _Celebration(),
        );
      case _Phase.result:
        final scores = _scores;
        final headline = _headline;
        final subtitle = _subtitle;
        if (scores == null || headline == null || subtitle == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return KeyedSubtree(
          key: const ValueKey('result'),
          child: DecisionStyleResult(
            scores: scores,
            headline: headline,
            subtitle: subtitle,
            onDone: () => Navigator.of(context).maybePop(),
            onRetake: _retake,
          ),
        );
    }
  }
}

// ── Completion celebration ─────────────────────────────────────────────

/// Brief, low-key celebratory animation — checkmark scales in with a soft
/// haptic before the result page slides up.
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
      duration: const Duration(milliseconds: 600),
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
      await Future<void>.delayed(const Duration(milliseconds: 180));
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
                    'Pulling together your decision-style blend\u2026',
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
