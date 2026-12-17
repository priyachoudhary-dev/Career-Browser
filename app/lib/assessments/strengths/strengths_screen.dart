// Top-level screen for the IPIP-VIA Character Strengths assessment.
//
// Flow:
//   loading  → check for a cached prior result.
//   intro    → friendly explanation, 3-4 sentences, time estimate, "Begin".
//   item     → one of 72 items with a 5-point "Very inaccurate ↔ Very accurate"
//              Likert; items are shuffled once per session; back-navigation is
//              allowed; "Next" is gated until the current item is answered.
//   pause    → micro-celebration between sections ("Section 2 of 4 done").
//   wrap     → checkmark scale-up + haptic, ~1.4s, then result.
//   result   → embedded [StrengthsResultView] with a "Retake" button that
//              resets state back to the first item (skipping intro).
//
// Layout obeys the existing theme: orange canvas, white headings, no
// hardcoded brand colors — all colors come from `AppTokens.of(context)` and
// `Theme.of(context).textTheme`.

import 'dart:math' show Random;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import '../../theme/theme_config.dart' show ThemeColors;
import '../assessment_models.dart';
import '../assessment_storage.dart';
import 'strengths_items.dart';
import 'strengths_result_view.dart';
import 'strengths_scoring.dart';

/// Number of sections the 72-item bank is split into.
const int kSectionCount = 4;

/// Items per section ( = total / sections ; verified at runtime).
final int kItemsPerSection = kStrengthsItems.length ~/ kSectionCount;

enum _Phase { loading, intro, item, pause, wrap, result }

/// Public entry point. Class name & constructor signature are fixed —
/// the landing page constructs `const StrengthsAssessmentScreen()`.
class StrengthsAssessmentScreen extends StatefulWidget {
  const StrengthsAssessmentScreen({super.key});

  @override
  State<StrengthsAssessmentScreen> createState() =>
      _StrengthsAssessmentScreenState();
}

class _StrengthsAssessmentScreenState extends State<StrengthsAssessmentScreen> {
  _Phase _phase = _Phase.loading;

  /// The 72 items in the order shown to the user this session.
  late List<AssessmentItem> _items;

  /// Responses keyed by `AssessmentItem.id`. Persists across back-navigation.
  final Map<String, LikertResponse> _responses = {};

  /// Index into [_items] (0..71). Section = _index ~/ kItemsPerSection.
  int _index = 0;

  /// Most-recently-completed result, when [_phase] == [_Phase.result].
  StrengthsResult? _result;

  @override
  void initState() {
    super.initState();
    _items = _shuffledItems();
    _bootstrap();
  }

  /// On first load, check for a cached prior result. If present, jump
  /// straight to the result view; otherwise show the intro.
  Future<void> _bootstrap() async {
    final cached = await AssessmentStorage.instance.load(
      AssessmentKind.strengths,
    );
    if (!mounted) return;
    if (cached != null) {
      final hydrated = StrengthsResult.fromJson(cached);
      if (hydrated != null) {
        setState(() {
          _result = hydrated;
          _phase = _Phase.result;
        });
        return;
      }
    }
    setState(() => _phase = _Phase.intro);
  }

  List<AssessmentItem> _shuffledItems() {
    final list = List<AssessmentItem>.of(kStrengthsItems);
    list.shuffle(Random());
    return list;
  }

  // ── Navigation ─────────────────────────────────────────────────────────

  void _beginAssessment() {
    setState(() {
      _index = 0;
      _responses.clear();
      _items = _shuffledItems();
      _phase = _Phase.item;
    });
  }

  void _retake() {
    HapticFeedback.selectionClick();
    setState(() {
      _index = 0;
      _responses.clear();
      _items = _shuffledItems();
      _result = null;
      _phase = _Phase.item;
    });
  }

  /// User picked a Likert option for the current item.
  void _pick(LikertResponse r) {
    HapticFeedback.selectionClick();
    setState(() {
      _responses[_items[_index].id] = r;
    });
  }

  /// Advance forward in the flow. Caller must guarantee the current item is
  /// answered (the "Next" button is only enabled when it is).
  void _next() {
    final endOfSection = (_index + 1) % kItemsPerSection == 0;
    final endOfBank = _index + 1 >= _items.length;

    if (endOfBank) {
      _beginWrap();
      return;
    }
    if (endOfSection) {
      setState(() => _phase = _Phase.pause);
      return;
    }
    setState(() => _index++);
  }

  void _back() {
    if (_phase == _Phase.pause) {
      // Back from the breather → re-show the last item of the section we
      // just finished, with the user's pick preserved.
      setState(() => _phase = _Phase.item);
      return;
    }
    if (_phase == _Phase.item) {
      if (_index == 0) {
        setState(() => _phase = _Phase.intro);
      } else {
        setState(() => _index--);
      }
    }
  }

  /// Move on from a between-sections pause screen.
  void _continueAfterPause() {
    HapticFeedback.lightImpact();
    setState(() {
      _index++;
      _phase = _Phase.item;
    });
  }

  /// Final-section completion: short celebratory animation, then score
  /// and persist before showing the result view.
  void _beginWrap() {
    HapticFeedback.mediumImpact();
    setState(() => _phase = _Phase.wrap);
    Future.delayed(const Duration(milliseconds: 1400), _completeAndShowResult);
  }

  Future<void> _completeAndShowResult() async {
    if (!mounted) return;
    final result = scoreStrengths(_responses);
    await AssessmentStorage.instance.save(
      AssessmentKind.strengths,
      result.toJson(),
    );
    if (!mounted) return;
    setState(() {
      _result = result;
      _phase = _Phase.result;
    });
  }

  // ── Android back-button handling ───────────────────────────────────────

  /// Returns true when the system back gesture should be swallowed instead
  /// of popping the route — either because we have a meaningful internal
  /// "back" step (item N → item N-1) OR because a transient phase like the
  /// completion animation must not be interrupted mid-flight.
  bool get _hasInternalBack {
    switch (_phase) {
      case _Phase.intro:
      case _Phase.loading:
      case _Phase.result:
        return false;
      case _Phase.wrap:
        // Block back during the celebratory animation so we don't lose the
        // score before it's persisted; the wrap auto-advances in ~1.4s.
        return true;
      case _Phase.pause:
        return true;
      case _Phase.item:
        return _index > 0;
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasInternalBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _hasInternalBack) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Character strengths'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () {
              if (_hasInternalBack) {
                _back();
              } else {
                Navigator.of(context).maybePop();
              }
            },
          ),
        ),
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: _bodyForPhase(),
          ),
        ),
      ),
    );
  }

  Widget _bodyForPhase() {
    switch (_phase) {
      case _Phase.loading:
        return const Center(
          key: ValueKey('loading'),
          child: CircularProgressIndicator(),
        );
      case _Phase.intro:
        return _IntroView(
          key: const ValueKey('intro'),
          onBegin: _beginAssessment,
        );
      case _Phase.item:
        final item = _items[_index];
        return _ItemView(
          key: ValueKey('item-$_index'),
          item: item,
          itemIndex: _index,
          totalItems: _items.length,
          itemsPerSection: kItemsPerSection,
          response: _responses[item.id],
          onPick: _pick,
          onBack: _back,
          onNext: _next,
          canGoBack: _index > 0,
        );
      case _Phase.pause:
        // section index of the section we just finished (0-based)
        final sectionJustDone = _index ~/ kItemsPerSection;
        return _PauseView(
          key: ValueKey('pause-$sectionJustDone'),
          sectionsDone: sectionJustDone + 1,
          totalSections: kSectionCount,
          onContinue: _continueAfterPause,
          onBack: _back,
        );
      case _Phase.wrap:
        return const _WrapView(key: ValueKey('wrap'));
      case _Phase.result:
        return StrengthsResultView(
          key: const ValueKey('result'),
          result: _result!,
          onRetake: _retake,
        );
    }
  }
}

// ── Intro ─────────────────────────────────────────────────────────────────
class _IntroView extends StatelessWidget {
  const _IntroView({super.key, required this.onBegin});

  final VoidCallback onBegin;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        const SizedBox(height: 12),
        const Center(
          child: Text('⭐', style: TextStyle(fontSize: 72)),
        ),
        const SizedBox(height: 18),
        Text(
          'Discover your character strengths',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(height: 14),
        Text(
          "The VIA framework (Peterson & Seligman) maps out 24 ways people "
          'can be excellent — like curiosity, kindness, leadership and humor. '
          "Everyone has all 24 in some amount; your top five — your "
          '"signature strengths" — are the ones that come most naturally. '
          "Knowing them helps you pick paths where you'll feel alive, "
          'not drained.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: tc.heading.withValues(alpha: 0.92),
                height: 1.55,
              ),
        ),
        const SizedBox(height: 20),
        _BulletRow(
          icon: Icons.schedule_rounded,
          label: 'About 10 minutes · 72 short statements.',
        ),
        const SizedBox(height: 10),
        _BulletRow(
          icon: Icons.bolt_rounded,
          label: "Answer how accurate each statement feels — there's no right answer.",
        ),
        const SizedBox(height: 10),
        _BulletRow(
          icon: Icons.lock_outline_rounded,
          label: 'Your answers stay on your device. Nothing is sent anywhere.',
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onBegin,
            icon: const Icon(Icons.play_arrow_rounded, size: 20),
            label: const Text("Let's begin"),
          ),
        ),
      ],
    );
  }
}

class _BulletRow extends StatelessWidget {
  const _BulletRow({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: tc.heading.withValues(alpha: 0.92)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: tc.heading.withValues(alpha: 0.92),
              fontSize: 13.5,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Item ──────────────────────────────────────────────────────────────────
class _ItemView extends StatelessWidget {
  const _ItemView({
    super.key,
    required this.item,
    required this.itemIndex,
    required this.totalItems,
    required this.itemsPerSection,
    required this.response,
    required this.onPick,
    required this.onBack,
    required this.onNext,
    required this.canGoBack,
  });

  final AssessmentItem item;
  final int itemIndex;
  final int totalItems;
  final int itemsPerSection;
  final LikertResponse? response;
  final ValueChanged<LikertResponse> onPick;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final bool canGoBack;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final progress = (itemIndex + 1) / totalItems;
    final section = (itemIndex ~/ itemsPerSection) + 1;
    final posInSection = (itemIndex % itemsPerSection) + 1;
    final answered = response != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        children: [
          // Progress strip.
          Row(
            children: [
              Text(
                'Section $section of $kSectionCount',
                style: TextStyle(
                  color: tc.heading.withValues(alpha: 0.82),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
              const Spacer(),
              Text(
                '$posInSection / $itemsPerSection',
                style: TextStyle(
                  color: tc.heading.withValues(alpha: 0.7),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: tc.heading.withValues(alpha: 0.18),
              valueColor: AlwaysStoppedAnimation<Color>(tc.heading),
            ),
          ),
          const SizedBox(height: 28),
          // Item statement.
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Text(
                      'How accurate is this for you?',
                      style: TextStyle(
                        color: tc.heading.withValues(alpha: 0.78),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      item.text,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: tc.heading,
                            height: 1.25,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          // Likert chips (5 stacked pills, large tap targets).
          _LikertChoices(selected: response, onPick: onPick),
          const SizedBox(height: 16),
          Row(
            children: [
              if (canGoBack)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onBack,
                    icon: const Icon(Icons.chevron_left_rounded),
                    label: const Text('Back'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: tc.heading,
                      side: BorderSide(
                        color: tc.heading.withValues(alpha: 0.5),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              if (canGoBack) const SizedBox(width: 10),
              Expanded(
                flex: canGoBack ? 1 : 2,
                child: FilledButton.icon(
                  onPressed: answered ? onNext : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                  label: const Text('Next'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LikertChoices extends StatelessWidget {
  const _LikertChoices({required this.selected, required this.onPick});

  final LikertResponse? selected;
  final ValueChanged<LikertResponse> onPick;

  static const _options = <_LikertOption>[
    _LikertOption(
      response: LikertResponse.stronglyDisagree,
      label: 'Very inaccurate',
      icon: Icons.sentiment_very_dissatisfied_rounded,
      colorEndpoint: _Endpoint.error,
    ),
    _LikertOption(
      response: LikertResponse.disagree,
      label: 'Inaccurate',
      icon: Icons.sentiment_dissatisfied_rounded,
      colorEndpoint: _Endpoint.errorSoft,
    ),
    _LikertOption(
      response: LikertResponse.neutral,
      label: 'Neutral',
      icon: Icons.sentiment_neutral_rounded,
      colorEndpoint: _Endpoint.neutral,
    ),
    _LikertOption(
      response: LikertResponse.agree,
      label: 'Accurate',
      icon: Icons.sentiment_satisfied_rounded,
      colorEndpoint: _Endpoint.successSoft,
    ),
    _LikertOption(
      response: LikertResponse.stronglyAgree,
      label: 'Very accurate',
      icon: Icons.sentiment_very_satisfied_rounded,
      colorEndpoint: _Endpoint.success,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Column(
      children: [
        for (final opt in _options)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3.5),
            child: _LikertPill(
              option: opt,
              isSelected: selected == opt.response,
              accent: _endpointColor(opt.colorEndpoint, tc),
              onPick: () => onPick(opt.response),
            ),
          ),
      ],
    );
  }

  static Color _endpointColor(_Endpoint e, ThemeColors tc) {
    switch (e) {
      case _Endpoint.error:
        return tc.error;
      case _Endpoint.errorSoft:
        return Color.lerp(tc.error, tc.cardBackBody, 0.45) ?? tc.error;
      case _Endpoint.neutral:
        return tc.cardBackBody.withValues(alpha: 0.55);
      case _Endpoint.successSoft:
        return Color.lerp(tc.success, tc.cardBackBody, 0.35) ?? tc.success;
      case _Endpoint.success:
        return tc.success;
    }
  }
}

class _LikertPill extends StatelessWidget {
  const _LikertPill({
    required this.option,
    required this.isSelected,
    required this.accent,
    required this.onPick,
  });

  final _LikertOption option;
  final bool isSelected;
  final Color accent;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final bg = isSelected ? accent : tc.cardSurface;
    final fg = isSelected ? tc.cardSurface : tc.cardBackBody;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onPick,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? accent
                  : tc.cardBackBody.withValues(alpha: 0.22),
              width: isSelected ? 2 : 1.2,
            ),
          ),
          child: Row(
            children: [
              Icon(option.icon, color: isSelected ? fg : accent, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  option.label,
                  style: TextStyle(
                    color: fg,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle_rounded, color: fg, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

enum _Endpoint { error, errorSoft, neutral, successSoft, success }

class _LikertOption {
  const _LikertOption({
    required this.response,
    required this.label,
    required this.icon,
    required this.colorEndpoint,
  });
  final LikertResponse response;
  final String label;
  final IconData icon;
  final _Endpoint colorEndpoint;
}

// ── Pause (between sections) ──────────────────────────────────────────────
class _PauseView extends StatelessWidget {
  const _PauseView({
    super.key,
    required this.sectionsDone,
    required this.totalSections,
    required this.onContinue,
    required this.onBack,
  });

  final int sectionsDone;
  final int totalSections;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              color: tc.success,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: tc.success.withValues(alpha: 0.45),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(Icons.check_rounded, color: tc.cardSurface, size: 72),
          ),
          const SizedBox(height: 24),
          Text(
            'Section $sectionsDone of $totalSections done',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            'Take a breath. Keep going — you got this!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: tc.heading.withValues(alpha: 0.9),
              fontSize: 15,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          // Section dots.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < totalSections; i++)
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: i < sectionsDone
                        ? tc.heading
                        : tc.heading.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onBack,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: tc.heading,
                    side: BorderSide(color: tc.heading.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Back'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: onContinue,
                  icon: const Icon(Icons.chevron_right_rounded),
                  label: const Text('Continue'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Wrap (completion celebration) ────────────────────────────────────────
class _WrapView extends StatefulWidget {
  const _WrapView({super.key});

  @override
  State<_WrapView> createState() => _WrapViewState();
}

class _WrapViewState extends State<_WrapView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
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
            scale: CurvedAnimation(
              parent: _controller,
              curve: Curves.elasticOut,
            ),
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: tc.success,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: tc.success.withValues(alpha: 0.55),
                    blurRadius: 32,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Icon(Icons.check_rounded, color: tc.cardSurface, size: 88),
            ),
          ),
          const SizedBox(height: 22),
          FadeTransition(
            opacity: CurvedAnimation(
              parent: _controller,
              curve: const Interval(0.3, 1.0, curve: Curves.easeIn),
            ),
            child: Text(
              "All done — let's see what makes you you.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ],
      ),
    );
  }
}
