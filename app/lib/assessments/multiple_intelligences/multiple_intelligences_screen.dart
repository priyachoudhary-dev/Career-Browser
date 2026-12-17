// Top-level screen for the Gardner Multiple Intelligences assessment.
//
// Flow:
//   loading      → check for a cached prior result.
//   intro        → warm explanation, prominent SCIENTIFIC CAVEAT BOX, three
//                  bullets (what / what we measure / how to interpret), Start.
//   sectionIntro → intelligence name, emoji, 1-line description, progress
//                  dots (i sections done / 8). Doubles as the between-section
//                  "pause" screen with a "keep going" message after section 1.
//   item         → one item at a time, 5-point Likert. Back-navigation is
//                  supported; Next is gated until an answer is selected.
//   wrap         → ~1.4s celebratory checkmark animation, then result.
//   result       → embedded [MultipleIntelligencesResultView]. "Save and
//                  continue" pops the route; "Retake" resets.
//
// Layout uses AppTokens only — no hardcoded colors.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import '../../theme/theme_config.dart' show ThemeColors;
import '../assessment_models.dart';
import '../assessment_storage.dart';
import 'multiple_intelligences_data.dart';
import 'multiple_intelligences_items.dart';
import 'multiple_intelligences_result_view.dart';
import 'multiple_intelligences_scoring.dart';

enum _Phase { loading, intro, sectionIntro, item, wrap, result }

/// Public entry point. Class name and constructor signature are fixed —
/// `assessments_home.dart` constructs `const MultipleIntelligencesAssessmentScreen()`.
class MultipleIntelligencesAssessmentScreen extends StatefulWidget {
  const MultipleIntelligencesAssessmentScreen({super.key});

  @override
  State<MultipleIntelligencesAssessmentScreen> createState() =>
      _MultipleIntelligencesAssessmentScreenState();
}

class _MultipleIntelligencesAssessmentScreenState
    extends State<MultipleIntelligencesAssessmentScreen> {
  _Phase _phase = _Phase.loading;

  /// 0..7 — current intelligence section.
  int _sectionIndex = 0;

  /// 0..5 — current item within the section.
  int _itemIndexInSection = 0;

  /// Responses keyed by `AssessmentItem.id`. Persists across back-nav.
  final Map<String, LikertResponse> _responses = {};

  /// Most-recently-completed result, when [_phase] == [_Phase.result].
  MultipleIntelligencesResult? _result;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  /// On first load, check for a cached prior result. If present, jump
  /// straight to the result view; otherwise show the intro.
  Future<void> _bootstrap() async {
    final cached = await AssessmentStorage.instance.load(
      AssessmentKind.multipleIntelligences,
    );
    if (!mounted) return;
    if (cached != null) {
      final hydrated = MultipleIntelligencesResult.fromJson(cached);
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

  // ── Helpers ──────────────────────────────────────────────────────────

  /// The flat item index across all sections (0..47).
  int get _flatIndex =>
      _sectionIndex * kItemsPerIntelligence + _itemIndexInSection;

  /// The list of items in the current section, in canonical order.
  List<AssessmentItem> get _currentSectionItems {
    final key = kIntelligences[_sectionIndex].key;
    return kMIItems.where((i) => i.scaleId == key).toList();
  }

  AssessmentItem get _currentItem =>
      _currentSectionItems[_itemIndexInSection];

  // ── Navigation ───────────────────────────────────────────────────────

  void _beginAssessment() {
    setState(() {
      _sectionIndex = 0;
      _itemIndexInSection = 0;
      _responses.clear();
      _phase = _Phase.sectionIntro;
    });
  }

  void _retake() {
    HapticFeedback.selectionClick();
    setState(() {
      _sectionIndex = 0;
      _itemIndexInSection = 0;
      _responses.clear();
      _result = null;
      _phase = _Phase.sectionIntro;
    });
  }

  void _enterSectionItems() {
    HapticFeedback.lightImpact();
    setState(() {
      _itemIndexInSection = 0;
      _phase = _Phase.item;
    });
  }

  void _pick(LikertResponse r) {
    HapticFeedback.selectionClick();
    setState(() {
      _responses[_currentItem.id] = r;
    });
  }

  void _next() {
    final endOfSection = _itemIndexInSection + 1 >= kItemsPerIntelligence;
    final endOfBank = endOfSection && _sectionIndex + 1 >= kIntelligenceCount;

    if (endOfBank) {
      _beginWrap();
      return;
    }
    if (endOfSection) {
      setState(() {
        _sectionIndex++;
        _itemIndexInSection = 0;
        _phase = _Phase.sectionIntro;
      });
      return;
    }
    setState(() => _itemIndexInSection++);
  }

  void _back() {
    switch (_phase) {
      case _Phase.item:
        if (_itemIndexInSection > 0) {
          setState(() => _itemIndexInSection--);
        } else {
          // Back from first item of a section returns to that section's intro.
          setState(() => _phase = _Phase.sectionIntro);
        }
        return;
      case _Phase.sectionIntro:
        if (_sectionIndex > 0) {
          // Go back to the *last* item of the previous section, with the
          // user's response preserved.
          setState(() {
            _sectionIndex--;
            _itemIndexInSection = kItemsPerIntelligence - 1;
            _phase = _Phase.item;
          });
        } else {
          setState(() => _phase = _Phase.intro);
        }
        return;
      case _Phase.loading:
      case _Phase.intro:
      case _Phase.wrap:
      case _Phase.result:
        return;
    }
  }

  void _beginWrap() {
    HapticFeedback.mediumImpact();
    setState(() => _phase = _Phase.wrap);
    Future.delayed(const Duration(milliseconds: 1400), _completeAndShowResult);
  }

  Future<void> _completeAndShowResult() async {
    if (!mounted) return;
    final result = scoreMultipleIntelligences(_responses);
    if (!mounted) return;
    setState(() {
      _result = result;
      _phase = _Phase.result;
    });
  }

  Future<void> _saveAndContinue() async {
    final r = _result;
    if (r == null) return;
    HapticFeedback.lightImpact();
    await AssessmentStorage.instance.save(
      AssessmentKind.multipleIntelligences,
      r.toJson(),
    );
    if (!mounted) return;
    Navigator.of(context).maybePop();
  }

  // ── Android back-button handling ─────────────────────────────────────

  bool get _hasInternalBack {
    switch (_phase) {
      case _Phase.intro:
      case _Phase.loading:
      case _Phase.result:
        return false;
      case _Phase.wrap:
        return true;
      case _Phase.sectionIntro:
        return _sectionIndex > 0;
      case _Phase.item:
        return _itemIndexInSection > 0 || _sectionIndex >= 0;
    }
  }

  // ── Build ────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasInternalBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _hasInternalBack) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Multiple intelligences'),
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
      case _Phase.sectionIntro:
        return _SectionIntroView(
          key: ValueKey('section-intro-$_sectionIndex'),
          sectionIndex: _sectionIndex,
          onContinue: _enterSectionItems,
          onBack: _back,
          canGoBack: _sectionIndex > 0,
        );
      case _Phase.item:
        final item = _currentItem;
        return _ItemView(
          key: ValueKey('item-$_sectionIndex-$_itemIndexInSection'),
          item: item,
          intelligence: kIntelligences[_sectionIndex],
          itemIndexInSection: _itemIndexInSection,
          flatIndex: _flatIndex,
          response: _responses[item.id],
          onPick: _pick,
          onBack: _back,
          onNext: _next,
        );
      case _Phase.wrap:
        return const _WrapView(key: ValueKey('wrap'));
      case _Phase.result:
        return MultipleIntelligencesResultView(
          key: const ValueKey('result'),
          result: _result!,
          onSaveAndContinue: _saveAndContinue,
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
          child: Text('🧠', style: TextStyle(fontSize: 72)),
        ),
        const SizedBox(height: 18),
        Text(
          'Map your strongest intelligences',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(height: 14),
        Text(
          "Howard Gardner's Multiple Intelligences framework suggests we each "
          'show up strongly in different ways — through words, logic, images, '
          'movement, sound, people, inner reflection, or nature. This quick '
          "quiz maps where you currently feel most at home.",
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: tc.heading.withValues(alpha: 0.92),
                height: 1.55,
              ),
        ),

        const SizedBox(height: 18),

        // Prominent caveat box — visually distinct from the surrounding card.
        const _IntroCaveatBox(),

        const SizedBox(height: 22),

        _BulletRow(
          icon: Icons.menu_book_rounded,
          title: 'What MI is',
          body: 'Eight broad ways your mind tends to engage with the world '
              "— from Gardner's 1983 framework.",
        ),
        const SizedBox(height: 12),
        _BulletRow(
          icon: Icons.checklist_rounded,
          title: 'What we measure',
          body:
              'Where you feel strong and energised right now — based on '
              'real activities you might enjoy or be good at.',
        ),
        const SizedBox(height: 12),
        _BulletRow(
          icon: Icons.lightbulb_outline_rounded,
          title: 'How to read it',
          body:
              "Lower scores aren't 'weaknesses' — they're just currently "
              'quieter, with room to grow.',
        ),
        const SizedBox(height: 14),
        _MetaRow(
          icon: Icons.schedule_rounded,
          label: 'About 6 minutes · 8 sections × 6 short statements.',
        ),
        const SizedBox(height: 8),
        _MetaRow(
          icon: Icons.lock_outline_rounded,
          label: 'Your answers stay on your device. Nothing is sent anywhere.',
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onBegin,
            icon: const Icon(Icons.play_arrow_rounded, size: 20),
            label: const Text('Start'),
          ),
        ),
      ],
    );
  }
}

class _IntroCaveatBox extends StatelessWidget {
  const _IntroCaveatBox();

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: tc.appBackgroundSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tc.heading.withValues(alpha: 0.32), width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.science_outlined,
                size: 18,
                color: tc.heading.withValues(alpha: 0.95),
              ),
              const SizedBox(width: 8),
              Text(
                'A note on the science',
                style: TextStyle(
                  color: tc.heading,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            kMICaveat,
            style: TextStyle(
              color: tc.heading.withValues(alpha: 0.95),
              fontSize: 13,
              height: 1.45,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _BulletRow extends StatelessWidget {
  const _BulletRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 18, color: tc.heading.withValues(alpha: 0.92)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: tc.heading,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: TextStyle(
                  color: tc.heading.withValues(alpha: 0.92),
                  fontSize: 13,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: tc.heading.withValues(alpha: 0.85)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: tc.heading.withValues(alpha: 0.88),
              fontSize: 12.5,
              height: 1.45,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Section intro / between-section pause ────────────────────────────────
class _SectionIntroView extends StatelessWidget {
  const _SectionIntroView({
    super.key,
    required this.sectionIndex,
    required this.onContinue,
    required this.onBack,
    required this.canGoBack,
  });

  final int sectionIndex;
  final VoidCallback onContinue;
  final VoidCallback onBack;
  final bool canGoBack;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final info = kIntelligences[sectionIndex];
    final isFirst = sectionIndex == 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        children: [
          const SizedBox(height: 8),

          // Progress dots: solid for done, hollow for upcoming, ring for current.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < kIntelligenceCount; i++)
                Container(
                  width: i == sectionIndex ? 12 : 9,
                  height: i == sectionIndex ? 12 : 9,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: i < sectionIndex
                        ? tc.heading
                        : (i == sectionIndex
                            ? tc.heading.withValues(alpha: 0.85)
                            : tc.heading.withValues(alpha: 0.28)),
                    shape: BoxShape.circle,
                    border: i == sectionIndex
                        ? Border.all(
                            color: tc.heading.withValues(alpha: 0.4),
                            width: 2,
                          )
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Section ${sectionIndex + 1} of $kIntelligenceCount',
            style: TextStyle(
              color: tc.heading.withValues(alpha: 0.78),
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),

          const Spacer(),

          // Hero — emoji + name + 1-line description.
          Text(info.emoji, style: const TextStyle(fontSize: 78)),
          const SizedBox(height: 14),
          Text(
            info.name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              info.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: tc.heading.withValues(alpha: 0.92),
                fontSize: 15,
                height: 1.45,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              isFirst
                  ? "Six quick statements coming up — there's no right answer."
                  : "Nice work — keep going! Six more for ${info.name.toLowerCase()}.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: tc.heading.withValues(alpha: 0.85),
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ),

          const Spacer(),

          Row(
            children: [
              if (canGoBack)
                Expanded(
                  child: OutlinedButton(
                    onPressed: onBack,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: tc.heading,
                      side:
                          BorderSide(color: tc.heading.withValues(alpha: 0.5)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Back'),
                  ),
                ),
              if (canGoBack) const SizedBox(width: 10),
              Expanded(
                flex: canGoBack ? 1 : 2,
                child: FilledButton.icon(
                  onPressed: onContinue,
                  icon: const Icon(Icons.chevron_right_rounded),
                  label: Text(isFirst ? 'Begin' : 'Continue'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Item ─────────────────────────────────────────────────────────────────
class _ItemView extends StatelessWidget {
  const _ItemView({
    super.key,
    required this.item,
    required this.intelligence,
    required this.itemIndexInSection,
    required this.flatIndex,
    required this.response,
    required this.onPick,
    required this.onBack,
    required this.onNext,
  });

  final AssessmentItem item;
  final IntelligenceInfo intelligence;
  final int itemIndexInSection;
  final int flatIndex;
  final LikertResponse? response;
  final ValueChanged<LikertResponse> onPick;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final totalItems = kIntelligenceCount * kItemsPerIntelligence;
    final overallProgress = (flatIndex + 1) / totalItems;
    final answered = response != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        children: [
          // Progress strip (always visible).
          Row(
            children: [
              Text(intelligence.emoji, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  intelligence.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: tc.heading,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              Text(
                '${itemIndexInSection + 1} / $kItemsPerIntelligence',
                style: TextStyle(
                  color: tc.heading.withValues(alpha: 0.78),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: overallProgress,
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
                      'How much is this like you?',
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
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(color: tc.heading, height: 1.25),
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
              const SizedBox(width: 10),
              Expanded(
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
      label: 'Not like me at all',
      icon: Icons.sentiment_very_dissatisfied_rounded,
      colorEndpoint: _Endpoint.error,
    ),
    _LikertOption(
      response: LikertResponse.disagree,
      label: 'Mostly not like me',
      icon: Icons.sentiment_dissatisfied_rounded,
      colorEndpoint: _Endpoint.errorSoft,
    ),
    _LikertOption(
      response: LikertResponse.neutral,
      label: 'Somewhat like me',
      icon: Icons.sentiment_neutral_rounded,
      colorEndpoint: _Endpoint.neutral,
    ),
    _LikertOption(
      response: LikertResponse.agree,
      label: 'Mostly like me',
      icon: Icons.sentiment_satisfied_rounded,
      colorEndpoint: _Endpoint.successSoft,
    ),
    _LikertOption(
      response: LikertResponse.stronglyAgree,
      label: 'Very much like me',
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

// ── Wrap (completion celebration) ─────────────────────────────────────────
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
              "All eight done — let's see your map.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ],
      ),
    );
  }
}
