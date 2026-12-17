import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import 'self_efficacy_items.dart';

/// One-item-at-a-time GSE quiz. Stateless from a data perspective — the
/// parent owns the [answers] list and rebuilds when answers change.
///
/// Visuals:
///   • 10 progress dots at the top (filled-in for answered items, ringed
///     for the current item, dimmed for unanswered).
///   • Item text in a soft card.
///   • Four large Likert chips, top-to-bottom least → most agreement.
///   • Footer with "Next" / "See result" CTA.
class SelfEfficacyQuizView extends StatelessWidget {
  const SelfEfficacyQuizView({
    super.key,
    required this.answers,
    required this.currentIndex,
    required this.onAnswer,
    required this.onBack,
    required this.onNext,
    required this.onComplete,
  });

  /// Answers list, length = [kSelfEfficacyItemCount]. Each entry is the
  /// 1–4 Likert score for that item, or null if unanswered.
  final List<int?> answers;
  final int currentIndex;

  /// Called when the user taps a Likert chip with the new value (1–4).
  final void Function(int score) onAnswer;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final text = Theme.of(context).textTheme;
    final itemText = kSelfEfficacyItems[currentIndex];
    final selected = answers[currentIndex];
    final isLast = currentIndex == kSelfEfficacyItemCount - 1;

    return SafeArea(
      child: Column(
        children: [
          _ProgressHeader(
            answers: answers,
            currentIndex: currentIndex,
            onBack: currentIndex == 0 ? null : onBack,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 6),
                  Text(
                    'How true is this for you right now?',
                    style: text.titleMedium?.copyWith(
                      color: tc.heading.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                    decoration: BoxDecoration(
                      color: tc.cardSurface,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.10),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Text(
                      itemText,
                      style: text.headlineSmall?.copyWith(
                        color: tc.bodyOnPrimary,
                        height: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Expanded(
                    child: _LikertColumn(
                      selected: selected,
                      onSelect: onAnswer,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _BottomBar(
                    canAdvance: selected != null,
                    isLast: isLast,
                    onNext: onNext,
                    onComplete: onComplete,
                    onPrev: currentIndex == 0 ? null : onBack,
                  ),
                  const SizedBox(height: 6),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Top-of-screen progress: question N of 10 + 10 progress dots.
class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.answers,
    required this.currentIndex,
    required this.onBack,
  });

  final List<int?> answers;
  final int currentIndex;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 16, 14),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Previous question',
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
              ),
              Expanded(
                child: Text(
                  'Question ${currentIndex + 1} of ${answers.length}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: tc.heading,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: 10),
          _ProgressDots(answers: answers, currentIndex: currentIndex),
        ],
      ),
    );
  }
}

/// 10 evenly-spaced progress dots:
///   • answered  → filled, full opacity
///   • current   → ringed (outlined), full opacity
///   • untouched → filled, low opacity
class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.answers, required this.currentIndex});

  final List<int?> answers;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          for (var i = 0; i < answers.length; i++) ...[
            Expanded(
              child: _Dot(
                color: tc.heading,
                state: i == currentIndex
                    ? _DotState.current
                    : (answers[i] != null
                        ? _DotState.answered
                        : _DotState.untouched),
              ),
            ),
            if (i < answers.length - 1) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

enum _DotState { answered, current, untouched }

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.state});
  final Color color;
  final _DotState state;

  @override
  Widget build(BuildContext context) {
    final answered = state == _DotState.answered;
    final current = state == _DotState.current;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      height: current ? 12 : 10,
      decoration: BoxDecoration(
        color: answered || current
            ? color
            : color.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(999),
        border: current
            ? Border.all(
                color: color,
                width: 2,
              )
            : null,
        boxShadow: current
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.45),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
    );
  }
}

class _LikertColumn extends StatelessWidget {
  const _LikertColumn({required this.selected, required this.onSelect});

  /// Selected score (1–4) or null if unanswered.
  final int? selected;
  final void Function(int score) onSelect;

  static const List<_LikertSpec> _specs = [
    _LikertSpec(
      score: 1,
      label: 'Not at all true',
      icon: Icons.sentiment_very_dissatisfied_rounded,
      tone: _Tone.negative,
    ),
    _LikertSpec(
      score: 2,
      label: 'Hardly true',
      icon: Icons.sentiment_dissatisfied_rounded,
      tone: _Tone.softNegative,
    ),
    _LikertSpec(
      score: 3,
      label: 'Moderately true',
      icon: Icons.sentiment_satisfied_rounded,
      tone: _Tone.softPositive,
    ),
    _LikertSpec(
      score: 4,
      label: 'Exactly true',
      icon: Icons.sentiment_very_satisfied_rounded,
      tone: _Tone.positive,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < _specs.length; i++) {
      final spec = _specs[i];
      children.add(_LikertChip(
        spec: spec,
        selected: selected == spec.score,
        onTap: () {
          HapticFeedback.selectionClick();
          onSelect(spec.score);
        },
      ));
      if (i < _specs.length - 1) children.add(const SizedBox(height: 10));
    }
    return ListView(
      padding: EdgeInsets.zero,
      children: children,
    );
  }
}

enum _Tone { negative, softNegative, softPositive, positive }

class _LikertSpec {
  const _LikertSpec({
    required this.score,
    required this.label,
    required this.icon,
    required this.tone,
  });
  final int score;
  final String label;
  final IconData icon;
  final _Tone tone;
}

class _LikertChip extends StatelessWidget {
  const _LikertChip({
    required this.spec,
    required this.selected,
    required this.onTap,
  });

  final _LikertSpec spec;
  final bool selected;
  final VoidCallback onTap;

  Color _toneColor(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    switch (spec.tone) {
      case _Tone.negative:
        return tc.error;
      case _Tone.softNegative:
        return Color.lerp(tc.error, tc.cardSurface, 0.45) ?? tc.error;
      case _Tone.softPositive:
        return Color.lerp(tc.success, tc.cardSurface, 0.40) ?? tc.success;
      case _Tone.positive:
        return tc.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final tone = _toneColor(context);
    final bg = selected ? tone : tc.cardSurface;
    final fg = selected ? Colors.white : tc.bodyOnPrimary;
    final iconColor = selected ? Colors.white : tone;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? tone
                  : tc.bodyOnPrimary.withValues(alpha: 0.10),
              width: selected ? 2 : 1.2,
            ),
          ),
          child: Row(
            children: [
              Icon(spec.icon, color: iconColor, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  spec.label,
                  style: TextStyle(
                    color: fg,
                    fontSize: 15.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle_rounded,
                    color: Colors.white, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.canAdvance,
    required this.isLast,
    required this.onNext,
    required this.onComplete,
    required this.onPrev,
  });

  final bool canAdvance;
  final bool isLast;
  final VoidCallback onNext;
  final VoidCallback onComplete;
  final VoidCallback? onPrev;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Row(
      children: [
        if (onPrev != null) ...[
          OutlinedButton.icon(
            onPressed: onPrev,
            icon: const Icon(Icons.arrow_back_rounded),
            label: const Text('Prev'),
            style: OutlinedButton.styleFrom(
              foregroundColor: tc.heading,
              side: BorderSide(
                color: tc.heading.withValues(alpha: 0.45),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Text(
            canAdvance ? '' : 'Pick the option that fits you best',
            style: TextStyle(
              color: tc.heading.withValues(alpha: 0.75),
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        FilledButton.icon(
          onPressed: !canAdvance ? null : (isLast ? onComplete : onNext),
          icon: Icon(isLast
              ? Icons.celebration_rounded
              : Icons.arrow_forward_rounded),
          label: Text(isLast ? 'See result' : 'Next'),
        ),
      ],
    );
  }
}
