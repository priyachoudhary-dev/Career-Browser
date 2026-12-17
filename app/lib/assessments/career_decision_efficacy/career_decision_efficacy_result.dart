import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'career_decision_efficacy_items.dart';
import 'career_decision_efficacy_scoring.dart';

/// Encouraging result page: big total, animated subscale bars, a positive
/// narrative for the user's strongest area and a "next easy step" for
/// the growth area, plus 2-3 concrete actions to take this week.
class CareerDecisionEfficacyResult extends StatelessWidget {
  const CareerDecisionEfficacyResult({
    super.key,
    required this.scores,
    required this.onSaveAndContinue,
    required this.onRetake,
  });

  final CdmseScores scores;
  final VoidCallback onSaveAndContinue;
  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final strongMeta = kCdmseMeta[scores.strongest]!;
    final growthMeta = kCdmseMeta[scores.growthArea]!;
    final balanced = scores.strongest == scores.growthArea;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Hero(scores: scores),
            const SizedBox(height: 24),
            Text(
              'Your five confidence skills',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Higher bars are where you already feel solid.',
              style: TextStyle(
                color: tc.heading.withValues(alpha: 0.8),
                fontSize: 13.5,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            _ScalesChart(scores: scores),
            const SizedBox(height: 24),
            _NarrativeCard(
              kicker: balanced ? 'A BALANCED PROFILE' : 'YOUR STRONGEST',
              title: balanced
                  ? 'Your skills are evenly matched.'
                  : strongMeta.shortName,
              emoji: balanced ? '\u2696\uFE0F' : strongMeta.emoji,
              body: balanced
                  ? "Nothing's pulling far ahead or far behind \u2014 you "
                      'have a steady, well-rounded base. Keep moving '
                      'forward on whichever area feels most useful right '
                      'now.'
                  : strongMeta.strongLine,
            ),
            if (!balanced) ...[
              const SizedBox(height: 12),
              _NarrativeCard(
                kicker: 'YOUR EASIEST NEXT STEP',
                title: growthMeta.shortName,
                emoji: growthMeta.emoji,
                body: growthMeta.growthLine,
              ),
            ],
            const SizedBox(height: 24),
            Text(
              balanced ? 'Try this week' : 'Try this week',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              balanced
                  ? "Pick one or two — small actions on whichever area "
                      'feels alive today.'
                  : '2-3 small actions to grow your '
                      '${growthMeta.shortName.toLowerCase()}.',
              style: TextStyle(
                color: tc.heading.withValues(alpha: 0.8),
                fontSize: 13.5,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            _ActionsCard(
              actions: balanced
                  ? _balancedActions()
                  : growthMeta.nextActions,
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onSaveAndContinue,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Save and continue'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onRetake,
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Retake the quiz'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: tc.heading,
                  side: BorderSide(
                    color: tc.heading.withValues(alpha: 0.5),
                    width: 1.2,
                  ),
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
    );
  }

  /// Fallback actions when strongest == growth-area (all five subscales
  /// scored identically — rare but possible).
  List<String> _balancedActions() => const [
        'Pick three careers you find interesting and read a "day in the '
            'life" article for each',
        'Write down the next 3 concrete steps toward one of them',
        'Tell one person out loud what you are exploring',
      ];
}

// ── Hero — big total + band ─────────────────────────────────────────────

class _Hero extends StatelessWidget {
  const _Hero({required this.scores});
  final CdmseScores scores;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
      decoration: BoxDecoration(
        color: tc.cardBackBg,
        borderRadius: BorderRadius.circular(tokens.shape.radiusLarge * 0.7),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR CAREER CONFIDENCE',
            style: TextStyle(
              color: tc.cardBackAccent,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.6,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${scores.total}',
                style: TextStyle(
                  color: tc.cardBackHeading,
                  fontSize: 72,
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                  letterSpacing: -2,
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  '/ 100',
                  style: TextStyle(
                    color: tc.cardBackBody.withValues(alpha: 0.75),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            scores.band,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: tc.cardBackHeading,
                  height: 1.1,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            _bandBlurb(scores.band),
            style: TextStyle(
              color: tc.cardBackBody.withValues(alpha: 0.9),
              fontSize: 14.5,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }

  String _bandBlurb(String band) {
    switch (band) {
      case 'Just exploring':
        return "You're at the very start \u2014 and that is a completely "
            'fine place to be. Every confident decider was once exactly '
            'here. Keep going, one small step at a time.';
      case 'Getting clearer':
        return "Things are starting to come into focus. You know some of "
            'what you want \u2014 the next stretch is about turning that '
            'into a real direction.';
      case 'Plan-ready':
        return "You're ready to start moving with intent. You know "
            'yourself, you can find things out, and you can pick. Now is '
            'the time to plan and act.';
      case 'Confident decider':
        return "You're remarkably clear on what you want and how to get "
            'there. Trust this momentum \u2014 the next move is doing, '
            'not deciding.';
      default:
        return '';
    }
  }
}

// ── Subscale bars ───────────────────────────────────────────────────────

class _ScalesChart extends StatefulWidget {
  const _ScalesChart({required this.scores});
  final CdmseScores scores;

  @override
  State<_ScalesChart> createState() => _ScalesChartState();
}

class _ScalesChartState extends State<_ScalesChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _anim = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final ordered = [...CdmseSubscale.displayOrder]
      ..sort((a, b) => widget.scores[b].compareTo(widget.scores[a]));

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 8),
      decoration: BoxDecoration(
        color: tc.cardBackBg,
        borderRadius: BorderRadius.circular(tokens.shape.radiusLarge * 0.55),
      ),
      child: AnimatedBuilder(
        animation: _anim,
        builder: (context, _) {
          return Column(
            children: [
              for (final sid in ordered)
                _BarRow(
                  meta: kCdmseMeta[sid]!,
                  score: widget.scores[sid],
                  progress: _anim.value,
                  isStrong: sid == widget.scores.strongest,
                  isGrowth: sid == widget.scores.growthArea
                      && widget.scores.strongest != widget.scores.growthArea,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.meta,
    required this.score,
    required this.progress,
    required this.isStrong,
    required this.isGrowth,
  });

  final CdmseSubscaleMeta meta;
  final int score;
  final double progress;
  final bool isStrong;
  final bool isGrowth;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final fraction = (score / 100).clamp(0.0, 1.0) * progress;
    final accent = isStrong
        ? tc.success
        : (isGrowth ? tc.cardBackAccent : tc.cardBackBody);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(meta.emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  meta.shortName,
                  style: TextStyle(
                    color: tc.cardBackHeading,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isStrong)
                _Pill(label: 'STRONGEST', color: tc.success, fg: tc.cardSurface),
              if (isGrowth) ...[
                if (!isStrong) const SizedBox(width: 0),
                _Pill(
                  label: 'NEXT STEP',
                  color: tc.cardBackAccent,
                  fg: tc.cardBackBody,
                ),
              ],
              const SizedBox(width: 8),
              Text(
                '$score',
                style: TextStyle(
                  color: tc.cardBackBody.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LayoutBuilder(builder: (context, c) {
              final w = c.maxWidth;
              return Stack(
                children: [
                  Container(
                    height: 10,
                    width: w,
                    color: tc.cardBackBody.withValues(alpha: 0.12),
                  ),
                  Container(
                    height: 10,
                    width: w * fraction,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          accent.withValues(alpha: 0.75),
                          accent,
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color, required this.fg});
  final String label;
  final Color color;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 8.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

// ── Narrative cards (strongest / growth) ───────────────────────────────

class _NarrativeCard extends StatelessWidget {
  const _NarrativeCard({
    required this.kicker,
    required this.title,
    required this.emoji,
    required this.body,
  });

  final String kicker;
  final String title;
  final String emoji;
  final String body;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: tc.cardBackBg,
        borderRadius: BorderRadius.circular(tokens.shape.radiusLarge * 0.55),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            kicker,
            style: TextStyle(
              color: tc.cardBackAccent,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: tc.cardBackHeading,
                        height: 1.2,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: TextStyle(
              color: tc.cardBackBody.withValues(alpha: 0.9),
              fontSize: 14,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Actions list ───────────────────────────────────────────────────────

class _ActionsCard extends StatelessWidget {
  const _ActionsCard({required this.actions});
  final List<String> actions;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: tc.cardBackBg,
        borderRadius: BorderRadius.circular(tokens.shape.radiusLarge * 0.55),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < actions.length; i++) ...[
            _ActionRow(index: i + 1, text: actions[i]),
            if (i < actions.length - 1)
              Divider(
                color: tc.cardBackBody.withValues(alpha: 0.12),
                height: 14,
                thickness: 1,
              ),
          ],
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.index, required this.text});
  final int index;
  final String text;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: tc.cardBackAccent.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            '$index',
            style: TextStyle(
              color: tc.cardBackAccent,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              text,
              style: TextStyle(
                color: tc.cardBackBody.withValues(alpha: 0.92),
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
