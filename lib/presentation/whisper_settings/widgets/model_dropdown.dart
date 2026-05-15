import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:localization/localization.dart';

import '../../../models/whisper_model.dart';

/// Custom dropdown for selecting Whisper models
class ModelDropdown extends StatelessWidget {
  const ModelDropdown({
    super.key,
    required this.models,
    required this.activeModelId,
    required this.onSelect,
    required this.onDownload,
    required this.onDelete,
    this.isOtherDownloading = false,
    this.loadingModelId,
  });

  final List<WhisperModel> models;
  final String? activeModelId;
  final ValueChanged<WhisperModel> onSelect;
  final ValueChanged<WhisperModel> onDownload;
  final ValueChanged<WhisperModel> onDelete;
  final bool isOtherDownloading;
  final String? loadingModelId;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    final activeModel = models.cast<WhisperModel?>().firstWhere(
      (m) => m?.id == activeModelId,
      orElse: () => null,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Current selection display
        Container(
          decoration: BoxDecoration(
            color: appColors.cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: appColors.cardBorder),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 16),
              childrenPadding: EdgeInsets.zero,
              initiallyExpanded: false,
              title: _buildSelectedModelDisplay(context, activeModel),
              children: models.map((model) {
                return _ModelDropdownItem(
                  model: model,
                  isActive: model.id == activeModelId,
                  isLoading: model.id == loadingModelId,
                  isOtherDownloading: isOtherDownloading,
                  onSelect: () => onSelect(model),
                  onDownload: () => onDownload(model),
                  onDelete: () => onDelete(model),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedModelDisplay(BuildContext context, WhisperModel? model) {
    final appColors = context.appColors;

    if (model == null) {
      return Text(
        LocaleKeys.audinote_selectModel.tr(),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: appColors.textSecondary),
      );
    }

    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: appColors.primary),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '${model.tier.displayName} - ${model.type.displayName} (${model.formattedSize})',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}

/// Individual model item in dropdown
class _ModelDropdownItem extends StatelessWidget {
  const _ModelDropdownItem({
    required this.model,
    required this.isActive,
    required this.isLoading,
    required this.isOtherDownloading,
    required this.onSelect,
    required this.onDownload,
    required this.onDelete,
  });

  final WhisperModel model;
  final bool isActive;
  final bool isLoading;
  final bool isOtherDownloading;
  final VoidCallback onSelect;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return InkWell(
      onTap: model.isAvailable && !isLoading ? onSelect : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? appColors.primary.withValues(alpha: 0.08) : null,
          border: Border(top: BorderSide(color: appColors.divider, width: 0.5)),
        ),
        child: Row(
          children: [
            // Radio indicator
            _buildRadio(context),
            const SizedBox(width: 12),
            // Model info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tier badge + Model name
                  Row(
                    children: [
                      _buildTierBadge(context),
                      const SizedBox(width: 8),
                      Text(
                        model.type.displayName,
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${model.formattedSize})',
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: appColors.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Description
                  Text(
                    model.tier.description,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: appColors.textSecondary),
                  ),
                  // Progress bar when downloading
                  if (model.isDownloading) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: model.downloadProgress,
                        minHeight: 3,
                        backgroundColor: appColors.progressBackground,
                        valueColor: AlwaysStoppedAnimation<Color>(appColors.primary),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(model.downloadProgress * 100).toInt()}%',
                      style: Theme.of(
                        context,
                      ).textTheme.labelSmall?.copyWith(color: appColors.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            // Action button
            _buildActionButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTierBadge(BuildContext context) {
    final appColors = context.appColors;
    final Color badgeColor;
    final IconData icon;

    switch (model.tier) {
      case ModelTier.fast:
        badgeColor = appColors.success;
        icon = Icons.bolt;
      case ModelTier.balanced:
        badgeColor = appColors.primary;
        icon = Icons.balance;
      case ModelTier.accurate:
        badgeColor = appColors.warning;
        icon = Icons.stars;
      case ModelTier.best:
        badgeColor = appColors.error;
        icon = Icons.workspace_premium;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: badgeColor),
          const SizedBox(width: 4),
          Text(
            model.tier.displayName,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: badgeColor, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildRadio(BuildContext context) {
    final appColors = context.appColors;

    if (isLoading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(appColors.primary),
        ),
      );
    }

    if (isActive) {
      return Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(shape: BoxShape.circle, color: appColors.primary),
        child: Icon(Icons.check, size: 14, color: appColors.onPrimary),
      );
    }

    if (model.isAvailable) {
      return Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: appColors.outline, width: 2),
        ),
      );
    }

    return Container(
      width: 20,
      height: 20,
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
        return SizedBox(
          height: 32,
          child: TextButton(
            onPressed: isOtherDownloading ? null : onDownload,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              minimumSize: Size.zero,
            ),
            child: Text(
              LocaleKeys.audinote_download.tr(),
              style: TextStyle(
                color: isOtherDownloading ? appColors.textDisabled : appColors.primary,
              ),
            ),
          ),
        );

      case WhisperModelStatus.downloading:
        return SizedBox(
          height: 32,
          child: TextButton(
            onPressed: onDelete,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              minimumSize: Size.zero,
            ),
            child: Text(LocaleKeys.audinote_cancel.tr(), style: TextStyle(color: appColors.error)),
          ),
        );

      case WhisperModelStatus.downloaded:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: appColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.check, size: 14, color: appColors.primary),
            ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline, size: 18),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
          ],
        );

      case WhisperModelStatus.active:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: appColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                LocaleKeys.audinote_inUse.tr(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: appColors.onPrimary),
              ),
            ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline, size: 18),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
          ],
        );
    }
  }
}
