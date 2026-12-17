import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Configuration helper for the API base URL. Resolves in this precedence:
///
///   1. `--dart-define=API_BASE_URL=…`  — compile-time, used for release
///      builds that ship to friends. Survives obfuscation/release modes
///      and never depends on a runtime `.env` file being present.
///   2. `.env` `API_BASE_URL`           — convenient runtime override during
///      local development.
///   3. Platform-aware default          — sensible localhost for emulators
///      and desktop so `flutter run` "just works".
///
/// Build a release APK pointing at your Fly app like:
///   flutter build apk --release \
///       --dart-define=API_BASE_URL=https://career-browser.fly.dev
class Env {
  // String.fromEnvironment is a CONST — it's baked in at compile time.
  static const String _compiled =
      String.fromEnvironment('API_BASE_URL', defaultValue: '');

  static Future<void> load() async {
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      // Missing or unreadable .env — fine, we have defaults.
    }
  }

  static String get apiBaseUrl {
    if (_compiled.isNotEmpty) return _stripTrailingSlash(_compiled);
    final raw = dotenv.env['API_BASE_URL']?.trim();
    if (raw != null && raw.isNotEmpty) {
      return _stripTrailingSlash(raw);
    }
    return _stripTrailingSlash(_platformDefault());
  }

  static String _platformDefault() {
    if (kIsWeb) return 'http://127.0.0.1:3001';
    try {
      if (Platform.isAndroid) return 'http://10.0.2.2:3001';
    } catch (_) {/* not applicable on web */}
    return 'http://127.0.0.1:3001';
  }

  static String _stripTrailingSlash(String url) =>
      url.endsWith('/') ? url.substring(0, url.length - 1) : url;

  /// Optional Sentry DSN. Returns empty string when crash reporting is
  /// disabled (no DSN configured). Same precedence as [apiBaseUrl]:
  /// compile-time `--dart-define=SENTRY_DSN=…` wins, then `.env`, else off.
  static const String _sentryCompiled =
      String.fromEnvironment('SENTRY_DSN', defaultValue: '');

  static String get sentryDsn {
    if (_sentryCompiled.isNotEmpty) return _sentryCompiled;
    // The Sentry DSN can legitimately be queried before Env.load() has been
    // awaited (e.g. CrashService.run wraps the whole bootstrap). Guard
    // against the "DotEnv has not been initialized" exception so the rest of
    // bootstrap can proceed instead of crashing into a black splash.
    try {
      return (dotenv.env['SENTRY_DSN'] ?? '').trim();
    } catch (_) {
      return '';
    }
  }
}
