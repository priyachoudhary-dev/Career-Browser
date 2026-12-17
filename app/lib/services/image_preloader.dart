import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../data/profession.dart';

/// Pre-warms the in-memory image cache for the next few swipe-deck cards
/// so the user never sees a poster spinner mid-flick.
///
/// Strategy: when the swiper advances, schedule `precacheImage` for the
/// posters of the upcoming cards. Failures are intentionally swallowed —
/// a missing or unreachable poster must never break the swipe loop.
class ImagePreloader {
  ImagePreloader._();

  /// Pre-caches up to [lookahead] posters starting at `currentIndex + 1`.
  ///
  /// Safe to call from any swiper callback; returns immediately and lets
  /// the precache futures run in the background. The returned future
  /// completes once every queued precache settles, but callers usually
  /// fire-and-forget.
  static Future<void> preloadNext(
    BuildContext context,
    List<Profession> deck,
    int currentIndex, {
    int lookahead = 3,
  }) async {
    if (deck.isEmpty || lookahead <= 0) return;
    final futures = <Future<void>>[];
    for (int offset = 1; offset <= lookahead; offset++) {
      final i = currentIndex + offset;
      if (i < 0 || i >= deck.length) continue;
      final url = deck[i].resolvedPosterUrl;
      if (url == null || url.isEmpty) continue;
      // `precacheImage` itself can throw on platform-side decode errors;
      // wrap each call individually so one bad URL doesn't poison the
      // others, and check `context.mounted` defensively in case the
      // swipe screen was popped between scheduling and execution.
      try {
        if (!context.mounted) return;
        final future = precacheImage(
          CachedNetworkImageProvider(url),
          context,
          onError: (e, st) {
            debugPrint('[image_preloader] precache failed for $url: $e');
          },
        ).catchError((Object e) {
          debugPrint('[image_preloader] precache threw for $url: $e');
        });
        futures.add(future);
      } catch (e) {
        debugPrint('[image_preloader] schedule failed for $url: $e');
      }
    }
    if (futures.isEmpty) return;
    await Future.wait(futures);
  }
}
