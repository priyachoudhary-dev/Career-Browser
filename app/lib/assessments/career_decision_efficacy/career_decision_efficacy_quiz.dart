import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import '../assessment_models.dart';
import 'career_decision_efficacy_items.dart';

/// Paginated quiz screen — one page per subscale (5 themed pages, 5 items
/// each). The page heading anchors the theme so the user always knows
/// which kind of confidence they're rating.
class CareerDecisionEfficacyQuiz extends StatefulWidget {
  const CareerDecisionEfficacyQuiz({super.key, required this.onComplete});

  /// Fired once every item has a response and the user taps "Finish".
  final void Function(Map<String, LikertResponse> responses) onComplete;

  @override
  State<CareerDecisionEfficacyQuiz> createState() =>
      _CareerDecisionEfficacyQuizState();
}

class _CareerDecisionEfficacyQuizState
    extends State<CareerDecisionEfficacyQuiz> {
  final PageController _pageController = PageController();
  final Map<String, LikertResponse> _responses = {};
  int _currentPage = 0;

  /// Items grouped by subscale, in canonical display order.
  late final List<List<AssessmentItem>> _pages = [
    for (final sid in CdmseSubscale.displayOrder)
      kCdmseItems.where((it) => it.scaleId == sid).toList(growable: false),
  ];

  /// Subscale id for each page, parallel to [_pages].
  late final List<String> _pageSubscales =
      List<String>.from(CdmseSubscale.displayOrder);

  bool _isPageComplete(List<AssessmentItem> page) =>
      page.every((item) => _responses.containsKey(item.id));

  bool get _isAllComplete => _responses.length == kCdmseItems.length;

  void _setResponse(AssessmentItem item, LikertResponse r) {
    setState(() => _responses[item.id] = r);
    HapticFeedback.selectionClick();
  }

  void _nextPage() {
    if (_currentPage >= _pages.length - 1) return;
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
    final progress = _responses.length / kCdmseItems.length;
    final isLastPage = _currentPage == _pages.length - 1;
    final currentPageItems = _pages[_currentPage];
    final canGoNext = _isPageComplete(currentPageItems);
    final pageMeta = kCdmseMeta[_pageSubscales[_currentPage]]!;

    return SafeArea(
      child: Column(
        children: [
          _ProgressHeader(
            answered: _responses.length,
            total: kCdmseItems.length,
            progress: progress,
            pageIndex: _currentPage,
            pageCount: _pages.length,
            meta: pageMeta,
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              physics: const ClampingScrollPhysics(),
              itemCount: _pages.length,
              onPageChanged: (i) => setState(() => _currentPage = i),
              itemBuilder: (context, pageIdx) {
                final items = _pages[pageIdx];
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                  itemCount: items.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, idx) {
                    if (idx == 0) {
                      return _ConfidencePrompt(color: tc.heading);
                    }
                    final item = items[idx - 1];
                    return _ItemCard(
                      item: item,
                      number: idx,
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
                    label: Text(isLastPage ? 'Finish' : 'Next theme'),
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

// ── Header — sticky theme + progress bar ────────────────────────────────

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.answered,
    required this.total,
    required this.progress,
    required this.pageIndex,
    required this.pageCount,
    required this.meta,
  });

  final int answered;
  final int total;
  final double progress;
  final int pageIndex;
  final int pageCount;
  final CdmseSubscaleMeta meta;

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
                'Theme ${pageIndex + 1} of $pageCount',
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
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(meta.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meta.pageTitle,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: tc.heading,
                            height: 1.1,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      meta.pageHint,
                      style: TextStyle(
                        color: tc.heading.withValues(alpha: 0.8),
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── "How confident…" framing card above each page's items ──────────────

class _ConfidencePrompt extends StatelessWidget {
  const _ConfidencePrompt({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 8, 2, 2),
      child: Text(
        'How confident are you that you could\u2026',
        style: TextStyle(
          color: color.withValues(alpha: 0.9),
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

// ── One item card ──────────────────────────────────────────────────────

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
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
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
                width: 28,
                height: 28,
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
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.text,
                  style: TextStyle(
                    color: tc.cardBackHeading,
                    fontSize: 15.5,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ConfidenceChips(
            value: response,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

// ── Confidence chip row ────────────────────────────────────────────────

/// 5-point confidence scale ("No confidence" → "Complete confidence").
/// Colour-graded from a muted error tone (no confidence) up to the
/// success tone (complete confidence), so the visual reinforces the
/// meaning of the scale.
class _ConfidenceChips extends StatelessWidget {
  const _ConfidenceChips({required this.value, required this.onChanged});

  final LikertResponse? value;
  final ValueChanged<LikertResponse> onChanged;

  static const _options = <_ConfidenceOption>[
    _ConfidenceOption(LikertResponse.stronglyDisagree, 'No\nconfidence',
        Icons.battery_0_bar_rounded, _Conf.none),
    _ConfidenceOption(LikertResponse.disagree, 'Little\nconfidence',
        Icons.battery_2_bar_rounded, _Conf.little),
    _ConfidenceOption(LikertResponse.neutral, 'Moderate\nconfidence',
        Icons.battery_4_bar_rounded, _Conf.moderate),
    _ConfidenceOption(LikertResponse.agree, 'Much\nconfidence',
        Icons.battery_6_bar_rounded, _Conf.much),
    _ConfidenceOption(LikertResponse.stronglyAgree, 'Complete\nconfidence',
        Icons.battery_full_rounded, _Conf.complete),
  ];

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Row(
      children: [
        for (final opt in _options)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: _ConfidenceButton(
                selected: value == opt.response,
                icon: opt.icon,
                label: opt.label,
                color: _colorFor(opt.level, tc),
                onTap: () => onChanged(opt.response),
              ),
            ),
          ),
      ],
    );
  }

  Color _colorFor(_Conf c, dynamic tc) {
    switch (c) {
      case _Conf.none:
        return tc.error;
      case _Conf.little:
        return Color.lerp(tc.error, tc.bodyOnPrimary, 0.45)!;
      case _Conf.moderate:
        return tc.bodyOnPrimary.withValues(alpha: 0.55);
      case _Conf.much:
        return Color.lerp(tc.success, tc.bodyOnPrimary, 0.35)!;
      case _Conf.complete:
        return tc.success;
    }
  }
}

enum _Conf { none, little, moderate, much, complete }

class _ConfidenceOption {
  const _ConfidenceOption(this.response, this.label, this.icon, this.level);
  final LikertResponse response;
  final String label;
  final IconData icon;
  final _Conf level;
}

class _ConfidenceButton extends StatelessWidget {
  const _ConfidenceButton({
    required this.selected,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final bg = selected
        ? color.withValues(alpha: 0.95)
        : tc.cardSurface.withValues(alpha: 0.65);
    final fg = selected ? tc.cardSurface : color;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? color : color.withValues(alpha: 0.35),
              width: selected ? 1.6 : 1.0,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: fg, size: 22),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w700,
                  fontSize: 9.5,
                  height: 1.15,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
