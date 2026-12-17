import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import '../config/env.dart';

/// Wraps Sentry initialisation around the app's `runApp` entry point.
///
/// Disabled-by-default: when `Env.sentryDsn` is empty, [run] simply awaits
/// the [entry] callback without touching Sentry. To enable crash reporting
/// later, drop a `SENTRY_DSN=https://…@sentry.io/…` line into `app/.env`
/// (or pass `--dart-define=SENTRY_DSN=…` at build time) — no code changes.
///
/// Privacy:
///   * `sendDefaultPii = false` — no IPs / device IDs leak.
///   * Only stack traces and breadcrumbs are sent; the in-app feedback form
///     posts to our own backend, never through Sentry.
class CrashService {
  CrashService._();

  /// True iff a DSN is configured. Computed once at startup.
  static bool _enabled = false;

  /// Initialise Sentry (if configured) and run [entry] inside its zone.
  ///
  /// Never throws — if Sentry init blows up, we log to debug console and
  /// fall back to running [entry] directly so the app always starts.
  static Future<void> run(FutureOr<void> Function() entry) async {
    final dsn = Env.sentryDsn;
    if (dsn.isEmpty) {
      _enabled = false;
      await entry();
      return;
    }
    try {
      await SentryFlutter.init(
        (options) {
          options.dsn = dsn;
          options.sendDefaultPii = false;
          options.tracesSampleRate = 0.1;
          options.attachThreads = true;
        },
        appRunner: () async {
          await entry();
        },
      );
      _enabled = true;
    } catch (e, st) {
      debugPrint('CrashService: Sentry init failed ($e); continuing without crash reporting.');
      debugPrint(st.toString());
      _enabled = false;
      await entry();
    }
  }

  /// Capture an arbitrary error. No-op when Sentry is disabled.
  static Future<void> captureException(Object e, [StackTrace? st]) async {
    if (!_enabled) return;
    try {
      await Sentry.captureException(e, stackTrace: st);
    } catch (err) {
      debugPrint('CrashService: captureException failed: $err');
    }
  }
}
