import 'package:core/core.dart';
import 'package:go_router/go_router.dart';
import 'package:onboarding/onboarding.dart';
import 'package:settings/settings.dart';
import 'package:splash/splash.dart';

import '../presentation/home/home_screen.dart';
import '../presentation/whisper_settings/whisper_settings_screen.dart';

/// App routes configuration.
class AppRoutes {
  static const home = '/home';
  static const whisperSettings = '/whisper-settings';

  static List<RouteBase> routes({
    required SplashConfig splashConfig,
    required OnboardingConfig onboardingConfig,
    required SettingsConfig settingsConfig,
  }) {
    return [
      // Splash
      ...SplashRoutes.routes(config: splashConfig, homeRoute: home),

      // Onboarding
      ...OnboardingRoutes.routes(config: onboardingConfig, homeRoute: home),

      // Home
      GoRoute(path: home, builder: (context, state) => const HomeScreen()),

      // Whisper Settings (app-specific)
      GoRoute(path: whisperSettings, builder: (context, state) => const WhisperSettingsScreen()),

      // Settings (from feature package)
      ...SettingsRoutes.routes(config: settingsConfig),
    ];
  }
}
