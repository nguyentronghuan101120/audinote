import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:localization/localization.dart';

import '../../../models/transcription_result.dart';
import '../cubit/transcription_cubit.dart';
import '../cubit/transcription_state.dart';

/// Widget for displaying transcription result
class ResultView extends StatelessWidget {
  const ResultView({super.key});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return BlocBuilder<TranscriptionCubit, TranscriptionState>(
      builder: (context, state) {
        final cubit = context.read<TranscriptionCubit>();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context, state, cubit, appColors),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: appColors.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: appColors.cardBorder),
                ),
                child: _buildContent(context, state),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(
    BuildContext context,
    TranscriptionState state,
    TranscriptionCubit cubit,
    AppColorsExtension appColors,
  ) {
    return Row(
      children: [
        // Title and streaming indicator
        Expanded(
          child: Row(
            children: [
              if (state.isStreaming) ...[
                const SizedBox(width: 8),
                const SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 4),
                Text(
                  LocaleKeys.audinote_streaming.tr(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: appColors.primary),
                ),
              ],
            ],
          ),
        ),
        // Display mode toggle (only show when there's content with segments)
        if (state.hasDisplayText && state.hasSegments) ...[
          _DisplayModeToggle(currentMode: state.displayMode, onModeChanged: cubit.setDisplayMode),
          const SizedBox(width: 8),
        ],
        // Copy button
        if (state.hasDisplayText)
          TextButton.icon(
            onPressed: () async {
              await cubit.copyToClipboard();
              if (context.mounted) {
                AppSnackbar.success(context, LocaleKeys.audinote_copiedToClipboard.tr());
              }
            },
            icon: const Icon(Icons.copy, size: 18),
            label: Text(LocaleKeys.audinote_copy.tr()),
          ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, TranscriptionState state) {
    final appColors = context.appColors;
    final result = state.result;

    if (result.hasError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: appColors.error),
            const SizedBox(height: 16),
            Text(
              result.errorMessage ?? LocaleKeys.audinote_errorOccurred.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: appColors.error),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (result.isCancelled) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cancel_outlined, size: 48, color: appColors.textSecondary),
            const SizedBox(height: 16),
            Text(
              LocaleKeys.audinote_cancelled.tr(),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: appColors.textSecondary),
            ),
          ],
        ),
      );
    }

    // Show content based on display mode
    if (state.hasDisplayText) {
      return _buildDisplayContent(context, state);
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.text_snippet_outlined, size: 48, color: appColors.textSecondary),
          const SizedBox(height: 16),
          Text(
            LocaleKeys.audinote_resultPlaceholder.tr(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: appColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildDisplayContent(BuildContext context, TranscriptionState state) {
    switch (state.displayMode) {
      case TranscriptionDisplayMode.rawText:
        return _RawTextView(state: state);
      case TranscriptionDisplayMode.inlineTimestamp:
        return _InlineTimestampView(state: state);
      case TranscriptionDisplayMode.listView:
        return _ListViewDisplay(state: state);
    }
  }
}

/// Toggle button for display mode selection
class _DisplayModeToggle extends StatelessWidget {
  const _DisplayModeToggle({required this.currentMode, required this.onModeChanged});

  final TranscriptionDisplayMode currentMode;
  final ValueChanged<TranscriptionDisplayMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: appColors.cardBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: appColors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ModeButton(
            icon: Icons.text_fields,
            tooltip: LocaleKeys.audinote_displayModeRawText.tr(),
            isSelected: currentMode == TranscriptionDisplayMode.rawText,
            onTap: () => onModeChanged(TranscriptionDisplayMode.rawText),
          ),
          _ModeButton(
            icon: Icons.schedule,
            tooltip: LocaleKeys.audinote_displayModeInlineTimestamp.tr(),
            isSelected: currentMode == TranscriptionDisplayMode.inlineTimestamp,
            onTap: () => onModeChanged(TranscriptionDisplayMode.inlineTimestamp),
          ),
          _ModeButton(
            icon: Icons.list,
            tooltip: LocaleKeys.audinote_displayModeListView.tr(),
            isSelected: currentMode == TranscriptionDisplayMode.listView,
            onTap: () => onModeChanged(TranscriptionDisplayMode.listView),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.icon,
    required this.tooltip,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isSelected ? appColors.primary.withValues(alpha: 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 18, color: isSelected ? appColors.primary : appColors.iconMuted),
        ),
      ),
    );
  }
}

/// Raw text view (no timestamps)
class _RawTextView extends StatelessWidget {
  const _RawTextView({required this.state});

  final TranscriptionState state;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      reverse: state.isStreaming,
      child: SelectableText(state.displayText, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}

/// Inline timestamp view
class _InlineTimestampView extends StatelessWidget {
  const _InlineTimestampView({required this.state});

  final TranscriptionState state;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    // If no segments, fall back to raw text
    if (!state.hasSegments) {
      return _RawTextView(state: state);
    }

    return SingleChildScrollView(
      reverse: state.isStreaming,
      child: SelectableText.rich(
        TextSpan(
          children: state.segments.map((segment) {
            return TextSpan(
              children: [
                TextSpan(
                  text: '[${segment.formattedStartTime}] ',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: appColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                TextSpan(text: '${segment.text}\n', style: Theme.of(context).textTheme.bodyMedium),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

/// List view with separate timestamps (clickable segments)
class _ListViewDisplay extends StatelessWidget {
  const _ListViewDisplay({required this.state});

  final TranscriptionState state;

  @override
  Widget build(BuildContext context) {
    // If no segments, fall back to raw text
    if (!state.hasSegments) {
      return _RawTextView(state: state);
    }

    return ListView.separated(
      reverse: state.isStreaming,
      itemCount: state.segments.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final segment = state.isStreaming
            ? state.segments[state.segments.length - 1 - index]
            : state.segments[index];
        return _SegmentTile(segment: segment);
      },
    );
  }
}

/// Individual segment tile for list view
class _SegmentTile extends StatelessWidget {
  const _SegmentTile({required this.segment});

  final TranscriptionSegment segment;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return InkWell(
      onTap: () => _copySegment(context),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: appColors.cardBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: appColors.cardBorder.withValues(alpha: 0.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timestamp badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: appColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                segment.formattedStartTime,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: appColors.primary,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'monospace',
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Text content
            Expanded(
              child: SelectableText(segment.text, style: Theme.of(context).textTheme.bodyMedium),
            ),
            // Copy icon
            Icon(Icons.copy, size: 16, color: appColors.iconMuted),
          ],
        ),
      ),
    );
  }

  void _copySegment(BuildContext context) {
    final textToCopy = '[${segment.formattedStartTime}] ${segment.text}';
    Clipboard.setData(ClipboardData(text: textToCopy));
    AppSnackbar.success(context, LocaleKeys.audinote_copiedToClipboard.tr());
  }
}
