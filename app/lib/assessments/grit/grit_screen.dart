// Entry point for the Short Grit Scale (Grit-S) assessment.
//
// This file owns the *phase machine* for the assessment — Intro → Quiz →
// Result — and the in-flight response map. The actual UI for each phase is
// delegated to:
//   • grit_intro.dart   — friendly intro + start button
//   • grit_quiz.dart    — one-item-at-a-time Likert chips
//   • grit_result.dart  — ring + sub-bars + tailored tips
//
// Scoring + item bank live in grit_items.dart / grit_scoring.dart.
//
// Persistence: when the user finishes, we save a single JSON blob under
// AssessmentKind.grit. Re-takes overwrite. Storage is local-only.

import 'dart:math';

import 'package:flutter/material.dart';

import '../assessment_models.dart';
import '../assessment_storage.dart';
import 'grit_intro.dart';
import 'grit_items.dart';
import 'grit_quiz.dart';
import 'grit_result.dart';
import 'grit_scoring.dart';

/// Public entry point — kept exactly as `GritAssessmentScreen` so the
/// assessments_home.dart import keeps working untouched.
class GritAssessmentScreen extends StatefulWidget {
  const GritAssessmentScreen({super.key});

  @override
  State<GritAssessmentScreen> createState() => _GritAssessmentScreenState();
}

enum _Phase { intro, quiz, result }

class _GritAssessmentScreenState extends State<GritAssessmentScreen> {
  _Phase _phase = _Phase.intro;

  /// Items in the order the user sees them. Shuffled once per session so
  /// items aren't grouped by subscale, but stable while a single quiz is in
  /// progress so back/forward navigation stays consistent.
  late List<AssessmentItem> _items;

  final Map<String, LikertResponse> _responses = {};
  int _index = 0;

  GritScores? _scores;
  String? _headline;
  String? _quartile;
  String? _subtitle;
  List<String>? _tips;

  bool get _hasPreviousResult =>
      AssessmentStorage.instance.peek(AssessmentKind.grit) != null;

  @override
  void initState() {
    super.initState();
    _shuffleItems();
  }

  void _shuffleItems() {
    _items = [...kGritItems]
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
    final scores = scoreGrit(_responses);
    final quartile = quartileFor(scores.total);
    final headline = headlineFor(scores);
    final subtitle = subtitleFor(scores);
    final tips = tipsFor(scores);

    final payload = <String, dynamic>{
      'kind': AssessmentKind.grit.storageKey,
      'completedAt': DateTime.now().toIso8601String(),
      'scores': scores.toMap(),
      'quartile': quartile,
      'headline': headline,
      'subtitle': subtitle,
    };
    await AssessmentStorage.instance.save(AssessmentKind.grit, payload);

    if (!mounted) return;
    setState(() {
      _scores = scores;
      _quartile = quartile;
      _headline = headline;
      _subtitle = subtitle;
      _tips = tips;
      _phase = _Phase.result;
    });
  }

  // ── Quiz navigation handlers ─────────────────────────────────────────

  void _onAnswer(AssessmentItem item, LikertResponse response) {
    setState(() => _responses[item.id] = response);

    // Auto-advance briefly so the user sees the highlighted selection.
    // Snappier than the Big-Five quiz since the scale is short.
    final isLast = _index == _items.length - 1;
    if (!isLast) {
      Future.delayed(const Duration(milliseconds: 180), () {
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
        title: const Text('Grit'),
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
        transitionBuilder: (child, animation) {
          final offset = Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: offset, child: child),
          );
        },
        child: _buildPhase(),
      ),
    );
  }

  Widget _buildPhase() {
    switch (_phase) {
      case _Phase.intro:
        return KeyedSubtree(
          key: const ValueKey('intro'),
          child: GritIntroView(
            onStart: _startQuiz,
            hasPreviousResult: _hasPreviousResult,
          ),
        );
      case _Phase.quiz:
        return KeyedSubtree(
          key: ValueKey('quiz-$_index'),
          child: GritQuizView(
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
          child: GritResultView(
            scores: _scores!,
            headline: _headline!,
            quartile: _quartile!,
            subtitle: _subtitle!,
            tips: _tips!,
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
