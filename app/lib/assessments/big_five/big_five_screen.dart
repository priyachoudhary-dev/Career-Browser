// Entry point for the IPIP Big Five (OCEAN) assessment.
//
// This file owns the *phase machine* for the assessment — Intro → Quiz →
// Result — and the in-flight response map. The actual UI for each phase is
// delegated to:
//   • intro_view.dart   — friendly intro + start button
//   • quiz_view.dart    — one-item-at-a-time Likert chips
//   • result_view.dart  — celebratory headline + 5 bar charts + hints
//
// Scoring + item bank live in big_five_items.dart / big_five_scoring.dart.
//
// Persistence: when the user finishes, we save a single JSON blob under
// AssessmentKind.bigFive. Re-takes overwrite. Storage is local-only.

import 'dart:math';

import 'package:flutter/material.dart';

import '../assessment_models.dart';
import '../assessment_storage.dart';
import 'big_five_items.dart';
import 'big_five_scoring.dart';
import 'intro_view.dart';
import 'quiz_view.dart';
import 'result_view.dart';

/// Public entry point — kept exactly as `BigFiveAssessmentScreen` so the
/// existing landing page import keeps working.
class BigFiveAssessmentScreen extends StatefulWidget {
  const BigFiveAssessmentScreen({super.key});

  @override
  State<BigFiveAssessmentScreen> createState() =>
      _BigFiveAssessmentScreenState();
}

enum _Phase { intro, quiz, result }

class _BigFiveAssessmentScreenState extends State<BigFiveAssessmentScreen> {
  _Phase _phase = _Phase.intro;

  /// Items in the order the user sees them. Shuffled once per session with
  /// a fresh random seed so items aren't grouped by scale, but the order is
  /// stable while a single quiz is in progress (back/forward navigation
  /// reuses the same indexing).
  late List<AssessmentItem> _items;

  final Map<String, LikertResponse> _responses = {};
  int _index = 0;

  BigFiveScores? _scores;
  String? _headline;
  String? _subtitle;
  List<String>? _careerHints;

  bool get _hasPreviousResult =>
      AssessmentStorage.instance.peek(AssessmentKind.bigFive) != null;

  @override
  void initState() {
    super.initState();
    _shuffleItems();
  }

  void _shuffleItems() {
    _items = [...kBigFiveItems]
      ..shuffle(Random(DateTime.now().microsecondsSinceEpoch));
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
    final scores = scoreBigFive(_responses);
    final headline = headlineFor(scores);
    final subtitle = subtitleFor(scores);
    final hints = careerHintsFor(scores);

    final payload = <String, dynamic>{
      'kind': AssessmentKind.bigFive.storageKey,
      'completedAt': DateTime.now().toIso8601String(),
      'rawScores': scores.raw,
      'displayScores': scores.display,
      'headline': headline,
      'subtitle': subtitle,
    };
    await AssessmentStorage.instance.save(AssessmentKind.bigFive, payload);

    if (!mounted) return;
    setState(() {
      _scores = scores;
      _headline = headline;
      _subtitle = subtitle;
      _careerHints = hints;
      _phase = _Phase.result;
    });
  }

  // ── Quiz navigation handlers ─────────────────────────────────────────

  void _onAnswer(AssessmentItem item, LikertResponse response) {
    setState(() => _responses[item.id] = response);

    // Auto-advance briefly so the user sees the highlighted selection.
    // Last item stays put — they'll press "See result" themselves.
    final isLast = _index == _items.length - 1;
    if (!isLast) {
      Future.delayed(const Duration(milliseconds: 220), () {
        if (!mounted) return;
        if (_phase != _Phase.quiz) return;
        // Only advance if still on this same item.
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
        title: const Text('Personality'),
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
          child: BigFiveIntroView(
            onStart: _startQuiz,
            hasPreviousResult: _hasPreviousResult,
          ),
        );
      case _Phase.quiz:
        return KeyedSubtree(
          key: ValueKey('quiz-$_index'),
          child: BigFiveQuizView(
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
          child: BigFiveResultView(
            scores: _scores!,
            headline: _headline!,
            subtitle: _subtitle!,
            careerHints: _careerHints!,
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
