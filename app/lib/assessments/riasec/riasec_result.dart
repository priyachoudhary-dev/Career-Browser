import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../data/profession.dart';
import '../../data/profession_repository.dart';
import '../../screens/detail_screen.dart';
import '../../theme/app_theme.dart';
import 'riasec_items.dart';
import 'riasec_scoring.dart';

/// Encouraging visualisation of a completed RIASEC quiz. Shows the Holland
/// code hero, a bar chart of all six scales, and a horizontal carousel of
/// the best-matched professions from the catalog.
class RiasecResult extends StatefulWidget {
  const RiasecResult({
    super.key,
    required this.scores,
    required this.onRetake,
  });

  final RiasecScores scores;
  final VoidCallback onRetake;

  @override
  State<RiasecResult> createState() => _RiasecResultState();
}

class _RiasecResultState extends State<RiasecResult> {
  late Future<List<Profession>> _matchesFuture;

  @override
  void initState() {
    super.initState();
    _matchesFuture = _loadMatches();
  }

  Future<List<Profession>> _loadMatches() async {
    try {
      final all = await ProfessionRepository.instance
          .listProfessions(shuffled: false);
      return topProfessionsForUser(all, widget.scores, topN: 8);
    } catch (_) {
      return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Hero(scores: widget.scores),
            const SizedBox(height: 24),
            Text(
              'Your six scales',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Higher bars are the work flavours that pulled you in most.',
              style: TextStyle(
                color: tc.heading.withValues(alpha: 0.8),
                fontSize: 13.5,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            _ScalesChart(scores: widget.scores),
            const SizedBox(height: 28),
            Text(
              'Careers that fit your profile',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'From our catalog \u2014 weighted toward your top three.',
              style: TextStyle(
                color: tc.heading.withValues(alpha: 0.8),
                fontSize: 13.5,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 240,
              child: FutureBuilder<List<Profession>>(
                future: _matchesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final matches = snapshot.data ?? const [];
                  if (matches.isEmpty) {
                    return _EmptyMatches(
                      onRetry: () => setState(() {
                        _matchesFuture = _loadMatches();
                      }),
                    );
                  }
                  return ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: matches.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, i) => _ProfessionMatchCard(
                      profession: matches[i],
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => DetailScreen(seed: matches[i]),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: widget.onRetake,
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
}

// ── Hero — big Holland code + dominant type name ──────────────────────

class _Hero extends StatelessWidget {
  const _Hero({required this.scores});
  final RiasecScores scores;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final code = scores.hollandCode;
    final dominant = riasecScaleOf(code[0]);
    final top = code.split('').map(riasecScaleOf).toList();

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
            'YOUR HOLLAND CODE',
            style: TextStyle(
              color: tc.cardBackAccent,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.6,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < top.length; i++) ...[
                _CodeLetter(scale: top[i], emphasis: i == 0),
                if (i < top.length - 1) const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'You\u2019re mostly a ${dominant.friendlyName.toLowerCase()}.',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: tc.cardBackHeading,
                  height: 1.15,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            dominant.description,
            style: TextStyle(
              color: tc.cardBackBody.withValues(alpha: 0.9),
              fontSize: 14.5,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final s in top)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: s.color.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: s.color.withValues(alpha: 0.5),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(s.icon, size: 14, color: tc.cardBackHeading),
                      const SizedBox(width: 6),
                      Text(
                        '${s.name} \u00B7 ${s.friendlyName}',
                        style: TextStyle(
                          color: tc.cardBackHeading,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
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

class _CodeLetter extends StatelessWidget {
  const _CodeLetter({required this.scale, required this.emphasis});
  final RiasecScale scale;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Container(
      width: emphasis ? 78 : 62,
      height: emphasis ? 86 : 70,
      decoration: BoxDecoration(
        color: scale.color.withValues(alpha: emphasis ? 0.95 : 0.85),
        borderRadius: BorderRadius.circular(16),
        boxShadow: emphasis
            ? [
                BoxShadow(
                  color: scale.color.withValues(alpha: 0.4),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        scale.letter,
        style: TextStyle(
          color: tc.cardBackHeading,
          fontSize: emphasis ? 52 : 38,
          fontWeight: FontWeight.w800,
          height: 1.0,
        ),
      ),
    );
  }
}

// ── Bar chart of all six scales ───────────────────────────────────────

class _ScalesChart extends StatefulWidget {
  const _ScalesChart({required this.scores});
  final RiasecScores scores;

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
    // Ordered by descending score so the eye finds the top scales first.
    final ordered = [...kRiasecScales]
      ..sort((a, b) => widget.scores[b.letter].compareTo(widget.scores[a.letter]));

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 6),
      decoration: BoxDecoration(
        color: tc.cardBackBg,
        borderRadius: BorderRadius.circular(tokens.shape.radiusLarge * 0.55),
      ),
      child: AnimatedBuilder(
        animation: _anim,
        builder: (context, _) {
          return Column(
            children: [
              for (final s in ordered)
                _BarRow(
                  scale: s,
                  score: widget.scores[s.letter],
                  maxScore: RiasecScores.maxPerScale,
                  progress: _anim.value,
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
    required this.scale,
    required this.score,
    required this.maxScore,
    required this.progress,
  });

  final RiasecScale scale;
  final int score;
  final int maxScore;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final fraction = (score / maxScore).clamp(0.0, 1.0) * progress;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: scale.color.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(scale.icon, size: 16, color: tc.cardBackHeading),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${scale.friendlyName} (${scale.name})',
                  style: TextStyle(
                    color: tc.cardBackHeading,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '$score / $maxScore',
                style: TextStyle(
                  color: tc.cardBackBody,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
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
                          scale.color.withValues(alpha: 0.85),
                          scale.color,
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 4),
          Text(
            scale.tagline,
            style: TextStyle(
              color: tc.cardBackBody,
              fontSize: 11.5,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Profession match card ─────────────────────────────────────────────

class _ProfessionMatchCard extends StatelessWidget {
  const _ProfessionMatchCard({required this.profession, required this.onTap});

  final Profession profession;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final radius = tokens.shape.radiusLarge * 0.5;
    final poster = profession.resolvedPosterUrl;
    return SizedBox(
      width: 160,
      child: Material(
        color: tc.cardBackBg,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 4 / 3,
                child: (poster ?? '').isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: poster!,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => _EmojiFallback(
                          emoji: profession.emoji,
                        ),
                        errorWidget: (_, _, _) => _EmojiFallback(
                          emoji: profession.emoji,
                        ),
                      )
                    : _EmojiFallback(emoji: profession.emoji),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profession.name,
                      style: TextStyle(
                        color: tc.cardBackHeading,
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        height: 1.25,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      profession.category,
                      style: TextStyle(
                        color: tc.cardBackBody,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmojiFallback extends StatelessWidget {
  const _EmojiFallback({required this.emoji});
  final String emoji;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [tc.appBackgroundSoft, tc.appBackground],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Text(emoji, style: const TextStyle(fontSize: 48)),
    );
  }
}

class _EmptyMatches extends StatelessWidget {
  const _EmptyMatches({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tc.cardBackBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_outlined, color: tc.cardBackHeading),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "Couldn\u2019t load matching careers right now.",
              style: TextStyle(
                color: tc.cardBackHeading,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
