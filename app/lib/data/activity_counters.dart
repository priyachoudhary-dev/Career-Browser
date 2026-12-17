import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tiny counter store for engagement signals: cards viewed, cards flipped,
/// share-clicks. Sync reads after [warmUp]; writes are async-fire-and-forget.
class ActivityCounters {
  ActivityCounters._();
  static final ActivityCounters instance = ActivityCounters._();

  static const _kCardsViewed  = 'activity_cards_viewed_v1';
  static const _kCardsFlipped = 'activity_cards_flipped_v1';
  static const _kShareClicks  = 'activity_share_clicks_v1';

  int _cardsViewed = 0;
  int _cardsFlipped = 0;
  int _shareClicks = 0;
  bool _hydrated = false;

  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  Future<void> warmUp() async {
    if (_hydrated) return;
    final prefs = await SharedPreferences.getInstance();
    _cardsViewed  = prefs.getInt(_kCardsViewed)  ?? 0;
    _cardsFlipped = prefs.getInt(_kCardsFlipped) ?? 0;
    _shareClicks  = prefs.getInt(_kShareClicks)  ?? 0;
    _hydrated = true;
    revision.value++;
  }

  int get cardsViewed  => _cardsViewed;
  int get cardsFlipped => _cardsFlipped;
  int get shareClicks  => _shareClicks;

  Future<void> incCardsViewed()  => _bump(_kCardsViewed,  () => ++_cardsViewed);
  Future<void> incCardsFlipped() => _bump(_kCardsFlipped, () => ++_cardsFlipped);
  Future<void> incShareClicks()  => _bump(_kShareClicks,  () => ++_shareClicks);

  Future<void> _bump(String key, int Function() apply) async {
    final v = apply();
    revision.value++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(key, v);
  }
}
