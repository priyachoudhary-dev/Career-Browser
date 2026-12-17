import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local-only bookmark store. Tracks profession slugs the user has explicitly
/// saved (distinct from a "right swipe" in the deck).
///
/// Singleton with an in-memory cache so UI reads are sync; writes flush to
/// SharedPreferences. UI listeners watch [revision].
class BookmarkStore {
  BookmarkStore._();
  static final BookmarkStore instance = BookmarkStore._();

  static const _key = 'bookmarks_v1';

  final Set<String> _slugs = <String>{};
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
          _slugs
            ..clear()
            ..addAll(decoded.whereType<String>());
        }
      } catch (e) {
        debugPrint('[bookmarks] corrupt store: $e');
      }
    }
    _hydrated = true;
    revision.value++;
  }

  bool isBookmarked(String slug) => _slugs.contains(slug);

  List<String> all() => List.unmodifiable(_slugs);

  Future<void> toggle(String slug) async {
    if (_slugs.contains(slug)) {
      _slugs.remove(slug);
    } else {
      _slugs.add(slug);
    }
    await _flush();
    revision.value++;
  }

  Future<void> _flush() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_slugs.toList()));
  }
}
