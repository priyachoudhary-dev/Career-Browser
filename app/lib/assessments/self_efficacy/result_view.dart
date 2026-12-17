import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import 'self_efficacy_scoring.dart';

/// Result page for a completed GSE quiz.
///
/// Anatomy:
///   • Big animated 0–100 number with the band label as a headline.
///   • 2–3 sentence interpretation reframing the score in a career
///     context, reminding the user it is a state and not a trait.
///   • Three actionable Bandura-sourced suggestions (mastery / role
///     models / self-talk).
///   • "Save and continue" CTA that closes the assessment.
class SelfEfficacyResultView extends StatefulWidget {
  const SelfEfficacyResultView({
    super.key,
    required this.result,
    required this.onRetake,
    required this.onDone,
  });

  final SelfEfficacyResult result;
  final VoidCallback onRetake;
  final VoidCallback onDone;

  @override
  State<SelfEfficacyResultView> createState() => _SelfEfficacyResultViewState();
}

class _SelfEfficacyResultViewState extends State<SelfEfficacyResultView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _numberCurve;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _numberCurve = CurvedAnimation(
      parent: _ctrl,
      curve: Curves.easeOutCubic,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ctrl.forward();
      HapticFeedback.mediumImpact();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final text = Theme.of(context).textTheme;
    final r = widget.result;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          // ── Big number + band ─────────────────────────────────────────
          Center(
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
              decoration: BoxDecoration(
                color: tc.cardSurface,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'Self-efficacy',
                    style: TextStyle(
                      color: tc.bodyOnPrimary.withValues(alpha: 0.72),
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  AnimatedBuilder(
                    animation: _numberCurve,
                    builder: (context, _) {
                      final shown = (r.normalised * _numberCurve.value)
                          .round()
                          .clamp(0, r.normalised);
                      return RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '$shown',
                              style: TextStyle(
                                color: tc.appBackgroundDeep,
                                fontWeight: FontWeight.w800,
                                fontSize: 84,
                                height: 1,
                                letterSpacing: -2,
                              ),
                            ),
                            TextSpan(
                              text: ' / 100',
                              style: TextStyle(
                                color: tc.bodyOnPrimary
                                    .withValues(alpha: 0.72),
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                  Text(
                    r.band,
                    style: text.headlineSmall?.copyWith(
                      color: tc.bodyOnPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ScoreTrack(normalised: r.normalised, progress: _ctrl),
                  const SizedBox(height: 10),
                  Text(
                    'Raw GSE score: ${r.raw} / 40',
                    style: TextStyle(
                      color: tc.bodyOnPrimary.withValues(alpha: 0.72),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          // ── Interpretation ────────────────────────────────────────────
          Text(
            'What this means',
            style: text.titleLarge?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 8),
          Text(
            interpretationFor(r.band),
            style: text.bodyLarge?.copyWith(
              color: tc.heading,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),

          // ── Three growth suggestions ──────────────────────────────────
          Text(
            'Three ways to grow it',
            style: text.titleLarge?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 4),
          Text(
            "Confidence is a state, not a trait — Bandura's research "
            'points to three reliable ways to build it:',
            style: text.bodyMedium?.copyWith(
              color: tc.heading.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 14),
          for (final s in kSelfEfficacySuggestions)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _SuggestionCard(suggestion: s),
            ),

          const SizedBox(height: 12),

          // ── Footer CTAs ───────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: widget.onRetake,
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Retake'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: tc.heading,
                    side: BorderSide(
                      color: tc.heading.withValues(alpha: 0.55),
                      width: 1.4,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: widget.onDone,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Save and continue'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Schwarzer & Jerusalem (1995). General Self-Efficacy Scale. '
            'Reflective tool, not a clinical assessment.',
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(
              color: tc.heading.withValues(alpha: 0.55),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

/// A 0–100 progress bar that animates from empty to the actual score.
class _ScoreTrack extends StatelessWidget {
  const _ScoreTrack({required this.normalised, required this.progress});

  final int normalised;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        final fill = (normalised / 100.0) * progress.value;
        return LayoutBuilder(
          builder: (context, constraints) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 12,
                width: double.infinity,
                color: tc.bodyOnPrimary.withValues(alpha: 0.10),
                alignment: Alignment.centerLeft,
                child: Container(
                  height: 12,
                  width: constraints.maxWidth * fill,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [tc.appBackgroundDeep, tc.appBackground],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.suggestion});
  final SelfEfficacySuggestion suggestion;

  IconData get _icon {
    switch (suggestion.icon) {
      case SuggestionIcon.mastery:
        return Icons.local_fire_department_rounded;
      case SuggestionIcon.roleModel:
        return Icons.groups_rounded;
      case SuggestionIcon.selfTalk:
        return Icons.chat_bubble_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: tc.cardSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tc.appBackgroundDeep.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_icon, color: tc.appBackgroundDeep, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  suggestion.title,
                  style: text.titleMedium?.copyWith(
                    color: tc.bodyOnPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  suggestion.body,
                  style: TextStyle(
                    color: tc.bodyOnPrimary.withValues(alpha: 0.85),
                    fontSize: 13.5,
                    height: 1.45,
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
