import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import '../assessment_models.dart';

/// One-item-at-a-time Likert quiz for the Grit-S adaptation.
///
/// Visual rhythm is tuned to feel snappier than the Big-Five quiz (since
/// the scale is short — only 12 items): chips are slightly larger, the
/// progress indicator is a thin dot row instead of a bar, and selecting
/// an option triggers a quick slide-in of the next question.
class GritQuizView extends StatelessWidget {
  const GritQuizView({
    super.key,
    required this.items,
    required this.responses,
    required this.currentIndex,
    required this.onAnswer,
    required this.onBack,
    required this.onNext,
    required this.onComplete,
  });

  final List<AssessmentItem> items;
  final Map<String, LikertResponse> responses;
  final int currentIndex;

  /// Fired when the user taps a Likert chip. Parent auto-advances after a
  /// brief highlight delay (see grit_screen.dart).
  final void Function(AssessmentItem item, LikertResponse response) onAnswer;

  /// Back chevron. Disabled at index 0.
  final VoidCallback onBack;

  /// "Next" — only enabled once the current item is answered and we're
  /// not on the last one.
  final VoidCallback onNext;

  /// "See your grit" — only enabled on the last item once answered.
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final text = Theme.of(context).textTheme;
    final item = items[currentIndex];
    final selected = responses[item.id];
    final isLast = currentIndex == items.length - 1;

    return SafeArea(
      child: Column(
        children: [
          _ProgressHeader(
            current: currentIndex + 1,
            total: items.length,
            onBack: currentIndex == 0 ? null : onBack,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    'How much does this sound like you?',
                    style: text.titleMedium?.copyWith(
                      color: tc.heading.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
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
                      item.text,
                      style: text.headlineSmall?.copyWith(
                        color: tc.bodyOnPrimary,
                        height: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: _LikertColumn(
                      selected: selected,
                      onSelect: (r) => onAnswer(item, r),
                    ),
                  ),
                  const SizedBox(height: 6),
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

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.current,
    required this.total,
    required this.onBack,
  });

  final int current;
  final int total;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 16, 10),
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
                  'Question $current of $total',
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
          const SizedBox(height: 6),
          _DotsRow(current: current, total: total),
        ],
      ),
    );
  }
}

/// Horizontal row of small dots — one per item — with the current and
/// already-answered items filled in. Cheaper visually than a progress bar
/// for a short 12-question quiz.
class _DotsRow extends StatelessWidget {
  const _DotsRow({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          for (var i = 0; i < total; i++) ...[
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                height: 6,
                decoration: BoxDecoration(
                  color: i < current
                      ? tc.heading
                      : tc.heading.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            if (i < total - 1) const SizedBox(width: 4),
          ],
        ],
      ),
    );
  }
}

class _LikertColumn extends StatelessWidget {
  const _LikertColumn({required this.selected, required this.onSelect});

  final LikertResponse? selected;
  final void Function(LikertResponse) onSelect;

  // Labels match the assessment spec exactly.
  static const List<_LikertSpec> _specs = [
    _LikertSpec(
      response: LikertResponse.stronglyDisagree,
      label: 'Not like me at all',
      icon: Icons.sentiment_very_dissatisfied_rounded,
      tone: _Tone.negative,
    ),
    _LikertSpec(
      response: LikertResponse.disagree,
      label: 'Mostly not like me',
      icon: Icons.sentiment_dissatisfied_rounded,
      tone: _Tone.softNegative,
    ),
    _LikertSpec(
      response: LikertResponse.neutral,
      label: 'Somewhat like me',
      icon: Icons.sentiment_neutral_rounded,
      tone: _Tone.neutral,
    ),
    _LikertSpec(
      response: LikertResponse.agree,
      label: 'Mostly like me',
      icon: Icons.sentiment_satisfied_rounded,
      tone: _Tone.softPositive,
    ),
    _LikertSpec(
      response: LikertResponse.stronglyAgree,
      label: 'Very much like me',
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
        selected: selected == spec.response,
        onTap: () {
          HapticFeedback.selectionClick();
          onSelect(spec.response);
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

enum _Tone { negative, softNegative, neutral, softPositive, positive }

class _LikertSpec {
  const _LikertSpec({
    required this.response,
    required this.label,
    required this.icon,
    required this.tone,
  });
  final LikertResponse response;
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
      case _Tone.neutral:
        return tc.bodyOnPrimary.withValues(alpha: 0.55);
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
    final fg = selected ? tc.cardSurface : tc.bodyOnPrimary;
    final iconColor = selected ? tc.cardSurface : tone;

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
                Icon(Icons.check_circle_rounded,
                    color: tc.cardSurface, size: 22),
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
          label: Text(isLast ? 'See your grit' : 'Next'),
        ),
      ],
    );
  }
}
