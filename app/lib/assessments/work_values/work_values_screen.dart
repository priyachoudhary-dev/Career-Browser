// Work Values / Career Drivers — Flutter entry point.
//
// Owns the phase machine (intro → paginated quiz → celebration → result),
// scores the quiz, and persists the result through [AssessmentStorage].
//
// Items are shuffled once on entry (deterministic per session, not on
// every rebuild) so users don't get the same value's items lumped
// together but they also don't see the order shift while paginating.

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import '../assessment_models.dart';
import '../assessment_storage.dart';
import 'work_values_intro.dart';
import 'work_values_items.dart';
import 'work_values_quiz.dart';
import 'work_values_result.dart';
import 'work_values_scoring.dart';

enum _Phase { intro, quiz, celebrating, result }

class WorkValuesAssessmentScreen extends StatefulWidget {
  const WorkValuesAssessmentScreen({super.key});

  @override
  State<WorkValuesAssessmentScreen> createState() =>
      _WorkValuesAssessmentScreenState();
}

class _WorkValuesAssessmentScreenState
    extends State<WorkValuesAssessmentScreen> {
  _Phase _phase = _Phase.intro;

  /// Items in the order the user will answer. Shuffled once per quiz
  /// session — kept stable across rebuilds and paginated navigation.
  late List<AssessmentItem> _orderedItems;

  WorkValueScores? _scores;
  String? _headline;
  String? _subtitle;
  bool _hasPreviousResult = false;

  @override
  void initState() {
    super.initState();
    assertWorkValueBankShape();
    _orderedItems = _freshShuffledItems();
    _bootstrap();
  }

  List<AssessmentItem> _freshShuffledItems() {
    final list = [...kWorkValueItems];
    list.shuffle(Random(DateTime.now().microsecondsSinceEpoch));
    return list;
  }

  Future<void> _bootstrap() async {
    final prev =
        await AssessmentStorage.instance.load(AssessmentKind.workValues);
    if (!mounted) return;
    if (prev == null) return;
    final scores = _scoresFromJson(prev);
    final headline = (prev['headline'] as String?) ??
        buildWorkValueSummary(scores).headline;
    final subtitle = (prev['subtitle'] as String?) ??
        buildWorkValueSummary(scores).subtitle;
    setState(() {
      _hasPreviousResult = true;
      _scores = scores;
      _headline = headline;
      _subtitle = subtitle;
      _phase = _Phase.result;
    });
  }

  /// Rebuild a [WorkValueScores] from the stored 0–100 score map. We
  /// don't need to round-trip the raw Likert responses — the bar chart
  /// and ranking only need the per-scale 0–100 numbers.
  WorkValueScores _scoresFromJson(Map<String, dynamic> json) {
    final raw = (json['scores'] as Map?) ?? const {};
    final byId = <String, int>{};
    for (final s in kWorkValueScales) {
      final v = raw[s.storageKey];
      byId[s.id] = (v is num) ? v.toInt().clamp(0, 100) : 0;
    }
    final canonicalOrder = {
      for (var i = 0; i < kWorkValueScales.length; i++) kWorkValueScales[i].id: i,
    };
    final ranked = byId.keys.toList()
      ..sort((a, b) {
        final cmp = (byId[b] ?? 0).compareTo(byId[a] ?? 0);
        if (cmp != 0) return cmp;
        return canonicalOrder[a]!.compareTo(canonicalOrder[b]!);
      });
    return WorkValueScores(byId: byId, ranked: ranked);
  }

  void _startQuiz() {
    setState(() {
      _orderedItems = _freshShuffledItems();
      _phase = _Phase.quiz;
    });
  }

  Future<void> _onComplete(Map<String, LikertResponse> responses) async {
    final scores = scoreWorkValues(responses);
    final summary = buildWorkValueSummary(scores);

    HapticFeedback.mediumImpact();
    setState(() {
      _scores = scores;
      _headline = summary.headline;
      _subtitle = summary.subtitle;
      _phase = _Phase.celebrating;
    });

    await AssessmentStorage.instance.save(AssessmentKind.workValues, {
      'kind': AssessmentKind.workValues.storageKey,
      'completedAt': DateTime.now().toIso8601String(),
      'scores': scores.toStorageScores(),
      'top3': scores.top3
          .map((id) => workValueOf(id).storageKey)
          .toList(),
      'headline': summary.headline,
      'subtitle': summary.subtitle,
    });

    // Hold celebration ~1.2s before sliding to result.
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() {
      _phase = _Phase.result;
      _hasPreviousResult = true;
    });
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
          title: const Text('Work values'),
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
          child: WorkValuesIntro(
            onStart: _startQuiz,
            hasPreviousResult: _hasPreviousResult,
          ),
        );
      case _Phase.quiz:
        return KeyedSubtree(
          key: const ValueKey('quiz'),
          child: WorkValuesQuiz(
            items: _orderedItems,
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
        if (scores == null || _headline == null || _subtitle == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return KeyedSubtree(
          key: const ValueKey('result'),
          child: WorkValuesResult(
            scores: scores,
            headline: _headline!,
            subtitle: _subtitle!,
            onRetake: _startQuiz,
            onDone: () => Navigator.of(context).maybePop(),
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

/// Brief celebratory micro-animation — ring pops in, checkmark scales,
/// short caption fades. Matches the RIASEC / Big-Five vibe.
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
      duration: const Duration(milliseconds: 520),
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
                    'Sorting out what really drives you\u2026',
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
