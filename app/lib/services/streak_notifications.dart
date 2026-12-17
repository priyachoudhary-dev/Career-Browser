import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Schedules the gentle once-a-day "keep your streak alive" nudge.
///
/// Strategy: every time the app opens, we cancel any pending nudge and
/// schedule a single one-shot for **tomorrow at 19:30 local time**. If the
/// user opens the app the next day, we cancel + reschedule again — meaning
/// they only ever see the notification on days they didn't open the app.
///
/// All public methods swallow failures and log via [debugPrint] — a missing
/// notification permission must never crash the streak path.
class StreakNotifications {
  static const _channelId = 'streak_reminders';
  static const _channelName = 'Daily streak';
  static const _channelDescription =
      'Gentle once-a-day reminder to keep exploring careers.';
  static const _notificationId = 1001;

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  /// Initialises the plugin and timezone db. Idempotent. Safe to call
  /// multiple times — only the first call performs work.
  static Future<void> init() async {
    if (_initialized) return;
    try {
      tzdata.initializeTimeZones();

      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const settings = InitializationSettings(android: android);
      await _plugin.initialize(settings);

      // Best-effort POST_NOTIFICATIONS request on Android 13+. If denied
      // we'll silently no-op every schedule call.
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (androidImpl != null) {
        try {
          await androidImpl.requestNotificationsPermission();
        } catch (e) {
          debugPrint('[streak-notif] permission request failed: $e');
        }
      }

      _initialized = true;
    } catch (e) {
      debugPrint('[streak-notif] init failed: $e');
    }
  }

  /// Cancels any pending nudge and queues a fresh one for tomorrow 19:30.
  ///
  /// Inexact alarms are used to avoid the heavyweight SCHEDULE_EXACT_ALARM
  /// permission — the nudge doesn't need to-the-minute precision.
  static Future<void> scheduleEveningNudge() async {
    if (!_initialized) {
      debugPrint('[streak-notif] not initialised; skipping schedule');
      return;
    }
    try {
      await _plugin.cancel(_notificationId);

      // Tomorrow at 19:30 *device-local* wall clock — converted to an
      // absolute UTC moment so the underlying scheduler doesn't depend on
      // the timezone DB knowing the device's IANA zone (which would need
      // an extra package to resolve reliably).
      final now = DateTime.now();
      final localTarget = DateTime(
        now.year,
        now.month,
        now.day,
        19,
        30,
      ).add(const Duration(days: 1));
      final scheduled = tz.TZDateTime.from(localTarget.toUtc(), tz.UTC);

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      );

      await _plugin.zonedSchedule(
        _notificationId,
        'Daily streak',
        'Keep your career-exploration streak alive — a quick swipe or two is enough.',
        scheduled,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      debugPrint('[streak-notif] schedule failed: $e');
    }
  }

  static Future<void> cancelAll() async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('[streak-notif] cancelAll failed: $e');
    }
  }
}
