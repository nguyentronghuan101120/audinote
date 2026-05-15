import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:settings/settings.dart';

import 'routes.dart';

/// App configuration implementing the BaseAppConfig contract.
class AppConfig extends BaseAppConfig {
  @override
  String get appTitle => 'Audinote';

  // Custom blue theme for Audinote
  @override
  AppThemeConfig get themeConfig => AppThemeConfig(
    primary: const Color(0xFF1565C0), // Blue 800
    primaryVariant: const Color(0xFF42A5F5), // Blue 400
    secondary: const Color(0xFFBBDEFB), // Blue 100
    background: const Color(0xFFE3F2FD), // Blue 50
  );

  @override
  SplashConfig get splashConfig => SplashConfig(
    logo: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
    appName: appTitle,
  );

  @override
  OnboardingConfig get onboardingConfig => OnboardingConfig(
    featureSlides: [
      FeatureSlide(
        titleKey: LocaleKeys.audinote_onboarding_welcomeTitle,
        descriptionKey: LocaleKeys.audinote_onboarding_welcomeDescription,
        image: _buildFeatureIcon(Icons.waving_hand, const Color(0xFF1565C0)),
      ),
      FeatureSlide(
        titleKey: LocaleKeys.audinote_onboarding_feature1Title,
        descriptionKey: LocaleKeys.audinote_onboarding_feature1Description,
        image: _buildFeatureIcon(Icons.mic, const Color(0xFF2E7D32)),
      ),
      FeatureSlide(
        titleKey: LocaleKeys.audinote_onboarding_feature2Title,
        descriptionKey: LocaleKeys.audinote_onboarding_feature2Description,
        image: _buildFeatureIcon(Icons.translate, const Color(0xFFE65100)),
      ),
      FeatureSlide(
        titleKey: LocaleKeys.audinote_onboarding_getStartedTitle,
        descriptionKey: LocaleKeys.audinote_onboarding_getStartedDescription,
        image: _buildFeatureIcon(Icons.rocket_launch, const Color(0xFF7B1FA2)),
      ),
    ],
    // No permissions needed for now - app uses file picker which doesn't require permissions
    permissions: [],
  );

  /// Build a feature icon widget for onboarding slides
  static Widget _buildFeatureIcon(IconData icon, Color color) {
    return Container(
      width: 160,
      height: 160,
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
      child: Icon(icon, size: 80, color: color),
    );
  }

  @override
  SettingsConfig get settingsConfig => SettingsConfig(
    privacyPolicyUrl: 'https://audinote.app/privacy',
    termsOfServiceUrl: 'https://audinote.app/terms',
    supportEmail: 'support@audinote.app',
    appStoreUrl: 'https://apps.apple.com/app/audinote/id6530463679',
    playStoreUrl: 'https://play.google.com/store/apps/details?id=com.audinote',
    shareAppMessage: LocaleKeys.audinote_shareMessage.tr(),
    // Auto-update feed URL for Sparkle (macOS) / WinSparkle (Windows)
    // Using a FIXED release tag (audinote-latest) - this URL never changes between versions
    // The appcast.xml in this release is updated with each new version
    updateFeedUrl:
        'https://github.com/nguyentronghuan101120/app-releases/releases/download/audinote-latest/appcast.xml',
    customSections: [
      CustomSettingsSection(
        title: LocaleKeys.audinote_whisperModels.tr(),
        child: Builder(
          builder: (context) => SettingsTile(
            icon: Icons.mic,
            title: LocaleKeys.audinote_whisperModels.tr(),
            subtitle: LocaleKeys.audinote_selectModelDescription.tr(),
            onTap: () => context.push(AppRoutes.whisperSettings),
            showDivider: false,
          ),
        ),
      ),
    ],
  );

  @override
  List<RouteBase> get routes => AppRoutes.routes(
    splashConfig: splashConfig,
    onboardingConfig: onboardingConfig,
    settingsConfig: settingsConfig,
  );

  @override
  String get initialRoute => '/';
}
