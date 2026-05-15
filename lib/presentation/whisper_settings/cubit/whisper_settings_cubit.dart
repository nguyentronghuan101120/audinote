import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/whisper_model.dart';
import '../../../services/whisper_service.dart';
import 'whisper_settings_state.dart';

/// Cubit for Whisper settings and model management
class WhisperSettingsCubit extends Cubit<WhisperSettingsState> {
  WhisperSettingsCubit({WhisperService? whisperService})
    : _whisperService = whisperService ?? WhisperService.instance,
      super(const WhisperSettingsState());

  final WhisperService _whisperService;

  /// Download subscription
  StreamSubscription<double>? _downloadSubscription;

  /// Currently downloading model type
  WhisperModelType? _downloadingModel;

  void _log(String message) {
    developer.log('[WhisperSettingsCubit] $message', name: 'Audinote');
    // ignore: avoid_print
    print('[WhisperSettingsCubit] $message');
  }

  /// Check if any download is in progress
  bool get isDownloading => _downloadingModel != null;

  /// Get currently downloading model
  WhisperModelType? get downloadingModel => _downloadingModel;

  /// Initialize settings
  Future<void> initialize() async {
    emit(state.copyWith(isLoading: true));
    await _loadModels();
    await _loadActiveModel();
    await _loadAdvancedSettings();
    emit(state.copyWith(isLoading: false));
  }

  /// Load advanced settings (VAD, parallel processing, language)
  Future<void> _loadAdvancedSettings() async {
    final enableVAD = await _whisperService.getEnableVAD();
    final enableParallelProcessing = await _whisperService.getEnableParallelProcessing();
    final selectedLanguage = await _whisperService.getSelectedLanguage();
    emit(
      state.copyWith(
        enableVAD: enableVAD,
        enableParallelProcessing: enableParallelProcessing,
        selectedLanguage: selectedLanguage,
      ),
    );
  }

  /// Load models and their status
  Future<void> _loadModels() async {
    final downloadedModelNames = await _whisperService.getDownloadedModelNames();
    final activeModelName = await _whisperService.getActiveModelName();

    final models = <WhisperModel>[];

    for (final type in WhisperModelType.values) {
      final isDownloaded = downloadedModelNames.contains(type.internalName);
      final isActive = activeModelName == type.internalName;

      models.add(
        WhisperModel(
          type: type,
          status: isActive
              ? WhisperModelStatus.active
              : isDownloaded
              ? WhisperModelStatus.downloaded
              : WhisperModelStatus.notDownloaded,
        ),
      );
    }

    emit(state.copyWith(models: models));
  }

  /// Load active model
  Future<void> _loadActiveModel() async {
    final activeModelName = await _whisperService.getActiveModelName();
    final activeModel = await _whisperService.getActiveModel();
    emit(state.copyWith(activeModel: activeModel, activeModelId: activeModelName));
    _updateModelStatuses();
  }

  /// Update model statuses based on active model
  void _updateModelStatuses() {
    final activeId = state.activeModelId;
    final models = state.models.map((model) {
      if (model.id == activeId) {
        return model.copyWith(status: WhisperModelStatus.active);
      } else if (model.status == WhisperModelStatus.active) {
        return model.copyWith(status: WhisperModelStatus.downloaded);
      }
      return model;
    }).toList();

    emit(state.copyWith(models: models));
  }

  /// Download a model
  /// Returns false if another download is in progress
  Future<bool> downloadModel(WhisperModel model) async {
    // Check if already downloading
    if (isDownloading) return false;

    // Set downloading model
    _downloadingModel = model.type;

    // Update status to downloading
    _updateModelStatus(model.type, WhisperModelStatus.downloading);

    // Cancel any existing subscription
    await _downloadSubscription?.cancel();
    _downloadSubscription = null;

    try {
      _downloadSubscription = _whisperService
          .downloadModel(model.type)
          .listen(
            (progress) {
              _updateModelProgress(model.type, progress);
            },
            onDone: () async {
              _downloadingModel = null;
              _downloadSubscription = null;
              _updateModelStatus(model.type, WhisperModelStatus.downloaded);

              // Auto-select the downloaded model
              await setActiveModel(model);
            },
            onError: (error) {
              _log('Download error: $error');
              _downloadingModel = null;
              _downloadSubscription = null;
              _updateModelStatus(model.type, WhisperModelStatus.notDownloaded);
            },
            cancelOnError: true,
          );
      return true;
    } catch (e) {
      _log('Download error: $e');
      _downloadingModel = null;
      _updateModelStatus(model.type, WhisperModelStatus.notDownloaded);
      return false;
    }
  }

  /// Cancel ongoing download
  Future<void> cancelDownload() async {
    if (!isDownloading) return;

    final modelType = _downloadingModel;

    // Cancel subscription first
    await _downloadSubscription?.cancel();
    _downloadSubscription = null;

    // Cancel native download
    await _whisperService.cancelDownload();

    // Reset state
    _downloadingModel = null;

    // Reset model status
    if (modelType != null) {
      _updateModelStatus(modelType, WhisperModelStatus.notDownloaded);
    }
  }

  /// Delete a model
  Future<void> deleteModel(WhisperModel model) async {
    // If this model is currently downloading, cancel first
    if (_downloadingModel == model.type) {
      await cancelDownload();
    }

    // If deleting the active model, clear the active model first
    final wasActive = model.id == state.activeModelId;

    await _whisperService.deleteModel(model.type);
    _updateModelStatus(model.type, WhisperModelStatus.notDownloaded);

    // Clear active model if it was deleted
    if (wasActive) {
      emit(state.copyWith(activeModel: null, activeModelId: null));
    }
  }

  /// Set active model
  Future<void> setActiveModel(WhisperModel model) async {
    if (!model.isAvailable) return;

    // Show loading state
    emit(state.copyWith(loadingModelId: model.id));

    try {
      await _whisperService.setActiveModel(model.type);
      emit(state.copyWith(activeModel: model.type, activeModelId: model.id, loadingModelId: null));
      _updateModelStatuses();
    } catch (e) {
      _log('Failed to set active model: $e');
      emit(state.copyWith(loadingModelId: null));
    }
  }

  /// Set selected language (persisted to SharedPreferences)
  Future<void> setSelectedLanguage(String? language) async {
    await _whisperService.setSelectedLanguage(language);
    emit(state.copyWith(selectedLanguage: language));
  }

  /// Toggle VAD (Voice Activity Detection)
  Future<void> setEnableVAD(bool enable) async {
    await _whisperService.setEnableVAD(enable);
    emit(state.copyWith(enableVAD: enable));
  }

  /// Toggle parallel processing
  Future<void> setEnableParallelProcessing(bool enable) async {
    await _whisperService.setEnableParallelProcessing(enable);
    emit(state.copyWith(enableParallelProcessing: enable));
  }

  /// Update model status by type
  void _updateModelStatus(WhisperModelType type, WhisperModelStatus status) {
    final models = state.models.map((model) {
      if (model.type == type) {
        return model.copyWith(status: status, downloadProgress: 0.0);
      }
      return model;
    }).toList();

    emit(state.copyWith(models: models));
  }

  /// Update model download progress by type
  void _updateModelProgress(WhisperModelType type, double progress) {
    final models = state.models.map((model) {
      if (model.type == type) {
        return model.copyWith(downloadProgress: progress);
      }
      return model;
    }).toList();

    emit(state.copyWith(models: models));
  }

  /// Get model by type
  WhisperModel? getModel(WhisperModelType type) {
    try {
      return state.models.firstWhere((m) => m.type == type);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> close() {
    _downloadSubscription?.cancel();
    return super.close();
  }
}
