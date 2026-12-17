import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import '../assessment_models.dart';
import '../quiz_progress_store.dart';
import 'riasec_items.dart';

/// Paginated quiz screen. Five items per page so the user gets the
/// satisfying click-click-click of clearing a screen without one-question-
/// at-a-time fatigue across 60 items.
class RiasecQuiz extends StatefulWidget {
  const RiasecQuiz({super.key, required this.onComplete});

  /// Fired once every item has a response and the user taps "Finish".
  final void Function(Map<String, LikertResponse> responses) onComplete;

  @override
  State<RiasecQuiz> createState() => _RiasecQuizState();
}

class _RiasecQuizState extends State<RiasecQuiz> {
  static const int _itemsPerPage = 5;

  final PageController _pageController = PageController();
  final Map<String, LikertResponse> _responses = {};

  int _currentPage = 0;

  List<List<AssessmentItem>> get _pages {
    final out = <List<AssessmentItem>>[];
    for (var i = 0; i < kRiasecItems.length; i += _itemsPerPage) {
      out.add(kRiasecItems.sublist(
        i,
        (i + _itemsPerPage).clamp(0, kRiasecItems.length),
      ));
    }
    return out;
  }

  bool _isPageComplete(List<AssessmentItem> page) =>
      page.every((item) => _responses.containsKey(item.id));

  bool get _isAllComplete => _responses.length == kRiasecItems.length;

  void _setResponse(AssessmentItem item, LikertResponse r) {
    setState(() => _responses[item.id] = r);
    HapticFeedback.selectionClick();
    _persistProgress();
  }

  void _persistProgress() {
    QuizProgressStore.instance.save(
      AssessmentKind.riasec,
      currentIndex: _currentPage,
      answers: _responses.entries
          .map<dynamic>((e) => <dynamic>[e.key, e.value.value])
          .toList(),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _hydrateResume());
  }

  Future<void> _hydrateResume() async {
    await QuizProgressStore.instance.warmUp();
    final progress = QuizProgressStore.instance.read(AssessmentKind.riasec);
    if (progress == null || !mounted) return;
    final pages = _pages;
    final maxPage = pages.isEmpty ? 0 : pages.length - 1;
    final restoredPage = progress.currentIndex.clamp(0, maxPage);
    final restored = <String, LikertResponse>{};
    for (final raw in progress.answers) {
      if (raw is List && raw.length == 2) {
        final id = raw[0];
        final val = raw[1];
        if (id is String && val is num) {
          restored[id] = LikertResponse.fromValue(val.toInt());
        }
      }
    }
    if (restored.isEmpty && restoredPage == 0) return;
    setState(() {
      _responses
        ..clear()
        ..addAll(restored);
      _currentPage = restoredPage;
    });
    if (_pageController.hasClients && restoredPage != 0) {
      _pageController.jumpToPage(restoredPage);
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Resuming from page ${restoredPage + 1}/${pages.length}. '
          'Tap to restart instead.',
        ),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Reset',
          onPressed: () async {
            await QuizProgressStore.instance.clear(AssessmentKind.riasec);
            if (!mounted) return;
            setState(() {
              _responses.clear();
              _currentPage = 0;
            });
            if (_pageController.hasClients) {
              _pageController.jumpToPage(0);
            }
          },
        ),
      ),
    );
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
    final progress = _responses.length / kRiasecItems.length;
    final isLastPage = _currentPage == pages.length - 1;
    final currentPageItems = pages[_currentPage];
    final canGoNext = _isPageComplete(currentPageItems);

    return SafeArea(
      child: Column(
        children: [
          _ProgressHeader(
            answered: _responses.length,
            total: kRiasecItems.length,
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
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, idx) {
                    final item = items[idx];
                    final globalIdx = pageIdx * _itemsPerPage + idx;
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
          LikertChips(
            value: response,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

// ── Likert chip row ───────────────────────────────────────────────────

/// 5-point chip row: Strongly dislike → Strongly like. Big tap targets,
/// icons + words for clarity, colour-coded by valence.
class LikertChips extends StatelessWidget {
  const LikertChips({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final LikertResponse? value;
  final ValueChanged<LikertResponse> onChanged;

  static const _options = <_LikertOption>[
    _LikertOption(LikertResponse.stronglyDisagree, 'No way', Icons.thumb_down_alt, _Valence.bad),
    _LikertOption(LikertResponse.disagree,          'Not really', Icons.thumb_down_outlined, _Valence.softBad),
    _LikertOption(LikertResponse.neutral,           'Neutral', Icons.remove_rounded, _Valence.neutral),
    _LikertOption(LikertResponse.agree,             'Sounds good', Icons.thumb_up_outlined, _Valence.softGood),
    _LikertOption(LikertResponse.stronglyAgree,     'Love it', Icons.thumb_up_alt, _Valence.good),
  ];

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return LayoutBuilder(builder: (context, constraints) {
      // Stack labels below icons on narrow screens; side-by-side on wider.
      final isWide = constraints.maxWidth > 380;
      return Row(
        children: [
          for (final opt in _options)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: _LikertButton(
                  selected: value == opt.response,
                  icon: opt.icon,
                  label: opt.label,
                  color: _colorFor(opt.valence, tc),
                  showLabel: isWide,
                  onTap: () => onChanged(opt.response),
                ),
              ),
            ),
        ],
      );
    });
  }

  Color _colorFor(_Valence v, dynamic tc) {
    switch (v) {
      case _Valence.bad:
        return tc.error;
      case _Valence.softBad:
        return Color.lerp(tc.error, tc.bodyOnPrimary, 0.45)!;
      case _Valence.neutral:
        return tc.bodyOnPrimary.withValues(alpha: 0.5);
      case _Valence.softGood:
        return Color.lerp(tc.success, tc.bodyOnPrimary, 0.35)!;
      case _Valence.good:
        return tc.success;
    }
  }
}

enum _Valence { bad, softBad, neutral, softGood, good }

class _LikertOption {
  const _LikertOption(this.response, this.label, this.icon, this.valence);
  final LikertResponse response;
  final String label;
  final IconData icon;
  final _Valence valence;
}

class _LikertButton extends StatelessWidget {
  const _LikertButton({
    required this.selected,
    required this.icon,
    required this.label,
    required this.color,
    required this.showLabel,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final Color color;
  final bool showLabel;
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
          padding: EdgeInsets.symmetric(
            vertical: showLabel ? 10 : 12,
            horizontal: 4,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? color
                  : color.withValues(alpha: 0.35),
              width: selected ? 1.6 : 1.0,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: fg, size: 22),
              if (showLabel) ...[
                const SizedBox(height: 4),
                Text(
                  label,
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
