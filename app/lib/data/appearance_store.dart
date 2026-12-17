import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User-controlled appearance preference.
///
/// Persisted to [SharedPreferences] under [_key] as the literal string
/// `"light"`, `"dark"`, or `"system"`. Defaults to [AppearanceMode.system]
/// on a cold install so we honour the device's setting until the user
/// explicitly picks.
enum AppearanceMode { light, dark, system }

class AppearanceStore {
  AppearanceStore._();
  static final AppearanceStore instance = AppearanceStore._();

  static const String _key = 'appearance_mode_v1';

  final ValueNotifier<AppearanceMode> mode =
      ValueNotifier<AppearanceMode>(AppearanceMode.system);

  bool _hydrated = false;

  /// Reads the persisted mode into [mode]. Safe to call multiple times.
  Future<void> warmUp() async {
    if (_hydrated) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      mode.value = _decode(raw);
    } catch (e) {
      debugPrint('[appearance] warmUp failed: $e');
    }
    _hydrated = true;
  }

  /// Persists [next] and notifies listeners. Safe to call before warmUp;
  /// the write itself does the hydration.
  Future<void> set(AppearanceMode next) async {
    mode.value = next;
    _hydrated = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, _encode(next));
    } catch (e) {
      debugPrint('[appearance] persist failed: $e');
    }
  }

  static AppearanceMode _decode(String? raw) {
    switch (raw) {
      case 'light':
        return AppearanceMode.light;
      case 'dark':
        return AppearanceMode.dark;
      case 'system':
        return AppearanceMode.system;
      default:
        return AppearanceMode.system;
    }
  }

  static String _encode(AppearanceMode m) {
    switch (m) {
      case AppearanceMode.light:
        return 'light';
      case AppearanceMode.dark:
        return 'dark';
      case AppearanceMode.system:
        return 'system';
    }
  }
}
