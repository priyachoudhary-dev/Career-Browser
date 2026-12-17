import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'profession.dart';

/// Local-only "recently viewed" log capped at the last [_capacity] profession
/// detail opens. Stored as JSON so the Discover strip can render even when
/// the backend is offline.
///
/// Singleton with an in-memory cache and a [ValueNotifier] so UI consumers
/// can rebuild reactively. Mirrors the pattern used by [BookmarkStore].
class RecentlyViewedStore {
  RecentlyViewedStore._();
  static final RecentlyViewedStore instance = RecentlyViewedStore._();

  static const String _key = 'recently_viewed_v1';
  static const int _capacity = 20;

  final List<RecentlyViewedEntry> _entries = <RecentlyViewedEntry>[];
  bool _hydrated = false;

  /// Increments on every mutation so widgets can rebuild via
  /// `ValueListenableBuilder`.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  /// Hydrates the in-memory cache from disk. Call once at app start.
  Future<void> warmUp() async {
    if (_hydrated) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _entries
            ..clear()
            ..addAll(
              decoded
                  .whereType<Map>()
                  .map((e) => RecentlyViewedEntry.fromJson(
                        Map<String, dynamic>.from(e),
                      )),
            );
        }
      } catch (e) {
        debugPrint('[recently_viewed] corrupt store: $e');
      }
    }
    _hydrated = true;
    revision.value++;
  }

  /// Snapshots the profession (slug + name + category + posterFrontUrl)
  /// and pushes it to the front of the list, deduping by slug and capping
  /// at [_capacity].
  Future<void> record(Profession p) async {
    if (!_hydrated) await warmUp();
    final slug = p.slug;
    if (slug.isEmpty) return;
    _entries.removeWhere((e) => e.slug == slug);
    _entries.insert(
      0,
      RecentlyViewedEntry(
        slug: slug,
        name: p.name,
        category: p.category,
        posterFrontUrl: p.posterFrontUrl,
        viewedAt: DateTime.now(),
      ),
    );
    if (_entries.length > _capacity) {
      _entries.removeRange(_capacity, _entries.length);
    }
    await _flush();
    revision.value++;
  }

  /// Synchronous read, most-recent-first.
  List<RecentlyViewedEntry> all() => List.unmodifiable(_entries);

  Future<void> clear() async {
    _entries.clear();
    await _flush();
    revision.value++;
  }

  Future<void> _flush() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(_entries.map((e) => e.toJson()).toList()),
    );
  }
}

/// One snapshotted profession-view event. We deliberately copy the few
/// poster fields we need so the strip doesn't depend on a successful API
/// refresh.
@immutable
class RecentlyViewedEntry {
  const RecentlyViewedEntry({
    required this.slug,
    required this.name,
    required this.category,
    required this.posterFrontUrl,
    required this.viewedAt,
  });

  final String slug;
  final String name;
  final String category;
  final String? posterFrontUrl;
  final DateTime viewedAt;

  /// Resolves a relative poster URL the same way [Profession.resolvedPosterUrl]
  /// does, so the strip can pass it straight to `CachedNetworkImage`.
  String? get resolvedPosterUrl {
    final raw = posterFrontUrl;
    if (raw == null || raw.isEmpty) return null;
    return Profession(
      slug: slug,
      name: name,
      category: category,
      emoji: '',
      posterFrontUrl: raw,
    ).resolvedPosterUrl;
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'slug': slug,
        'name': name,
        'category': category,
        'posterFrontUrl': posterFrontUrl,
        'viewedAt': viewedAt.toIso8601String(),
      };

  factory RecentlyViewedEntry.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(Object? v) {
      if (v is String && v.isNotEmpty) {
        return DateTime.tryParse(v) ?? DateTime.now();
      }
      return DateTime.now();
    }

    return RecentlyViewedEntry(
      slug: (json['slug'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      posterFrontUrl: json['posterFrontUrl']?.toString(),
      viewedAt: parseDate(json['viewedAt']),
    );
  }
}
