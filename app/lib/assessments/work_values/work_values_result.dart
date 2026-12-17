import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import 'work_values_items.dart';
import 'work_values_scoring.dart';

/// Result page for a completed Work Values quiz.
///
/// Layout:
///   1. Top-3 hero with one big tile + two supporting tiles (each shows
///      the value's emoji, name, and a 0–100 score).
///   2. Bar chart of all six values.
///   3. Career-hint card with one short line per top value.
///   4. "Less crucial for you" footer note.
///   5. Save-and-continue CTA.
class WorkValuesResult extends StatefulWidget {
  const WorkValuesResult({
    super.key,
    required this.scores,
    required this.headline,
    required this.subtitle,
    required this.onRetake,
    required this.onDone,
  });

  final WorkValueScores scores;
  final String headline;
  final String subtitle;
  final VoidCallback onRetake;
  final VoidCallback onDone;

  @override
  State<WorkValuesResult> createState() => _WorkValuesResultState();
}

class _WorkValuesResultState extends State<WorkValuesResult>
    with SingleTickerProviderStateMixin {
  late final AnimationController _barsCtrl;

  @override
  void initState() {
    super.initState();
    _barsCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _barsCtrl.forward();
      HapticFeedback.lightImpact();
    });
  }

  @override
  void dispose() {
    _barsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final tt = Theme.of(context).textTheme;

    final top3 = widget.scores.top3;
    final bottom = workValueOf(widget.scores.bottom1);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            widget.headline,
            style: tt.displaySmall?.copyWith(color: tc.heading),
          ),
          const SizedBox(height: 6),
          Text(
            widget.subtitle,
            style: tt.titleMedium?.copyWith(
              color: tc.heading.withValues(alpha: 0.85),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 22),

          _Top3Hero(scores: widget.scores, ids: top3),
          const SizedBox(height: 24),

          Text('All six values', style: tt.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Higher bars = the things that matter most to you in a job.',
            style: TextStyle(
              color: tc.heading.withValues(alpha: 0.8),
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          _ValueBars(scores: widget.scores, progress: _barsCtrl),
          const SizedBox(height: 24),

          _CareerHints(scores: widget.scores, ids: top3),
          const SizedBox(height: 16),

          _LessCrucialCard(scale: bottom),
          const SizedBox(height: 24),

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
          const SizedBox(height: 16),
          Text(
            'Scores are a 0\u2013100 rescale of your importance ratings, '
            'meant for self-reflection \u2014 not a clinical norm.',
            textAlign: TextAlign.center,
            style: tt.bodySmall?.copyWith(
              color: tc.heading.withValues(alpha: 0.55),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Top-3 hero card ────────────────────────────────────────────────────

class _Top3Hero extends StatelessWidget {
  const _Top3Hero({required this.scores, required this.ids});
  final WorkValueScores scores;
  final List<String> ids;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final lead = workValueOf(ids[0]);
    final supporters = ids.skip(1).map(workValueOf).toList();

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: tc.cardBackBg,
        borderRadius: BorderRadius.circular(tokens.shape.radiusLarge * 0.7),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR TOP 3 DRIVERS',
            style: TextStyle(
              color: tc.cardBackAccent,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.6,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 12),
          _LeadDriver(scale: lead, score: scores[lead.id]),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < supporters.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: _SupportingDriver(
                    scale: supporters[i],
                    score: scores[supporters[i].id],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Text(
            lead.description,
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

class _LeadDriver extends StatelessWidget {
  const _LeadDriver({required this.scale, required this.score});
  final WorkValueScale scale;
  final int score;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: scale.color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scale.color.withValues(alpha: 0.55),
          width: 1.4,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: scale.color.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: scale.color.withValues(alpha: 0.45),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(scale.emoji, style: const TextStyle(fontSize: 30)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  scale.name,
                  style: TextStyle(
                    color: tc.cardBackHeading,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  scale.tagline,
                  style: TextStyle(
                    color: tc.cardBackBody.withValues(alpha: 0.85),
                    fontSize: 12.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$score',
            style: TextStyle(
              color: tc.cardBackHeading,
              fontWeight: FontWeight.w800,
              fontSize: 30,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportingDriver extends StatelessWidget {
  const _SupportingDriver({required this.scale, required this.score});
  final WorkValueScale scale;
  final int score;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: scale.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: scale.color.withValues(alpha: 0.4),
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(scale.emoji, style: const TextStyle(fontSize: 20)),
              const Spacer(),
              Text(
                '$score',
                style: TextStyle(
                  color: tc.cardBackHeading,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  height: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            scale.name,
            style: TextStyle(
              color: tc.cardBackHeading,
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
              height: 1.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ── 6-bar chart ────────────────────────────────────────────────────────

class _ValueBars extends StatelessWidget {
  const _ValueBars({required this.scores, required this.progress});
  final WorkValueScores scores;
  final AnimationController progress;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;

    final ordered = [...kWorkValueScales]
      ..sort((a, b) => scores[b.id].compareTo(scores[a.id]));

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      decoration: BoxDecoration(
        color: tc.cardBackBg,
        borderRadius: BorderRadius.circular(tokens.shape.radiusLarge * 0.55),
      ),
      child: Column(
        children: [
          for (final s in ordered)
            _BarRow(
              scale: s,
              score: scores[s.id],
              progress: progress,
            ),
        ],
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.scale,
    required this.score,
    required this.progress,
  });

  final WorkValueScale scale;
  final int score;
  final AnimationController progress;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(scale.emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  scale.name,
                  style: TextStyle(
                    color: tc.cardBackHeading,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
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
          AnimatedBuilder(
            animation: progress,
            builder: (context, _) {
              final fraction = (score / 100.0) * progress.value;
              return ClipRRect(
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
                        width: w * fraction.clamp(0.0, 1.0),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              scale.color.withValues(alpha: 0.85),
                              scale.color,
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ── Career-hint card ───────────────────────────────────────────────────

class _CareerHints extends StatelessWidget {
  const _CareerHints({required this.scores, required this.ids});
  final WorkValueScores scores;
  final List<String> ids;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final tt = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded,
                  size: 18, color: tc.appBackgroundDeep),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'What this might mean for your career',
                  style: tt.titleMedium?.copyWith(color: tc.bodyOnPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final id in ids)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _HintRow(scale: workValueOf(id)),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Gentle suggestions \u2014 your interests and skills matter '
              'just as much. Explore widely!',
              style: tt.bodySmall?.copyWith(
                color: tc.bodyOnPrimary.withValues(alpha: 0.6),
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HintRow extends StatelessWidget {
  const _HintRow({required this.scale});
  final WorkValueScale scale;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2, right: 10),
          child: Text(scale.emoji, style: const TextStyle(fontSize: 18)),
        ),
        Expanded(
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${scale.name}. ',
                  style: TextStyle(
                    color: tc.bodyOnPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    height: 1.45,
                  ),
                ),
                TextSpan(
                  text: scale.careerHint,
                  style: TextStyle(
                    color: tc.bodyOnPrimary.withValues(alpha: 0.92),
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Less-crucial footer ────────────────────────────────────────────────

class _LessCrucialCard extends StatelessWidget {
  const _LessCrucialCard({required this.scale});
  final WorkValueScale scale;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: tc.cardBackAccent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: tc.heading.withValues(alpha: 0.18),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(scale.emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Easier to compromise on: ${scale.name}',
                  style: TextStyle(
                    color: tc.heading,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  scale.lessCrucialHint,
                  style: TextStyle(
                    color: tc.heading.withValues(alpha: 0.85),
                    fontSize: 13,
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
