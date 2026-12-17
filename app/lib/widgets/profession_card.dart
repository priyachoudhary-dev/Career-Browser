import 'package:cached_network_image/cached_network_image.dart';
import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';

import '../data/profession.dart';
import '../theme/app_theme.dart';

/// Tap-to-flip card for the swipe deck.
///
/// Front: AI-generated poster (or warm gradient fallback) + name + category.
/// Back:  "What we do?" paragraph + 4-6 high-level responsibilities + Explore.
class ProfessionFlipCard extends StatelessWidget {
  const ProfessionFlipCard({
    super.key,
    required this.profession,
    required this.onExplore,
  });

  final Profession profession;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return FlipCard(
      direction: FlipDirection.HORIZONTAL,
      speed: 380,
      front: _Front(profession: profession),
      back: _Back(profession: profession, onExplore: onExplore),
    );
  }
}

// ── FRONT ─────────────────────────────────────────────────────────────────
class _Front extends StatelessWidget {
  const _Front({required this.profession});

  final Profession profession;

  static const List<List<Color>> _palette = [
    [Color(0xFFFFD1A1), Color(0xFFFFA177)],
    [Color(0xFFA1C4FD), Color(0xFFC2E9FB)],
    [Color(0xFFFBC7E5), Color(0xFFFFA8C2)],
    [Color(0xFFB8F2E6), Color(0xFFAED9E0)],
    [Color(0xFFE0C3FC), Color(0xFF8EC5FC)],
    [Color(0xFFFCEFA1), Color(0xFFFFB199)],
    [Color(0xFFC7F0DB), Color(0xFFB5EAEA)],
    [Color(0xFFFFD3A5), Color(0xFFFD6585)],
  ];

  List<Color> _colorFor(String slug) {
    final h = slug.codeUnits.fold<int>(0, (a, b) => a + b);
    return _palette[h % _palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final radius = tokens.shape.radiusLarge;
    final colors = _colorFor(profession.slug);
    final posterUrl = profession.resolvedPosterUrl;
    final hasPoster = (posterUrl ?? '').isNotEmpty;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasPoster)
              CachedNetworkImage(
                imageUrl: posterUrl!,
                fit: BoxFit.cover,
                placeholder: (context, url) => _GradientFallback(
                  colors: colors,
                  emoji: profession.emoji,
                ),
                errorWidget: (context, url, error) => _GradientFallback(
                  colors: colors,
                  emoji: profession.emoji,
                ),
                fadeInDuration: const Duration(milliseconds: 350),
              )
            else
              _GradientFallback(colors: colors, emoji: profession.emoji),

            // Bottom gradient scrim for readable text on busy posters.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Color(0x44000000),
                    Color(0xCC000000),
                  ],
                  stops: [0.0, 0.55, 1.0],
                ),
              ),
            ),

            // Foreground text — uses admin-controlled cardFrontHeading.
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CategoryChip(text: profession.category),
                  const Spacer(),
                  Text(
                    profession.name,
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          color: tc.cardFrontHeading,
                          height: 1.05,
                          shadows: const [
                            Shadow(blurRadius: 12, color: Colors.black54),
                          ],
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.touch_app_outlined,
                          size: 18,
                          color: tc.cardFrontHeading.withValues(alpha: 0.85)),
                      const SizedBox(width: 6),
                      Text(
                        'Tap to flip',
                        style: TextStyle(
                          color: tc.cardFrontHeading.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.swipe_outlined,
                          size: 18,
                          color: tc.cardFrontHeading.withValues(alpha: 0.85)),
                      const SizedBox(width: 6),
                      Text(
                        'Swipe for next',
                        style: TextStyle(
                          color: tc.cardFrontHeading.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GradientFallback extends StatelessWidget {
  const _GradientFallback({required this.colors, required this.emoji});
  final List<Color> colors;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Text(emoji, style: const TextStyle(fontSize: 140)),
    );
  }
}

// ── BACK ──────────────────────────────────────────────────────────────────
class _Back extends StatelessWidget {
  const _Back({required this.profession, required this.onExplore});

  final Profession profession;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final radius = tokens.shape.radiusLarge;
    final responsibilities = profession.responsibilities ?? const [];
    final whatTheyDo = profession.whatTheyDo;

    final headingStyle = Theme.of(context).textTheme.titleLarge?.copyWith(
          color: tc.cardBackHeading,
        );

    // Container provides the rounded background + drop shadow; ClipRRect
    // sits inside so the scrollable body can never paint outside the rounded
    // card (and therefore can never bleed into the action-button row below
    // the swiper).
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: tc.cardBackBg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(profession.emoji, style: const TextStyle(fontSize: 36)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profession.name,
                          style: headingStyle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          profession.category,
                          style: TextStyle(
                            color: tc.bodyOnPrimary.withValues(alpha: 0.70),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Single scrollable body — keeps headings, paragraph, and bullets
              // together so a long "What we do" can't squeeze the bullets to
              // zero height (which previously caused the Explore button to
              // crowd up against the swiper's action row).
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('What we do?',
                          style: TextStyle(
                              color: tc.cardBackAccent,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                              fontSize: 12)),
                      const SizedBox(height: 6),
                      Text(
                        whatTheyDo ?? (profession.shortHint ?? ''),
                        style: TextStyle(
                          fontSize: 14.5,
                          height: 1.45,
                          color: tc.bodyOnPrimary.withValues(alpha: 0.88),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text('Day-to-day responsibilities',
                          style: TextStyle(
                              color: tc.cardBackAccent,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                              fontSize: 12)),
                      const SizedBox(height: 6),
                      if (responsibilities.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4, bottom: 4),
                          child: Text(
                            'No responsibilities listed.',
                            style: TextStyle(
                              color: tc.bodyOnPrimary.withValues(alpha: 0.60),
                            ),
                          ),
                        )
                      else
                        ...List.generate(responsibilities.length, (i) {
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: i == responsibilities.length - 1 ? 0 : 6,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.only(top: 7, right: 8),
                                  child: Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: tc.cardBackAccent,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    responsibilities[i],
                                    style: TextStyle(
                                      fontSize: 14,
                                      height: 1.4,
                                      fontWeight: FontWeight.w500,
                                      color: tc.bodyOnPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onExplore,
                  icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                  label: const Text('Explore'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: tc.cardFrontHeading.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: tc.cardFrontHeading,
          fontWeight: FontWeight.w700,
          fontSize: 12,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
