import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../data/profession.dart';
import '../../theme/app_theme.dart';

/// Side-by-side comparison of up to 3 professions. Purely in-memory; the
/// list is passed in at push time. The user can remove a column with the
/// X icon. Call sites should snackbar if they try to push more than [maxItems]
/// — [push] also defensively caps the list.
class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key, required this.initial});

  /// Maximum columns shown side-by-side.
  static const int maxItems = 3;

  /// Professions to compare, in display order (max [maxItems]).
  final List<Profession> initial;

  /// Convenience helper for callers (search-screen, detail-screen) to push
  /// the compare screen with an arbitrary list. Caps at [maxItems].
  static Future<void> push(BuildContext context, List<Profession> items) {
    final capped =
        items.length > maxItems ? items.sublist(0, maxItems) : items;
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CompareScreen(initial: capped)),
    );
  }

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  late List<Profession> _items;

  @override
  void initState() {
    super.initState();
    _items = List.of(widget.initial);
  }

  void _remove(Profession p) {
    setState(() => _items.removeWhere((e) => e.slug == p.slug));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_items.isEmpty
            ? 'Compare'
            : 'Compare (${_items.length})'),
      ),
      body: SafeArea(
        child: _items.isEmpty
            ? const _EmptyState()
            : _CompareBody(items: _items, onRemove: _remove),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.compare_arrows_rounded, size: 56, color: tc.heading),
            const SizedBox(height: 14),
            Text(
              'Nothing to compare yet',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              "Long-press a search result and choose 'Add to compare' to start.",
              style: TextStyle(
                color: tc.heading.withValues(alpha: 0.85),
                height: 1.45,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _CompareBody extends StatelessWidget {
  const _CompareBody({required this.items, required this.onRemove});

  final List<Profession> items;
  final void Function(Profession) onRemove;

  static const double _colWidth = 260;
  static const double _gap = 12;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth - 24;
        final neededForAll =
            items.length * _colWidth + (items.length - 1) * _gap;
        final fits = neededForAll <= available;
        final effectiveWidth = fits
            ? (available - (items.length - 1) * _gap) / items.length
            : _colWidth;

        final cols = items
            .map((p) => SizedBox(
                  width: effectiveWidth,
                  child: _CompareColumn(
                    profession: p,
                    onRemove: () => onRemove(p),
                  ),
                ))
            .toList();

        final row = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < cols.length; i++) ...[
              if (i > 0) const SizedBox(width: _gap),
              cols[i],
            ],
          ],
        );

        return SingleChildScrollView(
          scrollDirection: fits ? Axis.vertical : Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          child: fits
              ? row
              : SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: row,
                ),
        );
      },
    );
  }
}

class _CompareColumn extends StatelessWidget {
  const _CompareColumn({required this.profession, required this.onRemove});
  final Profession profession;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final radius = tokens.shape.radiusMedium;
    final posterUrl = profession.resolvedPosterUrl;

    return Container(
      decoration: BoxDecoration(
        color: tc.cardSurface,
        borderRadius: BorderRadius.circular(radius + 4),
        border: Border.all(color: tc.cardBorder.withValues(alpha: 0.25)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1.1,
                child: (posterUrl != null && posterUrl.isNotEmpty)
                    ? CachedNetworkImage(
                        imageUrl: posterUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, _) =>
                            _PosterFallback(emoji: profession.emoji),
                        errorWidget: (_, _, _) =>
                            _PosterFallback(emoji: profession.emoji),
                      )
                    : _PosterFallback(emoji: profession.emoji),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: Material(
                  color: Colors.black.withValues(alpha: 0.45),
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Remove',
                    icon: const Icon(Icons.close_rounded,
                        color: Colors.white, size: 18),
                    visualDensity: VisualDensity.compact,
                    onPressed: onRemove,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profession.name,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: tc.bodyOnPrimary,
                      ),
                ),
                const SizedBox(height: 8),
                _MiniChip(text: profession.category),
                const _RowDivider(),
                const _Label('In short'),
                _Body(
                  text: (profession.shortHint?.trim().isNotEmpty ?? false)
                      ? profession.shortHint!
                      : '—',
                ),
                const _RowDivider(),
                const _Label('What they do'),
                _Body(
                  text: (profession.whatTheyDo?.trim().isNotEmpty ?? false)
                      ? profession.whatTheyDo!
                      : '—',
                ),
                const _RowDivider(),
                const _Label('Top responsibilities'),
                const SizedBox(height: 4),
                _Responsibilities(
                  items: profession.responsibilities ?? const [],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tc.chipBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tc.cardBorder.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: tc.chipFg,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();
  @override
  Widget build(BuildContext context) {
    final c = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Container(
        height: 1,
        color: c.cardBorder.withValues(alpha: 0.18),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    final c = AppTokens.of(context).colors;
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        color: c.cardBackAccent,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.5,
        fontSize: 10.5,
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    final c = AppTokens.of(context).colors;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        softWrap: true,
        style: TextStyle(
          color: c.bodyOnPrimary,
          fontSize: 13.5,
          height: 1.45,
        ),
      ),
    );
  }
}

class _Responsibilities extends StatelessWidget {
  const _Responsibilities({required this.items});
  final List<String> items;
  @override
  Widget build(BuildContext context) {
    final c = AppTokens.of(context).colors;
    if (items.isEmpty) {
      return Text(
        '—',
        style: TextStyle(color: c.bodyOnPrimary, fontSize: 13.5),
      );
    }
    final top = items.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: top.map((line) {
        return Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 7, right: 8),
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: c.cardBackAccent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  line,
                  softWrap: true,
                  style: TextStyle(
                    color: c.bodyOnPrimary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _PosterFallback extends StatelessWidget {
  const _PosterFallback({required this.emoji});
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
      child: Text(emoji, style: const TextStyle(fontSize: 64)),
    );
  }
}
