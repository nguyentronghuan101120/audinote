import 'dart:io';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../models/transcription_result.dart';

part 'transcription_state.freezed.dart';

/// Display mode for transcription result
enum TranscriptionDisplayMode {
  /// Raw text only (no timestamps)
  rawText,

  /// Inline timestamps before each segment (e.g., [00:15] Hello world)
  inlineTimestamp,

  /// List view with separate timestamps (clickable segments)
  listView,
}

@freezed
sealed class TranscriptionState with _$TranscriptionState {
  const factory TranscriptionState({
    @Default(TranscriptionResult(status: TranscriptionStatus.idle)) TranscriptionResult result,
    File? selectedFile,
    String? selectedLanguage,
    @Default('') String streamingText,
    @Default([]) List<TranscriptionSegment> segments,
    @Default(TranscriptionDisplayMode.rawText) TranscriptionDisplayMode displayMode,
  }) = _TranscriptionState;

  const TranscriptionState._();

  /// Selected file name
  String? get selectedFileName => selectedFile?.path.split('/').last;

  /// Check if a file is selected
  bool get hasSelectedFile => selectedFile != null;

  /// Check if can start transcription
  bool get canStartTranscription => hasSelectedFile && !result.isProcessing && !result.isStreaming;

  /// Check if can cancel transcription
  bool get canCancelTranscription => result.isProcessing || result.isStreaming;

  /// Check if streaming is in progress
  bool get isStreaming => result.isStreaming || (result.isProcessing && streamingText.isNotEmpty);

  /// Get display text (streaming or final)
  String get displayText => result.isCompleted ? result.text : streamingText;

  /// Get display text with inline timestamps
  String get displayTextWithTimestamps {
    if (segments.isEmpty) return displayText;
    return segments.map((s) => '[${s.formattedStartTime}] ${s.text}').join('\n');
  }

  /// Check if has display text
  bool get hasDisplayText => displayText.isNotEmpty;

  /// Check if has segments for timeline display
  bool get hasSegments => segments.isNotEmpty;
}
