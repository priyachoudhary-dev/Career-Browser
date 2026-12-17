import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/discovery_repository.dart';
import '../../data/profession.dart';
import '../../theme/app_theme.dart';
import '../../widgets/error_view.dart';
import '../../widgets/skeleton.dart';
import '../detail_screen.dart';
import 'compare_screen.dart';

/// Full-text career search. Debounced 300 ms; queries hit the backend
/// `/api/professions/search/q` endpoint. Long-press a result to add it to
/// the compare tray.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialCategory, this.initialQuery});

  /// Pre-filters all results to a single category (used by the category
  /// browser). The category chip near the input shows the active filter,
  /// and the user can clear it.
  final String? initialCategory;

  /// Optional starting query (rare — used when navigating from a saved
  /// search etc.). Empty string is treated as no query.
  final String? initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  Timer? _debounce;

  String? _category;
  String _query = '';
  int _seq = 0; // race-protection: only the latest query's results win.
  bool _loading = false;
  Object? _error;
  List<Profession> _results = const [];
  bool _hasSearched = false;

  /// In-memory compare tray, lives for the lifetime of this screen.
  final List<Profession> _compare = [];

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
    final initial = widget.initialQuery?.trim() ?? '';
    if (initial.isNotEmpty) {
      _controller.text = initial;
      _query = initial;
      _runSearch(initial);
    } else if (_category != null) {
      // For a category-scoped browse, show everything in that category up
      // front by issuing a wildcard query.
      _runSearch('');
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String raw) {
    final text = raw.trim();
    setState(() => _query = text);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _runSearch(text);
    });
  }

  void _onSubmit(String raw) {
    _debounce?.cancel();
    _runSearch(raw.trim());
  }

  Future<void> _runSearch(String q) async {
    // When category is set we issue the request even on an empty query so
    // the user immediately sees the category contents. Otherwise empty
    // queries reset to the empty/instructions state.
    if (q.isEmpty && _category == null) {
      setState(() {
        _results = const [];
        _error = null;
        _loading = false;
        _hasSearched = false;
      });
      return;
    }

    final mySeq = ++_seq;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final out = await DiscoveryRepository.instance
          .search(q: q, category: _category);
      if (!mounted || mySeq != _seq) return;
      setState(() {
        _results = out;
        _loading = false;
        _hasSearched = true;
      });
    } catch (e) {
      if (!mounted || mySeq != _seq) return;
      setState(() {
        _error = e;
        _loading = false;
        _hasSearched = true;
      });
    }
  }

  void _clearQuery() {
    _controller.clear();
    _onChanged('');
    _focus.requestFocus();
  }

  void _clearCategory() {
    setState(() => _category = null);
    _runSearch(_query);
  }

  void _addToCompare(Profession p) {
    if (_compare.any((e) => e.slug == p.slug)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${p.name} is already in compare')),
      );
      return;
    }
    if (_compare.length >= CompareScreen.maxItems) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Compare up to 3 at a time')),
      );
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _compare.add(p));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${p.name} to compare (${_compare.length}/3)'),
        action: SnackBarAction(
          label: 'Compare now',
          onPressed: () => CompareScreen.push(context, _compare),
        ),
      ),
    );
  }

  void _openCompare() {
    if (_compare.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Long-press a result to add it to compare")),
      );
      return;
    }
    CompareScreen.push(context, _compare);
  }

  void _openDetail(Profession p) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DetailScreen(seed: p)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final radius = AppTokens.of(context).shape.radiusLarge;
    return Scaffold(
      appBar: AppBar(
        title: Text(_category == null ? 'Search careers' : 'Browse $_category'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: IconButton(
              tooltip: 'Compare tray',
              onPressed: _openCompare,
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.compare_arrows_rounded),
                  if (_compare.isNotEmpty)
                    Positioned(
                      right: -6,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: tc.buttonBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${_compare.length}',
                          style: TextStyle(
                            color: tc.buttonFg,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: _SearchField(
                controller: _controller,
                focusNode: _focus,
                onChanged: _onChanged,
                onSubmitted: _onSubmit,
                onClear: _query.isEmpty ? null : _clearQuery,
                radius: radius,
              ),
            ),
            if (_category != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    InputChip(
                      label: Text(_category!),
                      avatar: const Icon(Icons.filter_alt_outlined, size: 16),
                      onDeleted: _clearCategory,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Filtering by category',
                        style: TextStyle(
                          color: tc.heading.withValues(alpha: 0.75),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (_hasSearched && _error == null && !_loading)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _resultsLabel(),
                    style: TextStyle(
                      color: tc.heading.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  String _resultsLabel() {
    final n = _results.length;
    if (_query.isEmpty && _category != null) {
      return n == 1 ? '1 career in $_category' : '$n careers in $_category';
    }
    final term = _query.isEmpty ? 'all' : "'$_query'";
    return n == 1 ? "1 career matches $term" : '$n careers match $term';
  }

  Widget _buildBody() {
    if (_loading) {
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 24),
        itemCount: 6,
        itemBuilder: (_, _) => const ProfessionListTileSkeleton(),
      );
    }
    final err = _error;
    if (err != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: ErrorView(
          error: asApiError(err),
          onRetry: () => _runSearch(_query),
        ),
      );
    }
    if (!_hasSearched) {
      return const _Hint();
    }
    if (_results.isEmpty) {
      return _NoResults(query: _query, category: _category);
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: _results.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final p = _results[i];
        final added = _compare.any((e) => e.slug == p.slug);
        return _ResultCard(
          profession: p,
          inCompare: added,
          onTap: () => _openDetail(p),
          onLongPress: () => _addToCompare(p),
        );
      },
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
    required this.radius,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback? onClear;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Material(
      color: tc.cardSurface,
      borderRadius: BorderRadius.circular(radius),
      elevation: 0,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: true,
        textInputAction: TextInputAction.search,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        cursorColor: tc.appBackground,
        style: TextStyle(color: tc.bodyOnPrimary, fontSize: 15),
        decoration: InputDecoration(
          hintText: "Search 353 careers — try 'data', 'design', 'teaching'…",
          prefixIcon: Icon(Icons.search_rounded, color: tc.bodyOnPrimary),
          suffixIcon: onClear == null
              ? null
              : IconButton(
                  tooltip: 'Clear',
                  icon: Icon(Icons.close_rounded, color: tc.bodyOnPrimary),
                  onPressed: onClear,
                ),
          filled: true,
          fillColor: tc.cardSurface,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: BorderSide(color: tc.cardBorder.withValues(alpha: 0.4)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: BorderSide(color: tc.cardBorder.withValues(alpha: 0.25)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: BorderSide(color: tc.appBackground, width: 1.4),
          ),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint();

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.travel_explore_rounded, size: 56, color: tc.heading),
            const SizedBox(height: 14),
            Text(
              'Find your fit',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              "Search 353 careers — try 'data', 'design', 'teaching'…",
              style: TextStyle(
                color: tc.heading.withValues(alpha: 0.85),
                height: 1.45,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            Text(
              'Tip: long-press any result to add it to compare.',
              style: TextStyle(
                color: tc.heading.withValues(alpha: 0.7),
                fontSize: 12.5,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.query, required this.category});
  final String query;
  final String? category;

  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    final scope = category == null ? '' : ' in $category';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 56, color: tc.heading),
            const SizedBox(height: 14),
            Text(
              query.isEmpty
                  ? 'No careers yet$scope'
                  : "No matches for '$query'$scope",
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Try a shorter word, or a related skill or industry.',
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

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.profession,
    required this.inCompare,
    required this.onTap,
    required this.onLongPress,
  });

  final Profession profession;
  final bool inCompare;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final tc = tokens.colors;
    final radius = tokens.shape.radiusMedium + 4;
    final posterUrl = profession.resolvedPosterUrl;
    return Material(
      color: tc.cardSurface,
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 72,
                height: 92,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: (posterUrl != null && posterUrl.isNotEmpty)
                      ? CachedNetworkImage(
                          imageUrl: posterUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, _) =>
                              _EmojiTile(emoji: profession.emoji),
                          errorWidget: (_, _, _) =>
                              _EmojiTile(emoji: profession.emoji),
                        )
                      : _EmojiTile(emoji: profession.emoji),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            profession.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(color: tc.bodyOnPrimary),
                          ),
                        ),
                        if (inCompare)
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Icon(Icons.check_circle_rounded,
                                color: tc.cardBackAccent, size: 18),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _CategoryPill(text: profession.category),
                    if ((profession.shortHint ?? '').isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        profession.shortHint!,
                        softWrap: true,
                        style: TextStyle(
                          color: tc.bodyOnPrimary.withValues(alpha: 0.85),
                          fontSize: 13.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: tc.bodyOnPrimary.withValues(alpha: 0.5)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    final tc = AppTokens.of(context).colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: tc.chipBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tc.cardBorder.withValues(alpha: 0.3)),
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

class _EmojiTile extends StatelessWidget {
  const _EmojiTile({required this.emoji});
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
      child: Text(emoji, style: const TextStyle(fontSize: 32)),
    );
  }
}
