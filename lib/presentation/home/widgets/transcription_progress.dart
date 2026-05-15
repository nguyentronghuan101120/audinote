import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:localization/localization.dart';

import '../cubit/transcription_cubit.dart';
import '../cubit/transcription_state.dart';

/// Widget for displaying transcription progress
class TranscriptionProgress extends StatelessWidget {
  const TranscriptionProgress({super.key});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return BlocBuilder<TranscriptionCubit, TranscriptionState>(
      builder: (context, state) {
        final result = state.result;

        if (!result.isProcessing) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  LocaleKeys.audinote_processing.tr(),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  result.progressPercentage,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: appColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: result.progress,
                minHeight: 8,
                backgroundColor: appColors.progressBackground,
                valueColor: AlwaysStoppedAnimation<Color>(appColors.primary),
              ),
            ),
          ],
        );
      },
    );
  }
}
