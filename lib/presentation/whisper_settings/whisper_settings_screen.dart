import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:localization/localization.dart';

import '../../services/whisper_service.dart';
import '../../utils/constants.dart' show WhisperSupportedLanguages;
import 'cubit/whisper_settings_cubit.dart';
import 'cubit/whisper_settings_state.dart';
import 'widgets/model_dropdown.dart';

/// Whisper settings screen - model selection and language settings
class WhisperSettingsScreen extends StatelessWidget {
  const WhisperSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          WhisperSettingsCubit(whisperService: WhisperService.instance)..initialize(),
      child: const _WhisperSettingsContent(),
    );
  }
}

class _WhisperSettingsContent extends StatelessWidget {
  const _WhisperSettingsContent();

  Future<bool> _onWillPop(BuildContext context, WhisperSettingsCubit cubit) async {
    if (!cubit.isDownloading) {
      return true;
    }

    final appColors = context.appColors;

    // Show dialog to confirm
    final shouldPop = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(LocaleKeys.audinote_downloadInProgress.tr()),
        content: Text(LocaleKeys.audinote_downloadInProgressMessage.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(LocaleKeys.common_cancel.tr()),
          ),
          TextButton(
            onPressed: () async {
              // Cancel download and allow pop
              await cubit.cancelDownload();
              if (context.mounted) {
                Navigator.of(context).pop(true);
              }
            },
            child: Text(
              LocaleKeys.audinote_cancelDownload.tr(),
              style: TextStyle(color: appColors.error),
            ),
          ),
        ],
      ),
    );

    return shouldPop ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WhisperSettingsCubit>();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final canPop = await _onWillPop(context, cubit);
        if (canPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.audinote_whisperModels.tr()),
          leading: BlocBuilder<WhisperSettingsCubit, WhisperSettingsState>(
            builder: (context, state) {
              return IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () async {
                  final canPop = await _onWillPop(context, cubit);
                  if (canPop && context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
              );
            },
          ),
        ),
        body: const SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ModelSection(),
                SizedBox(height: 24),
                _LanguageSection(),
                SizedBox(height: 24),
                _AdvancedSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModelSection extends StatelessWidget {
  const _ModelSection();

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return BlocBuilder<WhisperSettingsCubit, WhisperSettingsState>(
      builder: (context, state) {
        final cubit = context.read<WhisperSettingsCubit>();

        if (state.isLoading) {
          return const Center(child: AppLoading());
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.inventory_2, color: appColors.primary),
                const SizedBox(width: 8),
                Text(
                  LocaleKeys.audinote_whisperModels.tr(),
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              LocaleKeys.audinote_selectModelDescription.tr(),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: appColors.textSecondary),
            ),
            const SizedBox(height: 16),
            ModelDropdown(
              models: state.models,
              activeModelId: state.activeModelId,
              onSelect: (model) => cubit.setActiveModel(model),
              onDownload: (model) => cubit.downloadModel(model),
              onDelete: (model) {
                if (model.isDownloading) {
                  cubit.cancelDownload();
                } else {
                  cubit.deleteModel(model);
                }
              },
              isOtherDownloading: cubit.isDownloading,
              loadingModelId: state.loadingModelId,
            ),
          ],
        );
      },
    );
  }
}

class _LanguageSection extends StatelessWidget {
  const _LanguageSection();

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return BlocBuilder<WhisperSettingsCubit, WhisperSettingsState>(
      builder: (context, state) {
        final cubit = context.read<WhisperSettingsCubit>();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.language, color: appColors.primary),
                const SizedBox(width: 8),
                Text(
                  LocaleKeys.audinote_transcribeLanguage.tr(),
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              LocaleKeys.audinote_selectLanguageDescription.tr(),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: appColors.textSecondary),
            ),
            const SizedBox(height: 16),
            AppDropdown<String?>(
              value: state.selectedLanguage,
              prefixIcon: const Icon(Icons.translate),
              items: WhisperSupportedLanguages.languages.entries.map((entry) {
                return AppDropdownItem<String?>(
                  value: entry.key == 'auto' ? null : entry.key,
                  label: entry.value,
                );
              }).toList(),
              onChanged: (value) {
                cubit.setSelectedLanguage(value);
              },
            ),
          ],
        );
      },
    );
  }
}

class _AdvancedSection extends StatelessWidget {
  const _AdvancedSection();

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return BlocBuilder<WhisperSettingsCubit, WhisperSettingsState>(
      builder: (context, state) {
        final cubit = context.read<WhisperSettingsCubit>();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.tune, color: appColors.primary),
                const SizedBox(width: 8),
                Text(
                  LocaleKeys.audinote_advancedSettings.tr(),
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // VAD Toggle
            _SettingToggle(
              title: LocaleKeys.audinote_enableVAD.tr(),
              subtitle: LocaleKeys.audinote_enableVADDescription.tr(),
              value: state.enableVAD,
              onChanged: (value) => cubit.setEnableVAD(value),
              icon: Icons.graphic_eq,
            ),
            const SizedBox(height: 12),
            // Parallel Processing Toggle
            _SettingToggle(
              title: LocaleKeys.audinote_enableParallelProcessing.tr(),
              subtitle: LocaleKeys.audinote_enableParallelProcessingDescription.tr(),
              value: state.enableParallelProcessing,
              onChanged: (value) => cubit.setEnableParallelProcessing(value),
              icon: Icons.speed,
            ),
          ],
        );
      },
    );
  }
}

class _SettingToggle extends StatelessWidget {
  const _SettingToggle({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: appColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: appColors.cardBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: appColors.iconMuted, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: appColors.iconMuted),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged, inactiveTrackColor: appColors.cardBackground),
        ],
      ),
    );
  }
}
