import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'profession.dart';

/// Local-disk cache for the swipe-deck list and recently fetched profession
/// detail records. Pure passive cache: writes happen as a side-effect of every
/// successful network fetch, reads are consulted by the repository only when
/// the network leg fails (see `ProfessionRepository`).
///
/// Storage layout (SharedPreferences):
///   * `prof_list_cache_v1`        — JSON array of profession objects.
///   * `prof_list_fetched_at_v1`   — ISO-8601 timestamp of the last list write.
///   * `prof_detail_<slug>`        — JSON object for one profession.
///   * `prof_detail_keys_v1`       — JSON list of slugs in LRU order
///                                   (most-recent first), capped at
///                                   [_detailCapacity].
///
/// Reads after [warmUp] are synchronous so callers don't have to await the
/// fallback path. A single in-memory [SharedPreferences] handle is held to
/// avoid the per-read plugin round-trip.
class ProfessionCache {
  ProfessionCache._();
  static final ProfessionCache instance = ProfessionCache._();

  static const String _listKey = 'prof_list_cache_v1';
  static const String _listFetchedAtKey = 'prof_list_fetched_at_v1';
  static const String _detailKeysKey = 'prof_detail_keys_v1';
  static const String _detailKeyPrefix = 'prof_detail_';
  static const int _detailCapacity = 100;

  /// Soft staleness threshold. Repository fallbacks check
  /// `DateTime.now().difference(listFetchedAt()) <= maxStaleness` before
  /// surfacing cached data after a network failure.
  static const Duration maxStaleness = Duration(hours: 24);

  SharedPreferences? _prefs;
  bool _hydrated = false;

  // In-memory mirror of the list cache so reads stay sync.
  List<Profession>? _list;
  DateTime? _listFetchedAt;

  // In-memory mirror of the LRU slug ordering. We deliberately do NOT load
  // every detail blob into memory — only the keys — because there can be
  // up to [_detailCapacity] of them and most are never read in a session.
  final List<String> _detailKeys = <String>[];

  /// Hydrates the in-memory cache from disk. Idempotent. Safe to call from
  /// the parallel warm-up batch in `main.dart`.
  Future<void> warmUp() async {
    if (_hydrated) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _prefs = prefs;

      final rawList = prefs.getString(_listKey);
      if (rawList != null && rawList.isNotEmpty) {
        try {
          final decoded = jsonDecode(rawList);
          if (decoded is List) {
            _list = decoded
                .whereType<Map>()
                .map((e) => Profession.fromJson(Map<String, dynamic>.from(e)))
                .toList();
          }
        } catch (e) {
          debugPrint('[profession_cache] corrupt list: $e');
        }
      }

      final rawAt = prefs.getString(_listFetchedAtKey);
      if (rawAt != null && rawAt.isNotEmpty) {
        _listFetchedAt = DateTime.tryParse(rawAt);
      }

      final rawKeys = prefs.getString(_detailKeysKey);
      if (rawKeys != null && rawKeys.isNotEmpty) {
        try {
          final decoded = jsonDecode(rawKeys);
          if (decoded is List) {
            _detailKeys
              ..clear()
              ..addAll(decoded.whereType<String>());
          }
        } catch (e) {
          debugPrint('[profession_cache] corrupt detail-keys: $e');
        }
      }
    } catch (e) {
      debugPrint('[profession_cache] warmUp failed: $e');
    }
    _hydrated = true;
  }

  // ── List cache ──────────────────────────────────────────────────────────

  /// Persists [list] as the canonical swipe-deck snapshot and stamps the
  /// fetch time. A best-effort write — failures are logged and swallowed
  /// so a cache hiccup never aborts a successful network response.
  Future<void> writeList(List<Profession> list) async {
    final prefs = await _ensurePrefs();
    final now = DateTime.now();
    _list = List.unmodifiable(list);
    _listFetchedAt = now;
    try {
      await prefs.setString(
        _listKey,
        jsonEncode(list.map((p) => p.toJson()).toList()),
      );
      await prefs.setString(_listFetchedAtKey, now.toIso8601String());
    } catch (e) {
      debugPrint('[profession_cache] writeList failed: $e');
    }
  }

  /// Synchronous accessor — returns null when no list has ever been cached.
  List<Profession>? readList() => _list;

  /// Wall-clock time of the last successful list write, or null when the
  /// cache is empty. Used by the repository to enforce [maxStaleness].
  DateTime? listFetchedAt() => _listFetchedAt;

  // ── Detail cache (bounded LRU of [_detailCapacity]) ─────────────────────

  /// Persists [p] as the freshest detail for its slug and bumps it to the
  /// head of the LRU. Evicts the oldest entries when the cache grows past
  /// [_detailCapacity].
  Future<void> writeDetail(Profession p) async {
    final slug = p.slug;
    if (slug.isEmpty) return;
    final prefs = await _ensurePrefs();

    _detailKeys.remove(slug);
    _detailKeys.insert(0, slug);

    final removed = <String>[];
    while (_detailKeys.length > _detailCapacity) {
      removed.add(_detailKeys.removeLast());
    }

    try {
      await prefs.setString(
        _detailKeyPrefix + slug,
        jsonEncode(p.toJson()),
      );
      for (final r in removed) {
        await prefs.remove(_detailKeyPrefix + r);
      }
      await prefs.setString(_detailKeysKey, jsonEncode(_detailKeys));
    } catch (e) {
      debugPrint('[profession_cache] writeDetail failed: $e');
    }
  }

  /// Synchronous detail lookup. Returns null when the slug isn't cached or
  /// the persisted blob is unreadable. Also bumps the slug to the head of
  /// the in-memory LRU list (the disk-side LRU is only re-written on the
  /// next `writeDetail`, since reads should stay cheap).
  Profession? readDetail(String slug) {
    if (slug.isEmpty) return null;
    final prefs = _prefs;
    if (prefs == null) return null;
    final raw = prefs.getString(_detailKeyPrefix + slug);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final p = Profession.fromJson(Map<String, dynamic>.from(decoded));
      // Best-effort LRU bump — purely in memory, intentionally not awaited
      // back to disk so reads don't trigger a write.
      _detailKeys.remove(slug);
      _detailKeys.insert(0, slug);
      return p;
    } catch (e) {
      debugPrint('[profession_cache] readDetail failed for $slug: $e');
      return null;
    }
  }

  Future<SharedPreferences> _ensurePrefs() async {
    final cached = _prefs;
    if (cached != null) return cached;
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    return prefs;
  }

  /// Clears every cached entry. Test-only — never invoked from app code.
  @visibleForTesting
  Future<void> clearForTests() async {
    final prefs = await _ensurePrefs();
    await prefs.remove(_listKey);
    await prefs.remove(_listFetchedAtKey);
    for (final slug in List<String>.from(_detailKeys)) {
      await prefs.remove(_detailKeyPrefix + slug);
    }
    await prefs.remove(_detailKeysKey);
    _list = null;
    _listFetchedAt = null;
    _detailKeys.clear();
  }
}
