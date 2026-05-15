# Audinote

Audio transcription app using Whisper AI models.

## Getting Started

1. From the monorepo root, run:

   ```bash
   melos bootstrap
   ```

2. Run the app:
   ```bash
   cd apps/audinote
   flutter run
   ```

## Configuration

- **App Config**: `lib/config/app_config.dart`
- **Routes**: `lib/config/routes.dart`
- **Translations**: `assets/translations/`

## Features Used

- Splash Screen
- Onboarding Flow
- Settings (with custom Whisper Settings section)

## Custom Settings

Audinote extends the base Settings package with a custom "Whisper Models" section:

```dart
// lib/config/app_config.dart
SettingsConfig get settingsConfig => SettingsConfig(
  // ... base config ...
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
```

This demonstrates how apps can add custom settings sections while inheriting the base Settings package functionality.
