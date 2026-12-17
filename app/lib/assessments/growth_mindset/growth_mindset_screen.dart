// Entry point for the combined Growth Mindset (Dweck) + Locus of Control
// (Rotter) short scale.
//
// This file owns the *phase machine* — Intro → Quiz → Result — and the
// in-flight response map. The actual UI for each phase is delegated to:
//   • growth_mindset_intro.dart   — friendly intro + start button
//   • growth_mindset_quiz.dart    — one-item-at-a-time Likert chips
//   • growth_mindset_result.dart  — quadrant chart + bars + interpretation
//
// Items + scoring live in growth_mindset_items.dart and
// growth_mindset_scoring.dart.
//
// Persistence: when the user finishes, we save a single JSON blob under
// AssessmentKind.growthMindset. Re-takes overwrite. Storage is local-only.

import 'dart:math';

import 'package:flutter/material.dart';

import '../assessment_models.dart';
import '../assessment_storage.dart';
import 'growth_mindset_intro.dart';
import 'growth_mindset_items.dart';
import 'growth_mindset_quiz.dart';
import 'growth_mindset_result.dart';
import 'growth_mindset_scoring.dart';

/// Public entry point — kept exactly as `GrowthMindsetAssessmentScreen` so
/// the existing landing page import keeps working.
class GrowthMindsetAssessmentScreen extends StatefulWidget {
  const GrowthMindsetAssessmentScreen({super.key});

  @override
  State<GrowthMindsetAssessmentScreen> createState() =>
      _GrowthMindsetAssessmentScreenState();
}

enum _Phase { intro, quiz, result }

class _GrowthMindsetAssessmentScreenState
    extends State<GrowthMindsetAssessmentScreen> {
  /// Deterministic shuffle seed. Picked once so the spec's "items shuffled
  /// across the two subscales (deterministic shuffle, not all mindset
  /// together)" holds for every user — but G + L items still interleave.
  static const int _shuffleSeed = 0x6D69; // 'mi' — combined Mindset/Internal.

  _Phase _phase = _Phase.intro;

  /// Items in the order the user sees them. Shuffled with a fixed seed so
  /// growth and locus items interleave deterministically.
  late List<AssessmentItem> _items;

  final Map<String, LikertResponse> _responses = {};
  int _index = 0;

  GrowthMindsetScores? _scores;

  bool get _hasPreviousResult =>
      AssessmentStorage.instance.peek(AssessmentKind.growthMindset) != null;

  @override
  void initState() {
    super.initState();
    _shuffleItems();
  }

  void _shuffleItems() {
    _items = [...kGrowthMindsetItems]..shuffle(Random(_shuffleSeed));
  }

  // ── Phase transitions ────────────────────────────────────────────────

  void _startQuiz() {
    setState(() {
      _responses.clear();
      _index = 0;
      _shuffleItems();
      _phase = _Phase.quiz;
    });
  }

  Future<void> _completeQuiz() async {
    final scores = scoreGrowthMindset(_responses);
    final quadrant = scores.quadrant;

    final payload = <String, dynamic>{
      'kind': AssessmentKind.growthMindset.storageKey,
      'completedAt': DateTime.now().toIso8601String(),
      'scores': {
        'growth': scores.growth,
        'internal': scores.internal,
      },
      'quadrant': quadrant.label,
      'headline': quadrant.headline,
      'subtitle': quadrant.subtitle,
    };
    await AssessmentStorage.instance
        .save(AssessmentKind.growthMindset, payload);

    if (!mounted) return;
    setState(() {
      _scores = scores;
      _phase = _Phase.result;
    });
  }

  // ── Quiz navigation handlers ─────────────────────────────────────────

  void _onAnswer(AssessmentItem item, LikertResponse response) {
    setState(() => _responses[item.id] = response);

    final isLast = _index == _items.length - 1;
    if (!isLast) {
      Future.delayed(const Duration(milliseconds: 220), () {
        if (!mounted) return;
        if (_phase != _Phase.quiz) return;
        if (_items[_index].id != item.id) return;
        setState(() => _index = (_index + 1).clamp(0, _items.length - 1));
      });
    }
  }

  void _goBack() {
    if (_index == 0) return;
    setState(() => _index -= 1);
  }

  void _goNext() {
    if (_index >= _items.length - 1) return;
    setState(() => _index += 1);
  }

  // ── Build ────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mindset & control'),
        leading: _phase == _Phase.quiz
            ? IconButton(
                tooltip: 'Quit quiz',
                icon: const Icon(Icons.close_rounded),
                onPressed: _confirmQuit,
              )
            : null,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: _buildPhase(),
      ),
    );
  }

  Widget _buildPhase() {
    switch (_phase) {
      case _Phase.intro:
        return KeyedSubtree(
          key: const ValueKey('intro'),
          child: GrowthMindsetIntroView(
            onStart: _startQuiz,
            hasPreviousResult: _hasPreviousResult,
          ),
        );
      case _Phase.quiz:
        return KeyedSubtree(
          key: ValueKey('quiz-$_index'),
          child: GrowthMindsetQuizView(
            items: _items,
            responses: _responses,
            currentIndex: _index,
            onAnswer: _onAnswer,
            onBack: _goBack,
            onNext: _goNext,
            onComplete: _completeQuiz,
          ),
        );
      case _Phase.result:
        return KeyedSubtree(
          key: const ValueKey('result'),
          child: GrowthMindsetResultView(
            scores: _scores!,
            onRetake: _startQuiz,
            onDone: () => Navigator.of(context).maybePop(),
          ),
        );
    }
  }

  Future<void> _confirmQuit() async {
    final answered = _responses.length;
    if (answered == 0) {
      setState(() => _phase = _Phase.intro);
      return;
    }
    final keep = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave the quiz?'),
        content: Text(
          "You've answered $answered of ${_items.length}. Your progress "
          "won't be saved if you leave.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep going'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (keep == true && mounted) {
      setState(() {
        _responses.clear();
        _index = 0;
        _phase = _Phase.intro;
      });
    }
  }
}
