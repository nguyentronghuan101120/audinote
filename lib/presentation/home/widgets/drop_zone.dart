import 'package:design_system/design_system.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:localization/localization.dart';

import '../../../utils/constants.dart';
import '../cubit/transcription_cubit.dart';
import '../cubit/transcription_state.dart';

/// A widget that wraps content and provides drag & drop functionality
/// for audio/video files.
class DropZone extends StatefulWidget {
  const DropZone({super.key, required this.child});

  final Widget child;

  @override
  State<DropZone> createState() => _DropZoneState();
}

class _DropZoneState extends State<DropZone> {
  bool _isDragging = false;

  /// Check if the file extension is supported
  bool _isValidFileExtension(String path) {
    final extension = path.split('.').last.toLowerCase();
    return kSupportedExtensions.contains(extension);
  }

  /// Handle file drop
  void _onFileDrop(String path) {
    if (_isValidFileExtension(path)) {
      final cubit = context.read<TranscriptionCubit>();
      cubit.setFileFromPath(path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TranscriptionCubit, TranscriptionState>(
      builder: (context, state) {
        // Don't allow drop when processing
        final canDrop = !state.result.isProcessing && !state.isStreaming;

        return DropTarget(
          onDragEntered: (details) {
            if (!canDrop) return;
            setState(() => _isDragging = true);
          },
          onDragExited: (details) {
            setState(() => _isDragging = false);
          },
          onDragDone: (details) {
            setState(() => _isDragging = false);
            if (!canDrop) return;

            // Only accept single file
            if (details.files.isNotEmpty) {
              final file = details.files.first;
              if (_isValidFileExtension(file.path)) {
                _onFileDrop(file.path);
              }
            }
          },
          child: Stack(
            children: [
              // Main content
              widget.child,

              // Drop zone overlay
              if (_isDragging && canDrop) const Positioned.fill(child: _DropOverlay()),
            ],
          ),
        );
      },
    );
  }
}

/// Overlay shown when dragging files over the drop zone
class _DropOverlay extends StatelessWidget {
  const _DropOverlay();

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: appColors.primary.withValues(alpha: 0.1),
        border: Border.all(
          color: appColors.primary,
          width: 3,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          decoration: BoxDecoration(
            color: appColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: appColors.overlay, blurRadius: 20, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.file_download_outlined, size: 64, color: appColors.primary),
              const SizedBox(height: 16),
              Text(
                LocaleKeys.audinote_dropFileHere.tr(),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: appColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                LocaleKeys.audinote_dropFileHint.tr(),
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: appColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
