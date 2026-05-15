import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:localization/localization.dart';

import '../../../models/whisper_model.dart';

/// Widget for displaying a single model item in settings
class ModelListItem extends StatelessWidget {
  const ModelListItem({
    super.key,
    required this.model,
    required this.onDownload,
    required this.onDelete,
    required this.onSelect,
    this.isOtherDownloading = false,
    this.isLoading = false,
  });

  final WhisperModel model;
  final VoidCallback onDownload;
  final VoidCallback onDelete;
  final VoidCallback onSelect;

  /// Whether another model is currently downloading
  final bool isOtherDownloading;

  /// Whether this model is currently being loaded
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Card(
      child: InkWell(
        onTap: model.isAvailable ? onSelect : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildRadio(context),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          model.type.displayName,
                          style: Theme.of(
                            context,
                          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          model.type.formattedSize,
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: appColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  _buildActionButton(context),
                ],
              ),
              if (model.isDownloading) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: model.downloadProgress,
                    minHeight: 4,
                    backgroundColor: appColors.progressBackground,
                    valueColor: AlwaysStoppedAnimation<Color>(appColors.primary),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${(model.downloadProgress * 100).toInt()}% ${LocaleKeys.audinote_downloading.tr().toLowerCase()}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: appColors.textSecondary),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadio(BuildContext context) {
    final appColors = context.appColors;

    // Show loading indicator when this model is being loaded
    if (isLoading) {
      return SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(appColors.primary),
        ),
      );
    }

    if (model.isActive) {
      return Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(shape: BoxShape.circle, color: appColors.primary),
        child: Icon(Icons.check, size: 16, color: appColors.onPrimary),
      );
    }

    if (model.isAvailable) {
      return Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: appColors.outline, width: 2),
        ),
      );
    }

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: appColors.outlineVariant, width: 2),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context) {
    final appColors = context.appColors;

    switch (model.status) {
      case WhisperModelStatus.notDownloaded:
        // Disable download button if another model is downloading
        return AppButton(
          label: LocaleKeys.audinote_download.tr(),
          onPressed: isOtherDownloading ? null : onDownload,
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.small,
        );
      case WhisperModelStatus.downloading:
        return TextButton(onPressed: onDelete, child: Text(LocaleKeys.audinote_cancel.tr()));
      case WhisperModelStatus.downloaded:
        return IconButton(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
          iconSize: 20,
          visualDensity: VisualDensity.compact,
        );
      case WhisperModelStatus.active:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: appColors.primaryVariant,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                LocaleKeys.audinote_inUse.tr(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: appColors.onPrimary),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
              iconSize: 20,
              visualDensity: VisualDensity.compact,
            ),
          ],
        );
    }
  }
}
