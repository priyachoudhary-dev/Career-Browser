import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../assessments/assessment_models.dart';
import '../assessments/assessment_storage.dart';
import 'activity_counters.dart';
import 'bookmark_store.dart';
import 'streak_store.dart';

/// Static identifier for every shipped badge.
///
/// Order roughly mirrors the difficulty curve the user feels — first
/// swipes, then reaching milestones, then engagement (streaks, bookmarks,
/// shares).
enum BadgeId {
  firstSwipe,
  fiveCards,
  fiftyCards,
  allEleven,
  sevenDayStreak,
  thirtyDayStreak,
  firstBookmark,
  tenBookmarks,
  sharedOne,
}

@immutable
class BadgeDef {
  const BadgeDef({
    required this.id,
    required this.label,
    required this.description,
    required this.icon,
  });

  final BadgeId id;
  final String label;
  final String description;
  final IconData icon;
}

/// Catalogue of every badge the app can award. Keep ordering stable —
/// the badges screen renders them in this order.
const List<BadgeDef> kBadgeCatalogue = [
  BadgeDef(
    id: BadgeId.firstSwipe,
    label: 'First card',
    description: 'You explored your first career card.',
    icon: Icons.style_rounded,
  ),
  BadgeDef(
    id: BadgeId.fiveCards,
    label: 'Five in',
    description: 'Five cards explored. The taste-test phase.',
    icon: Icons.layers_rounded,
  ),
  BadgeDef(
    id: BadgeId.fiftyCards,
    label: 'Career omnivore',
    description: 'Fifty cards explored. You\'re really doing this.',
    icon: Icons.auto_awesome_rounded,
  ),
  BadgeDef(
    id: BadgeId.allEleven,
    label: 'Self-portrait',
    description: 'Completed all eleven self-discovery assessments.',
    icon: Icons.face_retouching_natural_rounded,
  ),
  BadgeDef(
    id: BadgeId.sevenDayStreak,
    label: '7-day streak',
    description: 'Opened the app a full week in a row.',
    icon: Icons.local_fire_department_rounded,
  ),
  BadgeDef(
    id: BadgeId.thirtyDayStreak,
    label: '30-day streak',
    description: 'A whole month of curiosity. Rare air.',
    icon: Icons.whatshot_rounded,
  ),
  BadgeDef(
    id: BadgeId.firstBookmark,
    label: 'First save',
    description: 'Bookmarked a career to revisit later.',
    icon: Icons.bookmark_rounded,
  ),
  BadgeDef(
    id: BadgeId.tenBookmarks,
    label: 'Curator',
    description: 'Ten careers saved — a real shortlist now.',
    icon: Icons.collections_bookmark_rounded,
  ),
  BadgeDef(
    id: BadgeId.sharedOne,
    label: 'Word-of-mouth',
    description: 'Shared a career with a friend.',
    icon: Icons.ios_share_rounded,
  ),
];

/// Singleton tracking which badges the user has earned. Persists to
/// SharedPreferences. UI listens via [revision].
class BadgeStore {
  BadgeStore._();
  static final BadgeStore instance = BadgeStore._();

  static const _key = 'badges_v1';

  final Set<BadgeId> _earned = <BadgeId>{};
  bool _hydrated = false;

  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  /// Live read-only view of earned badges.
  Set<BadgeId> get earned => Set.unmodifiable(_earned);

  Future<void> warmUp() async {
    if (_hydrated) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final name in decoded.whereType<String>()) {
            for (final id in BadgeId.values) {
              if (id.name == name) {
                _earned.add(id);
                break;
              }
            }
          }
        }
      } catch (e) {
        debugPrint('[badges] corrupt store: $e');
      }
    }
    _hydrated = true;
    revision.value++;
  }

  /// Idempotent. Returns true if newly awarded.
  Future<bool> award(BadgeId id) async {
    if (_earned.contains(id)) return false;
    _earned.add(id);
    await _flush();
    revision.value++;
    return true;
  }

  /// Cross-checks every badge condition against the current state of the
  /// other stores and awards anything newly qualified. Cheap (sync reads
  /// after warm-ups). Safe to call frequently.
  Future<void> evaluate() async {
    final cardsViewed = ActivityCounters.instance.cardsViewed;
    final shares = ActivityCounters.instance.shareClicks;
    final bookmarks = BookmarkStore.instance.all().length;
    final currentStreak = StreakStore.instance.currentStreak();
    final longest = StreakStore.instance.longestStreak();
    final maxStreak = currentStreak > longest ? currentStreak : longest;
    final completedAssessments = AssessmentKind.values
        .where((k) => AssessmentStorage.instance.peek(k) != null)
        .length;

    if (cardsViewed >= 1) await award(BadgeId.firstSwipe);
    if (cardsViewed >= 5) await award(BadgeId.fiveCards);
    if (cardsViewed >= 50) await award(BadgeId.fiftyCards);
    if (completedAssessments >= AssessmentKind.values.length) {
      await award(BadgeId.allEleven);
    }
    if (maxStreak >= 7) await award(BadgeId.sevenDayStreak);
    if (maxStreak >= 30) await award(BadgeId.thirtyDayStreak);
    if (bookmarks >= 1) await award(BadgeId.firstBookmark);
    if (bookmarks >= 10) await award(BadgeId.tenBookmarks);
    if (shares >= 1) await award(BadgeId.sharedOne);
  }

  Future<void> _flush() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(_earned.map((b) => b.name).toList()),
    );
  }
}
