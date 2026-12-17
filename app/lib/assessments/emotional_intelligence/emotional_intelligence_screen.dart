// Top-level screen for the SSREI-style Emotional Intelligence assessment.
//
// Flow:
//   loading  → check for a cached prior result.
//   intro    → friendly explanation, 3 bullets, "EI is a SKILL", "Start" CTA.
//   item     → one of 33 items at a time, 5-point Likert. The 33 items
//              run in fixed section order (Perception → Manage own →
//              Manage others → Use mood) so each section is themed.
//              Back-navigation is allowed; "Next" is gated until answered.
//   pause    → between-sections breather card, shows progress + a
//              one-liner previewing the next theme.
//   wrap     → checkmark scale-up + haptic, ~1.4s, then result.
//   result   → embedded [EmotionalIntelligenceResultView] with
//              "Save and continue" + "Retake" actions.
//
// Layout obeys the existing theme: warm canvas, white headings, no
// hardcoded brand colors — all colors come from `AppTokens.of(context)`
// and `Theme.of(context).textTheme`.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import '../assessment_models.dart';
import '../assessment_storage.dart';
import 'emotional_intelligence_items.dart';
import 'emotional_intelligence_result_view.dart';
import 'emotional_intelligence_scoring.dart';

enum _Phase { loading, intro, item, pause, wrap, result }

/// Public entry point. Class name & constructor signature are fixed —
/// the assessments landing page constructs
/// `const EmotionalIntelligenceAssessmentScreen()`.
class EmotionalIntelligenceAssessmentScreen extends StatefulWidget {
  const EmotionalIntelligenceAssessmentScreen({super.key});

  @override
  State<EmotionalIntelligenceAssessmentScreen> createState() =>
      _EmotionalIntelligenceAssessmentScreenState();
}

class _EmotionalIntelligenceAssessmentScreenState
    extends State<EmotionalIntelligenceAssessmentScreen> {
  _Phase _phase = _Phase.loading;

  /// Flattened bank of 33 items, in section order. We iterate
  /// sequentially through this list and use [_sectionEndIndices] to
  /// detect section boundaries.
  late final List<AssessmentItem> _items = List<AssessmentItem>.unmodifiable(
    kEIItems,
  );

  /// Cumulative item-count at the end of each section, e.g. [10, 19, 27, 33].
  /// Used to detect "end of section i" → trigger a pause card.
  late final List<int> _sectionEndIndices = () {
    var running = 0;
    return [
      for (final s in kEISections) running += s.itemIds.length,
    ];
  }();

  /// Responses keyed by `AssessmentItem.id`. Persists across back-navigation.
  final Map<String, LikertResponse> _responses = {};

  /// Index into [_items] (0..32).
  int _index = 0;

  /// Most-recently-completed result, when [_phase] == [_Phase.result].
  EmotionalIntelligenceResult? _result;

  @override
  void initState() {
    super.initState();
    assertEIBankShape();
    _bootstrap();
  }

  /// On first load, check for a cached prior result. If present, jump
  /// straight to the result view; otherwise show the intro.
  Future<void> _bootstrap() async {
    final cached = await AssessmentStorage.instance.load(
      AssessmentKind.emotionalIntelligence,
    );
    if (!mounted) return;
    if (cached != null) {
      final hydrated = EmotionalIntelligenceResult.fromJson(cached);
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

  // ── Section helpers ────────────────────────────────────────────────────

  /// 0-based index of the section that owns the absolute item index.
  int _sectionOf(int itemIndex) {
    for (var i = 0; i < _sectionEndIndices.length; i++) {
      if (itemIndex < _sectionEndIndices[i]) return i;
    }
    return _sectionEndIndices.length - 1;
  }

  /// Position (1-based) of [itemIndex] within its section.
  int _posInSection(int itemIndex) {
    final s = _sectionOf(itemIndex);
    final start = s == 0 ? 0 : _sectionEndIndices[s - 1];
    return (itemIndex - start) + 1;
  }

  /// True when [itemIndex] is the last item of its section.
  bool _isEndOfSection(int itemIndex) {
    final s = _sectionOf(itemIndex);
    return itemIndex + 1 == _sectionEndIndices[s];
  }

  // ── Navigation ─────────────────────────────────────────────────────────

  void _beginAssessment() {
    setState(() {
      _index = 0;
      _responses.clear();
      _phase = _Phase.item;
    });
  }

  void _retake() {
    HapticFeedback.selectionClick();
    setState(() {
      _index = 0;
      _responses.clear();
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

  /// Advance forward in the flow. Caller must guarantee the current
  /// item is answered (the "Next" button is only enabled when it is).
  void _next() {
    final endOfBank = _index + 1 >= _items.length;
    if (endOfBank) {
      _beginWrap();
      return;
    }
    if (_isEndOfSection(_index)) {
      setState(() => _phase = _Phase.pause);
      return;
    }
    setState(() => _index++);
  }

  void _back() {
    if (_phase == _Phase.pause) {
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
    Future.delayed(
      const Duration(milliseconds: 1400),
      _completeAndShowResult,
    );
  }

  Future<void> _completeAndShowResult() async {
    if (!mounted) return;
    final result = scoreEmotionalIntelligence(_responses);
    await AssessmentStorage.instance.save(
      AssessmentKind.emotionalIntelligence,
      result.toJson(),
    );
    if (!mounted) return;
    setState(() {
      _result = result;
      _phase = _Phase.result;
    });
  }

  void _exit() {
    Navigator.of(context).maybePop();
  }

  // ── Android back-button handling ───────────────────────────────────────

  /// Returns true when the system back gesture should be swallowed
  /// instead of popping the route — either because we have a meaningful
  /// internal "back" step (item N → item N-1) OR because a transient
  /// phase like the completion animation must not be interrupted.
  bool get _hasInternalBack {
    switch (_phase) {
      case _Phase.intro:
      case _Phase.loading:
      case _Phase.result:
        return false;
      case _Phase.wrap:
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
          title: const Text('Emotional intelligence'),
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
            duration: const Duration(milliseconds: 240),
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
        final sectionIdx = _sectionOf(_index);
        final section = kEISections[sectionIdx];
        return _ItemView(
          key: ValueKey('item-$_index'),
          item: item,
          itemIndex: _index,
          totalItems: _items.length,
          sectionIndex: sectionIdx,
          totalSections: kEISections.length,
          posInSection: _posInSection(_index),
          sectionLength: section.itemIds.length,
          sectionMeta: section.meta,
          response: _responses[item.id],
          onPick: _pick,
          onBack: _back,
          onNext: _next,
          canGoBack: _index > 0,
        );
      case _Phase.pause:
        // We pause AFTER finishing the section _index sits in.
        final sectionJustDone = _sectionOf(_index);
        final nextSectionIdx = sectionJustDone + 1;
        return _PauseView(
          key: ValueKey('pause-$sectionJustDone'),
          sectionsDone: sectionJustDone + 1,
          totalSections: kEISections.length,
          nextSectionMeta: nextSectionIdx < kEISections.length
              ? kEISections[nextSectionIdx].meta
              : null,
          onContinue: _continueAfterPause,
          onBack: _back,
        );
      case _Phase.wrap:
        return const _WrapView(key: ValueKey('wrap'));
      case _Phase.result:
        return EmotionalIntelligenceResultView(
          key: const ValueKey('result'),
          result: _result!,
          onRetake: _retake,
          onContinue: _exit,
        );
    }
  }
}

// ── Intro ────────────────────────────────────────────────────────────────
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
          child: Text('💗', style: TextStyle(fontSize: 72)),
        ),
        const SizedBox(height: 18),
        Text(
          'Emotional intelligence',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(height: 14),
        Text(
          "EI is the skill of noticing, understanding, and using emotion — "
          "in yourself and in the people around you. It quietly shapes "
          "how friendships go, how you handle setbacks, and which careers "
          "feel right. The good news: it's a SKILL, not a fixed trait. "
          "It grows with practice.",
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: tc.heading.withValues(alpha: 0.92),
                height: 1.55,
              ),
        ),
        const SizedBox(height: 22),
        const _BulletRow(
          icon: Icons.psychology_alt_rounded,
          label: 'Four EI skills: noticing emotion, managing your own, '
              "supporting others', and using moods to power your work.",
        ),
        const SizedBox(height: 10),
        const _BulletRow(
          icon: Icons.format_list_numbered_rounded,
          label: '33 short statements split into 4 themed sections, with '
              'a small breather in between.',
        ),
        const SizedBox(height: 10),
        const _BulletRow(
          icon: Icons.schedule_rounded,
          label: 'About 5 minutes. Every score can grow with practice — '
              "this is a snapshot, not a verdict.",
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: tc.heading.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: tc.heading.withValues(alpha: 0.18),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 18,
                color: tc.heading.withValues(alpha: 0.85),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Your answers stay on this phone. Nothing is sent to a server.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: tc.heading.withValues(alpha: 0.92),
                        height: 1.4,
                      ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onBegin,
            icon: const Icon(Icons.play_arrow_rounded, size: 20),
            label: const Text('Start'),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Inspired by the Schutte Self-Report Emotional Intelligence Test '
          '(Schutte et al., 1998) and its four-factor structure '
          '(Petrides & Furnham, 2000). Items below are original wording.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: tc.heading.withValues(alpha: 0.6),
                fontStyle: FontStyle.italic,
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

// ── Item ─────────────────────────────────────────────────────────────────
class _ItemView extends StatelessWidget {
  const _ItemView({
    super.key,
    required this.item,
    required this.itemIndex,
    required this.totalItems,
    required this.sectionIndex,
    required this.totalSections,
    required this.posInSection,
    required this.sectionLength,
    required this.sectionMeta,
    required this.response,
    required this.onPick,
    required this.onBack,
    required this.onNext,
    required this.canGoBack,
  });

  final AssessmentItem item;
  final int itemIndex;
  final int totalItems;
  final int sectionIndex;
  final int totalSections;
  final int posInSection;
  final int sectionLength;
  final EIScaleMeta sectionMeta;
  final LikertResponse? response;
  final ValueChanged<LikertResponse> onPick;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final bool canGoBack;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final progress = (itemIndex + 1) / totalItems;
    final answered = response != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        children: [
          Row(
            children: [
              Text(sectionMeta.emoji, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${sectionMeta.shortName.toUpperCase()} · '
                  'Section ${sectionIndex + 1} of $totalSections',
                  style: TextStyle(
                    color: tc.heading.withValues(alpha: 0.82),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              Text(
                '$posInSection / $sectionLength',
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
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Text(
                      'How much do you agree?',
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
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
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

// ── Likert chips — 5-point "Strongly disagree → Strongly agree" ─────────
class _LikertChoices extends StatelessWidget {
  const _LikertChoices({required this.selected, required this.onPick});

  final LikertResponse? selected;
  final ValueChanged<LikertResponse> onPick;

  static const _options = <_LikertOption>[
    _LikertOption(
      response: LikertResponse.stronglyDisagree,
      label: 'Strongly disagree',
      icon: Icons.sentiment_very_dissatisfied_rounded,
      endpoint: _Endpoint.error,
    ),
    _LikertOption(
      response: LikertResponse.disagree,
      label: 'Disagree',
      icon: Icons.sentiment_dissatisfied_rounded,
      endpoint: _Endpoint.errorSoft,
    ),
    _LikertOption(
      response: LikertResponse.neutral,
      label: 'Neutral',
      icon: Icons.sentiment_neutral_rounded,
      endpoint: _Endpoint.neutral,
    ),
    _LikertOption(
      response: LikertResponse.agree,
      label: 'Agree',
      icon: Icons.sentiment_satisfied_rounded,
      endpoint: _Endpoint.successSoft,
    ),
    _LikertOption(
      response: LikertResponse.stronglyAgree,
      label: 'Strongly agree',
      icon: Icons.sentiment_very_satisfied_rounded,
      endpoint: _Endpoint.success,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    Color colorFor(_Endpoint e) {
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

    return Column(
      children: [
        for (final opt in _options)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3.5),
            child: _LikertPill(
              option: opt,
              isSelected: selected == opt.response,
              accent: colorFor(opt.endpoint),
              onPick: () => onPick(opt.response),
            ),
          ),
      ],
    );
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
    required this.endpoint,
  });
  final LikertResponse response;
  final String label;
  final IconData icon;
  final _Endpoint endpoint;
}

// ── Pause (between sections) ─────────────────────────────────────────────
class _PauseView extends StatelessWidget {
  const _PauseView({
    super.key,
    required this.sectionsDone,
    required this.totalSections,
    required this.nextSectionMeta,
    required this.onContinue,
    required this.onBack,
  });

  final int sectionsDone;
  final int totalSections;
  final EIScaleMeta? nextSectionMeta;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        children: [
          const SizedBox(height: 22),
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
          const SizedBox(height: 22),
          Text(
            'Section $sectionsDone of $totalSections done',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Take a breath — you\'re moving through this nicely.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: tc.heading.withValues(alpha: 0.9),
              fontSize: 14.5,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (nextSectionMeta != null) ...[
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                color: tc.cardBackBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nextSectionMeta!.emoji,
                    style: const TextStyle(fontSize: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NEXT THEME',
                          style: TextStyle(
                            color: tc.cardBackBody.withValues(alpha: 0.6),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          nextSectionMeta!.fullName,
                          style: TextStyle(
                            color: tc.cardBackHeading,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          nextSectionMeta!.intro,
                          style: TextStyle(
                            color: tc.cardBackBody,
                            fontSize: 13,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const Spacer(),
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
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                "All done — pulling together your EI snapshot…",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
