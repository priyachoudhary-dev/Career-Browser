// Entry point for the General Self-Efficacy (GSE) assessment.
//
// Owns the *phase machine* — Intro → Quiz → Result — and the in-flight
// answer list. Item bank, scoring, and the per-phase views live in
// sibling files inside this folder.
//
// Persistence: when the user completes the quiz we save a single JSON
// blob under [AssessmentKind.selfEfficacy]. Re-takes overwrite. Storage
// is local-only (see [AssessmentStorage]).

import 'package:flutter/material.dart';

import '../assessment_models.dart';
import '../assessment_storage.dart';
import 'intro_view.dart';
import 'quiz_view.dart';
import 'result_view.dart';
import 'self_efficacy_items.dart';
import 'self_efficacy_scoring.dart';

/// Public entry point referenced from `assessments_home.dart`.
class SelfEfficacyAssessmentScreen extends StatefulWidget {
  const SelfEfficacyAssessmentScreen({super.key});

  @override
  State<SelfEfficacyAssessmentScreen> createState() =>
      _SelfEfficacyAssessmentScreenState();
}

enum _Phase { intro, quiz, result }

class _SelfEfficacyAssessmentScreenState
    extends State<SelfEfficacyAssessmentScreen> {
  _Phase _phase = _Phase.intro;

  /// Answers indexed by item position (0..9). null = unanswered.
  final List<int?> _answers = List<int?>.filled(kSelfEfficacyItemCount, null);
  int _index = 0;

  SelfEfficacyResult? _result;

  bool get _hasPreviousResult =>
      AssessmentStorage.instance.peek(AssessmentKind.selfEfficacy) != null;

  // ── Phase transitions ──────────────────────────────────────────────

  void _startQuiz() {
    setState(() {
      for (var i = 0; i < _answers.length; i++) {
        _answers[i] = null;
      }
      _index = 0;
      _phase = _Phase.quiz;
    });
  }

  Future<void> _completeQuiz() async {
    // Cast safe: the bottom-bar CTA is only enabled once every answer is set.
    final answers = _answers.map((a) => a!).toList(growable: false);
    final result = scoreSelfEfficacy(answers);

    await AssessmentStorage.instance.save(AssessmentKind.selfEfficacy, {
      'kind': 'self_efficacy',
      'completedAt': DateTime.now().toIso8601String(),
      'scores': {
        'gse_raw': result.raw,
        'gse_normalised': result.normalised,
      },
      'band': result.band,
      'headline': result.headline,
      'subtitle': result.subtitle,
    });

    if (!mounted) return;
    setState(() {
      _result = result;
      _phase = _Phase.result;
    });
  }

  // ── Quiz navigation ────────────────────────────────────────────────

  void _onAnswer(int score) {
    setState(() => _answers[_index] = score);

    // Auto-advance briefly so the user sees the highlighted selection.
    // Last item stays put — they'll press "See result" themselves.
    final isLast = _index == kSelfEfficacyItemCount - 1;
    if (!isLast) {
      Future.delayed(const Duration(milliseconds: 220), () {
        if (!mounted) return;
        if (_phase != _Phase.quiz) return;
        // Only advance if this is still the active item.
        if (_index >= kSelfEfficacyItemCount - 1) return;
        setState(() => _index += 1);
      });
    }
  }

  void _goBack() {
    if (_index == 0) return;
    setState(() => _index -= 1);
  }

  void _goNext() {
    if (_index >= kSelfEfficacyItemCount - 1) return;
    setState(() => _index += 1);
  }

  // ── Build ──────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _phase != _Phase.quiz,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _confirmQuit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Confidence'),
          leading: _phase == _Phase.quiz
              ? IconButton(
                  tooltip: 'Quit quiz',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: _confirmQuit,
                )
              : null,
        ),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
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
          child: SelfEfficacyIntroView(
            onStart: _startQuiz,
            hasPreviousResult: _hasPreviousResult,
          ),
        );
      case _Phase.quiz:
        return KeyedSubtree(
          key: ValueKey('quiz-$_index'),
          child: SelfEfficacyQuizView(
            answers: _answers,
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
          child: SelfEfficacyResultView(
            result: _result!,
            onRetake: _startQuiz,
            onDone: () => Navigator.of(context).maybePop(),
          ),
        );
    }
  }

  /// Confirm before discarding mid-quiz answers. If nothing has been
  /// answered yet, just bounce back to the intro silently.
  Future<void> _confirmQuit() async {
    final answered = _answers.where((a) => a != null).length;
    if (answered == 0) {
      if (_phase == _Phase.quiz) {
        setState(() => _phase = _Phase.intro);
      }
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave the quiz?'),
        content: Text(
          "You've answered $answered of $kSelfEfficacyItemCount. "
          "Your progress won't be saved if you leave.",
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
    if (leave == true && mounted) {
      setState(() {
        for (var i = 0; i < _answers.length; i++) {
          _answers[i] = null;
        }
        _index = 0;
        _phase = _Phase.intro;
      });
    }
  }
}
