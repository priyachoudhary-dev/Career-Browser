import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'assessment_models.dart';

/// Local-only assessment result store. Anonymous: no user id, no backend sync.
///
/// One row per [AssessmentKind] — only the most recent completion is kept.
/// Re-taking the test overwrites the previous result.
///
/// JSON is opaque to the storage layer; each result type owns its own
/// serialization through [AssessmentResult.toJson] and is rehydrated by
/// that type's static fromJson constructor (the storage layer just hands
/// the raw Map back to the caller).
class AssessmentStorage {
  AssessmentStorage._();
  static final AssessmentStorage instance = AssessmentStorage._();

  static const _keyPrefix = 'assessment_v1_';

  /// In-memory cache so the landing page doesn't await prefs on every build.
  final Map<AssessmentKind, Map<String, dynamic>?> _cache = {};

  /// Notifier each agent's result page can listen to so the landing card
  /// updates immediately after a completion.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  String _keyFor(AssessmentKind k) => '$_keyPrefix${k.storageKey}';

  Future<void> save(AssessmentKind kind, Map<String, dynamic> json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyFor(kind), jsonEncode(json));
    _cache[kind] = json;
    revision.value++;
  }

  Future<Map<String, dynamic>?> load(AssessmentKind kind) async {
    if (_cache.containsKey(kind)) return _cache[kind];
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyFor(kind));
    if (raw == null) {
      _cache[kind] = null;
      return null;
    }
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _cache[kind] = json;
      return json;
    } catch (e) {
      debugPrint('[assessment] corrupt result for $kind: $e');
      _cache[kind] = null;
      return null;
    }
  }

  Future<void> clear(AssessmentKind kind) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyFor(kind));
    _cache[kind] = null;
    revision.value++;
  }

  /// Synchronous read of the cache. Returns null until the first [load]
  /// call hydrates the cache for that kind.
  Map<String, dynamic>? peek(AssessmentKind kind) => _cache[kind];

  /// Loads all three results into the cache. Cheap (3 file reads).
  Future<void> warmUp() async {
    for (final k in AssessmentKind.values) {
      await load(k);
    }
  }
}
