import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/streak_notifications.dart';

/// Tracks the days the user opened the app, derives a consecutive-day
/// streak. Stores YYYY-MM-DD strings (local), bounded to the last 90 days.
class StreakStore {
  StreakStore._();
  static final StreakStore instance = StreakStore._();

  static const _key = 'streak_days_v1';
  static const _maxDays = 90;

  /// Sorted ascending list of YYYY-MM-DD strings.
  final List<String> _days = <String>[];
  bool _hydrated = false;

  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  Future<void> warmUp() async {
    if (_hydrated) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _days
            ..clear()
            ..addAll(decoded.whereType<String>());
          _days.sort();
        }
      } catch (e) {
        debugPrint('[streak] corrupt store: $e');
      }
    }
    _hydrated = true;
    revision.value++;
  }

  /// Records today (idempotent for the same calendar day) and re-schedules
  /// the gentle evening nudge for tomorrow.
  Future<void> recordOpen() async {
    final today = _today();
    if (_days.isEmpty || _days.last != today) {
      if (!_days.contains(today)) {
        _days.add(today);
        _days.sort();
        // Trim to the last 90 days to keep storage tiny.
        if (_days.length > _maxDays) {
          _days.removeRange(0, _days.length - _maxDays);
        }
        await _flush();
        revision.value++;
      }
    }
    // Re-schedule one-day-ahead nudge. Failures are swallowed inside the
    // service so the streak update path is never blocked.
    await StreakNotifications.scheduleEveningNudge();
  }

  /// Current consecutive-day streak ending today (or yesterday if the user
  /// hasn't opened the app yet today — keeps the chip optimistic until
  /// midnight rather than collapsing to 0 the moment the date rolls over).
  int currentStreak() {
    if (_days.isEmpty) return 0;
    final set = _days.toSet();
    DateTime cursor = DateTime.now();
    final today = _format(cursor);
    final yesterday = _format(cursor.subtract(const Duration(days: 1)));
    if (!set.contains(today) && !set.contains(yesterday)) return 0;
    if (!set.contains(today)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int n = 0;
    while (set.contains(_format(cursor))) {
      n++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return n;
  }

  /// Longest streak ever recorded inside the retained window.
  int longestStreak() {
    if (_days.isEmpty) return 0;
    int best = 1;
    int run = 1;
    for (int i = 1; i < _days.length; i++) {
      final prev = DateTime.parse(_days[i - 1]);
      final cur  = DateTime.parse(_days[i]);
      if (cur.difference(prev).inDays == 1) {
        run++;
        if (run > best) best = run;
      } else {
        run = 1;
      }
    }
    return best;
  }

  /// Last 30 calendar days as YYYY-MM-DD. Days the user opened are present;
  /// missing days simply don't appear (caller can intersect with a 30-day
  /// window if they need a complete grid).
  List<String> recentDays() {
    if (_days.isEmpty) return const [];
    final cutoff = DateTime.now().subtract(const Duration(days: 30));
    return _days
        .where((d) => DateTime.parse(d).isAfter(cutoff) ||
            DateTime.parse(d).isAtSameMomentAs(cutoff))
        .toList();
  }

  Future<void> _flush() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_days));
  }

  static String _today() => _format(DateTime.now());

  static String _format(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }
}
