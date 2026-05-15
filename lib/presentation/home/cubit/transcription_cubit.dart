import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/transcription_result.dart';
import '../../../services/whisper_service.dart';
import '../../../utils/constants.dart';
import 'transcription_state.dart';

/// Cubit for transcription logic
class TranscriptionCubit extends Cubit<TranscriptionState> {
  TranscriptionCubit({WhisperService? whisperService})
    : _whisperService = whisperService ?? WhisperService.instance,
      super(const TranscriptionState()) {
    // Load persisted language on initialization
    _loadSelectedLanguage();
  }

  final WhisperService _whisperService;

  /// Stream subscription for transcription progress
  StreamSubscription<TranscriptionResult>? _transcriptionSubscription;

  /// Load selected language from SharedPreferences
  Future<void> _loadSelectedLanguage() async {
    final language = await _whisperService.getSelectedLanguage();
    emit(state.copyWith(selectedLanguage: language));
  }

  /// Pick a file using file picker
  Future<void> pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: kSupportedExtensions,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final path = result.files.first.path;
        if (path != null) {
          emit(state.copyWith(selectedFile: File(path), result: TranscriptionResult.idle()));
        }
      }
    } on PlatformException catch (e) {
      emit(state.copyWith(result: TranscriptionResult.error('Failed to pick file: ${e.message}')));
    }
  }

  /// Set file from path (used for drag & drop)
  void setFileFromPath(String path) {
    final file = File(path);
    if (file.existsSync()) {
      emit(state.copyWith(selectedFile: file, result: TranscriptionResult.idle()));
    }
  }

  /// Clear selected file
  void clearSelectedFile() {
    emit(state.copyWith(selectedFile: null, result: TranscriptionResult.idle()));
  }

  /// Set selected language (persisted to SharedPreferences)
  Future<void> setSelectedLanguage(String? language) async {
    await _whisperService.setSelectedLanguage(language);
    emit(state.copyWith(selectedLanguage: language));
  }

  /// Start transcription
  Future<void> startTranscription() async {
    if (!state.canStartTranscription) return;

    // Always get the latest language from SharedPreferences
    // This ensures we use the most recent setting even if user changed it in Settings
    final language = await _whisperService.getSelectedLanguage();

    // Update state with latest language
    emit(state.copyWith(selectedLanguage: language));

    // Reset streaming state
    emit(
      state.copyWith(
        result: TranscriptionResult.processing(progress: 0.0, filePath: state.selectedFile!.path),
        streamingText: '',
        segments: [],
      ),
    );

    _transcriptionSubscription?.cancel();
    _transcriptionSubscription = _whisperService
        .transcribe(filePath: state.selectedFile!.path, language: language)
        .listen(
          (result) {
            if (result.isStreaming && result.segment != null) {
              // Accumulate streaming segments
              final newSegments = [...state.segments, result.segment!];
              final newText = state.streamingText + result.segment!.text;
              emit(state.copyWith(result: result, segments: newSegments, streamingText: newText));
            } else {
              emit(state.copyWith(result: result));
            }
          },
          onError: (error) {
            emit(state.copyWith(result: TranscriptionResult.error(error.toString())));
          },
        );
  }

  /// Cancel ongoing transcription
  Future<void> cancelTranscription() async {
    if (!state.canCancelTranscription) return;

    await _transcriptionSubscription?.cancel();
    _transcriptionSubscription = null;

    await _whisperService.cancelTranscription();

    emit(state.copyWith(result: TranscriptionResult.cancelled()));
  }

  /// Copy transcription result to clipboard
  Future<void> copyToClipboard() async {
    String textToCopy;
    switch (state.displayMode) {
      case TranscriptionDisplayMode.rawText:
        textToCopy = state.displayText;
      case TranscriptionDisplayMode.inlineTimestamp:
        textToCopy = state.displayTextWithTimestamps;
      case TranscriptionDisplayMode.listView:
        textToCopy = state.displayTextWithTimestamps;
    }
    if (textToCopy.isEmpty) return;

    await Clipboard.setData(ClipboardData(text: textToCopy));
  }

  /// Set display mode for transcription result
  void setDisplayMode(TranscriptionDisplayMode mode) {
    emit(state.copyWith(displayMode: mode));
  }

  /// Reset to initial state
  void reset() {
    _transcriptionSubscription?.cancel();
    _transcriptionSubscription = null;
    emit(const TranscriptionState());
  }

  @override
  Future<void> close() {
    _transcriptionSubscription?.cancel();
    return super.close();
  }
}
