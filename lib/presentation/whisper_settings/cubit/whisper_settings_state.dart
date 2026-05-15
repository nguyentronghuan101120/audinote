import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../models/whisper_model.dart';

part 'whisper_settings_state.freezed.dart';

@freezed
sealed class WhisperSettingsState with _$WhisperSettingsState {
  const factory WhisperSettingsState({
    @Default([]) List<WhisperModel> models,
    WhisperModelType? activeModel,
    String? activeModelId,
    String? selectedLanguage,
    @Default(false) bool isLoading,

    /// Model currently being loaded (null if not loading)
    String? loadingModelId,

    /// Enable Voice Activity Detection (skip silence)
    @Default(true) bool enableVAD,

    /// Enable parallel processing for long audio
    @Default(true) bool enableParallelProcessing,
  }) = _WhisperSettingsState;
}
