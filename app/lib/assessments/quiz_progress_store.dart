import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'assessment_models.dart';

/// Resume-on-close store for partially-taken quizzes.
///
/// Each [AssessmentKind] gets its own JSON-encoded record keyed by
/// `quiz_progress_v1_<kind.storageKey>`. The shape is opaque to the
/// store: each quiz screen owns its own answer serialization and just
/// hands a [List<dynamic>] of JSON-encodable values to [save].
///
/// ----------------------------------------------------------------------
/// MIGRATION GUIDE — three-line resume pattern any quiz screen can adopt
/// ----------------------------------------------------------------------
///
/// To enable resume in a quiz screen:
///
///   1. On initState, check `QuizProgressStore.instance.read(kind)` and
///      seed your state. Show a snackbar like:
///        "Resuming from question N/T. Tap to restart instead."
///      with an `action: SnackBarAction(label: 'Reset', onPressed: ...)`
///      that clears the saved progress and resets the screen.
///
///   2. On every answer change, fire-and-forget:
///        await QuizProgressStore.instance.save(
///          kind,
///          currentIndex: _currentPage,            // or item index
///          answers: _serializeAnswers(),          // `List<dynamic>`
///        );
///
///   3. On submit (result computed and saved), clear the progress:
///        await QuizProgressStore.instance.clear(kind);
///      (Also clear it from the "abandon quiz" / leave-confirm flow when
///      you want a fresh start; otherwise the partial answers persist by
///      design.)
///
/// Answer encoding tips:
///
///   - `Map<String, LikertResponse>` → encode as
///     `responses.entries.map((e) => [e.key, e.value.value]).toList()`
///     and decode by `LikertResponse.fromValue(int)`.
///   - Pure ints, strings, bools, doubles, and lists/maps of those
///     pass through `jsonEncode` directly.
class QuizProgressStore {
  QuizProgressStore._();
  static final QuizProgressStore instance = QuizProgressStore._();

  static const String _keyPrefix = 'quiz_progress_v1_';

  /// In-memory cache so quiz screens can read synchronously in `initState`.
  final Map<AssessmentKind, QuizProgress?> _cache = {};
  bool _hydrated = false;

  /// Increments on every save/clear so widgets can rebuild via
  /// `ValueListenableBuilder` if they want to react (e.g. to show a
  /// "resume" badge on the assessments landing page).
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  String _keyFor(AssessmentKind k) => '$_keyPrefix${k.storageKey}';

  /// Hydrates all progress entries from disk. Cheap (≤11 small reads).
  Future<void> warmUp() async {
    if (_hydrated) return;
    final prefs = await SharedPreferences.getInstance();
    for (final kind in AssessmentKind.values) {
      final raw = prefs.getString(_keyFor(kind));
      _cache[kind] = _decode(raw);
    }
    _hydrated = true;
    revision.value++;
  }

  /// Synchronous read after [warmUp] has been called. Returns null when
  /// no partial progress exists for [kind].
  QuizProgress? read(AssessmentKind kind) => _cache[kind];

  Future<void> save(
    AssessmentKind kind, {
    required int currentIndex,
    required List<dynamic> answers,
  }) async {
    final progress = QuizProgress(
      currentIndex: currentIndex,
      answers: answers,
      updatedAt: DateTime.now(),
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyFor(kind), jsonEncode(progress.toJson()));
    _cache[kind] = progress;
    revision.value++;
  }

  Future<void> clear(AssessmentKind kind) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyFor(kind));
    _cache[kind] = null;
    revision.value++;
  }

  QuizProgress? _decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return QuizProgress.fromJson(decoded);
      }
    } catch (e) {
      debugPrint('[quiz_progress] corrupt entry: $e');
    }
    return null;
  }
}

/// Snapshot of a quiz mid-flight.
@immutable
class QuizProgress {
  const QuizProgress({
    required this.currentIndex,
    required this.answers,
    required this.updatedAt,
  });

  /// Index into whatever the screen tracks — most often a page index.
  final int currentIndex;

  /// Opaque list of JSON-encodable answer values. Each quiz screen owns
  /// its own encode/decode.
  final List<dynamic> answers;

  final DateTime updatedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'currentIndex': currentIndex,
        'answers': answers,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory QuizProgress.fromJson(Map<String, dynamic> json) {
    final list = json['answers'];
    return QuizProgress(
      currentIndex: (json['currentIndex'] as num?)?.toInt() ?? 0,
      answers: list is List ? List<dynamic>.from(list) : const <dynamic>[],
      updatedAt: () {
        final v = json['updatedAt'];
        if (v is String && v.isNotEmpty) {
          return DateTime.tryParse(v) ?? DateTime.now();
        }
        return DateTime.now();
      }(),
    );
  }
}
