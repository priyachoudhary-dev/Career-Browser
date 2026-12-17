import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import '../assessment_models.dart';
import 'work_values_items.dart';

/// Paginated Work-Values quiz: 6 items per page, 6 pages. Item ORDER is
/// shuffled once on entry by the parent and passed in via [items], so
/// rebuilds don't reshuffle mid-quiz.
class WorkValuesQuiz extends StatefulWidget {
  const WorkValuesQuiz({
    super.key,
    required this.items,
    required this.onComplete,
  });

  /// Items in the order the user will answer them. Length should equal
  /// [kWorkValueItems.length] (36) — the quiz paginates by [_itemsPerPage].
  final List<AssessmentItem> items;

  /// Fired when every item has a response and the user taps "Finish".
  final void Function(Map<String, LikertResponse> responses) onComplete;

  @override
  State<WorkValuesQuiz> createState() => _WorkValuesQuizState();
}

class _WorkValuesQuizState extends State<WorkValuesQuiz> {
  static const int _itemsPerPage = 6;

  final PageController _pageController = PageController();
  final Map<String, LikertResponse> _responses = {};

  int _currentPage = 0;

  List<List<AssessmentItem>> get _pages {
    final out = <List<AssessmentItem>>[];
    for (var i = 0; i < widget.items.length; i += _itemsPerPage) {
      out.add(widget.items.sublist(
        i,
        (i + _itemsPerPage).clamp(0, widget.items.length),
      ));
    }
    return out;
  }

  bool _isPageComplete(List<AssessmentItem> page) =>
      page.every((item) => _responses.containsKey(item.id));

  bool get _isAllComplete => _responses.length == widget.items.length;

  void _setResponse(AssessmentItem item, LikertResponse r) {
    setState(() => _responses[item.id] = r);
    HapticFeedback.selectionClick();
  }

  void _nextPage() {
    final pages = _pages;
    if (_currentPage >= pages.length - 1) return;
    _pageController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void _prevPage() {
    if (_currentPage == 0) return;
    _pageController.previousPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final pages = _pages;
    final progress = _responses.length / widget.items.length;
    final isLastPage = _currentPage == pages.length - 1;
    final currentPageItems = pages[_currentPage];
    final canGoNext = _isPageComplete(currentPageItems);

    return SafeArea(
      child: Column(
        children: [
          _ProgressHeader(
            answered: _responses.length,
            total: widget.items.length,
            progress: progress,
            pageIndex: _currentPage,
            pageCount: pages.length,
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              physics: const ClampingScrollPhysics(),
              itemCount: pages.length,
              onPageChanged: (i) => setState(() => _currentPage = i),
              itemBuilder: (context, pageIdx) {
                final items = pages[pageIdx];
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  itemCount: items.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, idx) {
                    if (idx == 0) {
                      return _PagePrompt(
                        page: pageIdx + 1,
                        totalPages: pages.length,
                      );
                    }
                    final item = items[idx - 1];
                    final globalIdx = pageIdx * _itemsPerPage + (idx - 1);
                    return _ItemCard(
                      item: item,
                      number: globalIdx + 1,
                      response: _responses[item.id],
                      onChanged: (r) => _setResponse(item, r),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            decoration: BoxDecoration(
              color: tc.appBackgroundDeep.withValues(alpha: 0.08),
            ),
            child: Row(
              children: [
                IconButton.outlined(
                  onPressed: _currentPage == 0 ? null : _prevPage,
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: 'Previous',
                  style: IconButton.styleFrom(
                    foregroundColor: tc.heading,
                    side: BorderSide(
                      color: tc.heading.withValues(alpha: 0.45),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: !canGoNext
                        ? null
                        : (isLastPage
                            ? (_isAllComplete
                                ? () => widget.onComplete(_responses)
                                : null)
                            : _nextPage),
                    icon: Icon(
                      isLastPage
                          ? Icons.check_circle_outline_rounded
                          : Icons.arrow_forward_rounded,
                    ),
                    label: Text(isLastPage ? 'Finish' : 'Next'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Header ─────────────────────────────────────────────────────────────

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.answered,
    required this.total,
    required this.progress,
    required this.pageIndex,
    required this.pageCount,
  });

  final int answered;
  final int total;
  final double progress;
  final int pageIndex;
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Page ${pageIndex + 1} of $pageCount',
                style: TextStyle(
                  color: tc.heading.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
              Text(
                '$answered / $total',
                style: TextStyle(
                  color: tc.heading.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: tc.heading.withValues(alpha: 0.18),
              valueColor: AlwaysStoppedAnimation<Color>(tc.heading),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Page-level prompt ──────────────────────────────────────────────────

class _PagePrompt extends StatelessWidget {
  const _PagePrompt({required this.page, required this.totalPages});
  final int page;
  final int totalPages;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How important is this to you in a job?',
            style: TextStyle(
              color: tc.heading,
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'No right answers — go with your gut.',
            style: TextStyle(
              color: tc.heading.withValues(alpha: 0.78),
              fontSize: 12.5,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

// ── One question card ──────────────────────────────────────────────────

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.item,
    required this.number,
    required this.response,
    required this.onChanged,
  });

  final AssessmentItem item;
  final int number;
  final LikertResponse? response;
  final ValueChanged<LikertResponse> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: tc.cardBackBg,
        borderRadius: BorderRadius.circular(tokens.shape.radiusLarge * 0.55),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: tc.cardBackAccent.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$number',
                  style: TextStyle(
                    color: tc.cardBackAccent,
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.text,
                  style: TextStyle(
                    color: tc.cardBackHeading,
                    fontSize: 15,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ImportanceChips(
            value: response,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

// ── 5-point importance chip row ────────────────────────────────────────

/// Five compact chips: "Not important" → "Extremely important". Built to
/// fit alongside six items per page, so chips are narrow and lean on
/// short labels (full labels appear under the icon on wider screens).
class ImportanceChips extends StatelessWidget {
  const ImportanceChips({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final LikertResponse? value;
  final ValueChanged<LikertResponse> onChanged;

  static const List<_Option> _options = <_Option>[
    _Option(LikertResponse.stronglyDisagree, 0, _Tone.cool),
    _Option(LikertResponse.disagree,         1, _Tone.coolish),
    _Option(LikertResponse.neutral,          2, _Tone.neutral),
    _Option(LikertResponse.agree,            3, _Tone.warmish),
    _Option(LikertResponse.stronglyAgree,    4, _Tone.warm),
  ];

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return LayoutBuilder(builder: (context, constraints) {
      final isWide = constraints.maxWidth > 360;
      return Row(
        children: [
          for (final opt in _options)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: _Chip(
                  step: opt.labelIndex,
                  selected: value == opt.response,
                  color: _colorFor(opt.tone, tc),
                  showLabel: isWide,
                  onTap: () => onChanged(opt.response),
                ),
              ),
            ),
        ],
      );
    });
  }

  Color _colorFor(_Tone t, dynamic tc) {
    switch (t) {
      case _Tone.cool:
        return tc.bodyOnPrimary.withValues(alpha: 0.62);
      case _Tone.coolish:
        return Color.lerp(tc.bodyOnPrimary, tc.cardBackAccent, 0.30)!;
      case _Tone.neutral:
        return Color.lerp(tc.bodyOnPrimary, tc.cardBackAccent, 0.55)!;
      case _Tone.warmish:
        return Color.lerp(tc.bodyOnPrimary, tc.cardBackAccent, 0.80)!;
      case _Tone.warm:
        return tc.cardBackAccent;
    }
  }
}

enum _Tone { cool, coolish, neutral, warmish, warm }

class _Option {
  const _Option(this.response, this.labelIndex, this.tone);
  final LikertResponse response;
  final int labelIndex;
  final _Tone tone;
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.step,
    required this.selected,
    required this.color,
    required this.showLabel,
    required this.onTap,
  });

  /// Step index (0..4) into [kImportanceLabels] / [kImportanceLabelsShort].
  final int step;
  final bool selected;
  final Color color;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final bg = selected ? color : tc.cardSurface.withValues(alpha: 0.85);
    final fg = selected ? tc.cardSurface : color;

    // Dot grows with the step so the chip strip visually reads
    // "low importance → high importance" at a glance.
    final dotSize = 6.0 + step * 2.0;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(
            vertical: showLabel ? 8 : 10,
            horizontal: 4,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? color : color.withValues(alpha: 0.35),
              width: selected ? 1.6 : 1.0,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: dotSize,
                height: dotSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: fg,
                ),
              ),
              if (showLabel) ...[
                const SizedBox(height: 4),
                Text(
                  kImportanceLabelsShort[step],
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
