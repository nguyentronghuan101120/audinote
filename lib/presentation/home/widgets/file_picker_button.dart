import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:localization/localization.dart';

import '../../../utils/constants.dart';
import '../cubit/transcription_cubit.dart';
import '../cubit/transcription_state.dart';

/// Button widget for picking audio/video files
class FilePickerButton extends StatelessWidget {
  const FilePickerButton({super.key});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return BlocBuilder<TranscriptionCubit, TranscriptionState>(
      builder: (context, state) {
        final cubit = context.read<TranscriptionCubit>();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButton(
              label: LocaleKeys.audinote_selectFile.tr(),
              onPressed: state.result.isProcessing ? null : cubit.pickFile,
              icon: const Icon(Icons.folder_open),
            ),
            if (state.hasSelectedFile) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: appColors.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(_getFileIcon(state.selectedFileName ?? ''), color: appColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        state.selectedFileName ?? '',
                        style: Theme.of(context).textTheme.bodyMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      onPressed: state.result.isProcessing ? null : cubit.clearSelectedFile,
                      icon: const Icon(Icons.close),
                      iconSize: 20,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  IconData _getFileIcon(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();

    if (kSupportedVideoExtensions.contains(extension)) {
      return Icons.video_file;
    }
    return Icons.audio_file;
  }
}
