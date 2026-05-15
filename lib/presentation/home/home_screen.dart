import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:settings/settings.dart';

import '../../services/whisper_service.dart';
import 'cubit/transcription_cubit.dart';
import 'cubit/transcription_state.dart';
import 'widgets/drop_zone.dart';
import 'widgets/file_picker_button.dart';
import 'widgets/result_view.dart';
import 'widgets/transcription_progress.dart';

/// Home screen - main screen for transcription
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _onSettingsPressed(BuildContext context, TranscriptionState state) {
    if (state.result.isProcessing || state.isStreaming) {
      // Show warning dialog when transcription is in progress
      AppDialog.show(
        context: context,
        title: LocaleKeys.common_warning.tr(),
        message: LocaleKeys.audinote_transcriptionInProgress.tr(),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(LocaleKeys.common_ok.tr()),
          ),
        ],
      );
    } else {
      context.push(SettingsRoutes.settings);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TranscriptionCubit(whisperService: WhisperService.instance),
      child: BlocBuilder<TranscriptionCubit, TranscriptionState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: Text(LocaleKeys.audinote_name.tr()),
              actions: [
                IconButton(
                  onPressed: () => _onSettingsPressed(context, state),
                  icon: const Icon(Icons.settings),
                  tooltip: LocaleKeys.common_settings.tr(),
                ),
              ],
            ),
            body: DropZone(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: const [
                      FilePickerButton(),
                      SizedBox(height: 16),
                      _ActionButtons(),
                      SizedBox(height: 16),
                      TranscriptionProgress(),
                      SizedBox(height: 16),
                      Expanded(child: ResultView()),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TranscriptionCubit, TranscriptionState>(
      builder: (context, state) {
        final cubit = context.read<TranscriptionCubit>();

        return Row(
          children: [
            Expanded(
              child: AppButton(
                label: LocaleKeys.audinote_transcribe.tr(),
                onPressed: state.canStartTranscription ? cubit.startTranscription : null,
                icon: const Icon(Icons.play_arrow),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppButton(
                label: LocaleKeys.audinote_cancel.tr(),
                onPressed: state.canCancelTranscription ? cubit.cancelTranscription : null,
                icon: const Icon(Icons.close),
                variant: AppButtonVariant.outlined,
              ),
            ),
          ],
        );
      },
    );
  }
}
