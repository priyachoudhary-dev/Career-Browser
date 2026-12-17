import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'assessments/assessment_storage.dart';
import 'assessments/quiz_progress_store.dart';
import 'config/env.dart';
import 'data/appearance_store.dart';
import 'data/badge_store.dart';
import 'data/bookmark_store.dart';
import 'data/profession_cache.dart';
import 'data/recently_viewed.dart';
import 'data/streak_store.dart';
import 'screens/disclaimer_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/onboarding/onboarding_state.dart';
import 'screens/splash_screen.dart';
import 'services/crash_service.dart';
import 'services/streak_notifications.dart';
import 'theme/app_theme.dart';
import 'theme/theme_config.dart';
import 'theme/theme_service.dart';

Future<void> main() async {
  await CrashService.run(() async {
    WidgetsFlutterBinding.ensureInitialized();

    FlutterError.onError = (FlutterErrorDetails details) {
      debugPrint('[uncaught:flutter] ${details.exceptionAsString()}');
      if (details.stack != null) {
        debugPrint('${details.stack}');
      }
      CrashService.captureException(details.exception, details.stack);
    };
    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      debugPrint('[uncaught:platform] $error');
      debugPrint('$stack');
      CrashService.captureException(error, stack);
      return true;
    };

    await Env.load();
    final results = await Future.wait<dynamic>([
      ThemeService.instance.initialize(),
      AssessmentStorage.instance.warmUp(),
      BookmarkStore.instance.warmUp(),
      StreakStore.instance.warmUp(),
      BadgeStore.instance.warmUp(),
      RecentlyViewedStore.instance.warmUp(),
      QuizProgressStore.instance.warmUp(),
      AppearanceStore.instance.warmUp(),
      ProfessionCache.instance.warmUp(),
      SharedPreferences.getInstance(),
      OnboardingState.isCompleted(),
    ]);

    final prefs = results[results.length - 2] as SharedPreferences;
    final onboardingCompleted = results.last as bool;
    final disclaimerAccepted =
        prefs.getBool(DisclaimerScreen.acceptedPrefsKey) ?? false;

    runApp(CareerBrowserApp(
      disclaimerAccepted: disclaimerAccepted,
      onboardingCompleted: onboardingCompleted,
    ));

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await StreakNotifications.init();
        await StreakStore.instance.recordOpen();
        await BadgeStore.instance.evaluate();
      } catch (e, st) {
        debugPrint('[bootstrap:phase-b] $e');
        CrashService.captureException(e, st);
      }
    });
  });
}

class CareerBrowserApp extends StatelessWidget {
  const CareerBrowserApp({
    super.key,
    required this.disclaimerAccepted,
    required this.onboardingCompleted,
  });

  final bool disclaimerAccepted;
  final bool onboardingCompleted;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppearanceMode>(
      valueListenable: AppearanceStore.instance.mode,
      builder: (context, appearance, _) {
        return ValueListenableBuilder<ThemeConfig>(
          valueListenable: ThemeService.instance.notifier,
          builder: (context, config, _) {
            final darkConfig = AppTheme.darkConfig(config);
            return MaterialApp(
              title: 'Career Browser',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.build(config),
              darkTheme: AppTheme.buildDark(config),
              themeMode: _themeMode(appearance),
              builder: (context, child) {
                final isDark =
                    Theme.of(context).brightness == Brightness.dark;
                return AppTokens(
                  config: isDark ? darkConfig : config,
                  child: child ?? const SizedBox.shrink(),
                );
              },
              // Animated splash first, then routes to correct gate.
              home: _GateRouter(
                disclaimerAccepted: disclaimerAccepted,
                onboardingCompleted: onboardingCompleted,
              ),
            );
          },
        );
      },
    );
  }

  static ThemeMode _themeMode(AppearanceMode m) {
    switch (m) {
      case AppearanceMode.light:
        return ThemeMode.light;
      case AppearanceMode.dark:
        return ThemeMode.dark;
      case AppearanceMode.system:
        return ThemeMode.system;
    }
  }
}

/// Shows [SplashScreen] first, then fades into the correct gate screen.
class _GateRouter extends StatefulWidget {
  const _GateRouter({
    required this.disclaimerAccepted,
    required this.onboardingCompleted,
  });

  final bool disclaimerAccepted;
  final bool onboardingCompleted;

  @override
  State<_GateRouter> createState() => _GateRouterState();
}

class _GateRouterState extends State<_GateRouter> {
  late final Widget _gate;

  @override
  void initState() {
    super.initState();
    _gate = !widget.disclaimerAccepted
        ? const DisclaimerScreen.firstLaunch()
        : !widget.onboardingCompleted
            ? const OnboardingScreen()
            : const HomeScreen();
  }

  void _onSplashDone() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) => _gate,
        transitionsBuilder: (context, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SplashScreen(onDone: _onSplashDone);
  }
}
