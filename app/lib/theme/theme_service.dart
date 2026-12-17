import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme_config.dart';

/// Exposes the app's design tokens as a [ValueListenable].
///
/// ─────────────────────────────────────────────────────────────────────────
/// SERVER-DRIVEN THEMING IS DISABLED.
///
/// The app used to fetch its palette / typography / shape from the backend
/// (`GET /api/theme`) so the admin console could re-skin it remotely. That
/// behaviour has been intentionally turned off: the look-and-feel now lives
/// entirely in the app, in [ThemeConfig.bundled] (see `theme/theme_config.dart`).
/// Editing colours, fonts, radii, etc. is done in code and can no longer be
/// overridden from the admin panel.
///
/// [notifier] is kept so the rest of the app (MaterialApp / AppTokens) can go
/// on binding to it unchanged — it just never changes at runtime anymore.
/// ─────────────────────────────────────────────────────────────────────────
class ThemeService {
  ThemeService._();
  static final ThemeService instance = ThemeService._();

  /// SharedPreferences key that older, server-driven builds used to cache the
  /// last theme fetched from `/api/theme`. Retained only so [initialize] can
  /// delete a stale value and a previously-cached remote palette can't linger.
  static const _legacyCacheKey = 'theme_cache_v1';

  /// The single source of truth for the app's theme. To change the look,
  /// edit [ThemeConfig.bundled] in `theme/theme_config.dart`.
  final ValueNotifier<ThemeConfig> notifier =
      ValueNotifier<ThemeConfig>(ThemeConfig.bundled);

  bool _initialized = false;

  /// Kept for call-site compatibility with `main.dart`. No longer touches the
  /// network — it only clears any theme cached by an older server-driven build
  /// so a stale remote palette can't override the in-code theme on upgrade.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey(_legacyCacheKey)) {
        await prefs.remove(_legacyCacheKey);
      }
    } catch (e) {
      debugPrint('[theme] legacy cache cleanup skipped: $e');
    }
  }

  /// No-op. The theme is code-controlled now, so there is nothing to refresh
  /// from the server. Kept so any existing call sites keep compiling.
  Future<void> refresh() async {}
}
