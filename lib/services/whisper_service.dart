import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/transcription_result.dart';
import '../models/whisper_model.dart';
import '../utils/constants.dart';

/// Keys for SharedPreferences
const String _kEnableVAD = 'whisper_enable_vad';
const String _kEnableParallelProcessing = 'whisper_enable_parallel_processing';
const String _kSelectedLanguage = 'whisper_selected_language';

/// Download status for tracking download state
enum DownloadStatus { idle, downloading, completed, error, cancelled }

/// Service for communicating with native Whisper implementation
class WhisperService {
  WhisperService._();

  static final WhisperService _instance = WhisperService._();
  static WhisperService get instance => _instance;

  final MethodChannel _channel = const MethodChannel(kMethodChannelName);

  /// Stream controller for transcription progress
  StreamController<TranscriptionResult>? _transcriptionController;

  /// Stream controller for download progress
  StreamController<double>? _downloadController;

  /// Currently downloading model (null if not downloading)
  WhisperModelType? _currentlyDownloadingModel;

  /// Get currently downloading model
  WhisperModelType? get currentlyDownloadingModel => _currentlyDownloadingModel;

  /// Check if a download is in progress
  bool get isDownloading => _currentlyDownloadingModel != null;

  void _log(String message) {
    developer.log('[WhisperService] $message', name: 'Audinote');
    // ignore: avoid_print
    print('[WhisperService] $message');
  }

  /// Initialize the service
  Future<void> initialize() async {
    _log('Initializing WhisperService...');
    _channel.setMethodCallHandler(_handleMethodCall);
    _log('MethodChannel handler set up');

    // Sync persisted settings to native side
    await _syncSettingsToNative();
  }

  /// Sync all persisted settings to native side
  /// This ensures native code has correct values after app restart
  Future<void> _syncSettingsToNative() async {
    _log('Syncing settings to native...');

    // Sync VAD setting
    final enableVAD = await getEnableVAD();
    try {
      await _channel.invokeMethod('setEnableVAD', {'enable': enableVAD});
      _log('VAD synced: $enableVAD');
    } on PlatformException catch (e) {
      _log('Failed to sync VAD: ${e.message}');
    }

    // Sync parallel processing setting
    final enableParallelProcessing = await getEnableParallelProcessing();
    try {
      await _channel.invokeMethod('setEnableParallelProcessing', {'enable': enableParallelProcessing});
      _log('Parallel processing synced: $enableParallelProcessing');
    } on PlatformException catch (e) {
      _log('Failed to sync parallel processing: ${e.message}');
    }

    _log('Settings sync complete');
  }

  /// Handle method calls from native code
  Future<dynamic> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onTranscriptionProgress':
        final progress = call.arguments['progress'] as double;
        // Clamp progress to 0.0-1.0 range (whisper_full_parallel can report > 100%)
        final clampedProgress = progress.clamp(0.0, 1.0);
        _transcriptionController?.add(TranscriptionResult.processing(progress: clampedProgress));
        break;
      case 'onNewSegment':
        final text = call.arguments['text'] as String;
        final startTime = call.arguments['startTime'] as int;
        final endTime = call.arguments['endTime'] as int;
        final segment = TranscriptionSegment(text: text, startTime: startTime, endTime: endTime);
        _transcriptionController?.add(TranscriptionResult.streaming(segment: segment));
        break;
      case 'onTranscriptionComplete':
        final text = call.arguments['text'] as String;
        _log('Transcription complete: ${text.length} characters');
        _transcriptionController?.add(TranscriptionResult.completed(text: text));
        _transcriptionController?.close();
        _transcriptionController = null;
        break;
      case 'onTranscriptionError':
        final error = call.arguments['error'] as String;
        _log('Transcription error: $error');
        _transcriptionController?.add(TranscriptionResult.error(error));
        _transcriptionController?.close();
        _transcriptionController = null;
        break;
      case 'onDownloadProgress':
        final progress = call.arguments['progress'] as double;
        _downloadController?.add(progress);
        break;
      case 'onDownloadComplete':
        final model = call.arguments['model'] as String?;
        _log('Download complete: $model');
        _downloadController?.add(1.0);
        _downloadController?.close();
        _downloadController = null;
        _currentlyDownloadingModel = null;
        break;
      case 'onDownloadError':
        final error = call.arguments['error'] as String?;
        _log('Download error: $error');
        _downloadController?.addError(Exception(error ?? 'Download failed'));
        _downloadController?.close();
        _downloadController = null;
        _currentlyDownloadingModel = null;
        break;
      case 'onDownloadCancelled':
        _downloadController?.close();
        _downloadController = null;
        _currentlyDownloadingModel = null;
        break;
      default:
        break;
    }
  }

  /// Transcribe audio/video file
  /// Returns a stream of TranscriptionResult for progress updates
  Stream<TranscriptionResult> transcribe({required String filePath, String? language}) {
    _transcriptionController?.close();
    _transcriptionController = StreamController<TranscriptionResult>();

    _startTranscription(filePath: filePath, language: language);

    return _transcriptionController!.stream;
  }

  Future<void> _startTranscription({required String filePath, String? language}) async {
    try {
      await _channel.invokeMethod(MethodNames.transcribe, {
        'filePath': filePath,
        'language': language,
      });
    } on PlatformException catch (e) {
      _log('Transcription error: ${e.message}');
      _transcriptionController?.add(TranscriptionResult.error(e.message ?? 'Unknown error'));
      _transcriptionController?.close();
      _transcriptionController = null;
    } catch (e) {
      _log('Transcription error: $e');
      _transcriptionController?.add(TranscriptionResult.error(e.toString()));
      _transcriptionController?.close();
      _transcriptionController = null;
    }
  }

  /// Cancel ongoing transcription
  Future<void> cancelTranscription() async {
    try {
      await _channel.invokeMethod(MethodNames.cancelTranscription);
    } on PlatformException catch (e) {
      throw Exception('Failed to cancel transcription: ${e.message}');
    }

    _transcriptionController?.add(TranscriptionResult.cancelled());
    _transcriptionController?.close();
    _transcriptionController = null;
  }

  /// Download a Whisper model
  /// Returns a stream of progress (0.0 to 1.0)
  /// Throws if another download is in progress
  Stream<double> downloadModel(WhisperModelType modelType) {
    // Check if already downloading
    if (isDownloading) {
      throw Exception(
        'Already downloading ${_currentlyDownloadingModel?.name}. Please wait or cancel first.',
      );
    }

    // Close any existing controller
    _downloadController?.close();
    _downloadController = StreamController<double>();
    _currentlyDownloadingModel = modelType;

    _downloadModelInternal(modelType);

    return _downloadController!.stream;
  }

  Future<void> _downloadModelInternal(WhisperModelType modelType) async {
    try {
      // Send model name (e.g., "tiny", "small", "medium")
      await _channel.invokeMethod(MethodNames.downloadModel, {'model': modelType.internalName});
    } on PlatformException catch (e) {
      _log('Download error: ${e.message}');
      _downloadController?.addError(Exception('Failed to download model: ${e.message}'));
      _downloadController?.close();
      _downloadController = null;
      _currentlyDownloadingModel = null;
    } catch (e) {
      _log('Download error: $e');
      _downloadController?.addError(Exception('Failed to download model: $e'));
      _downloadController?.close();
      _downloadController = null;
      _currentlyDownloadingModel = null;
    }
  }

  /// Cancel ongoing download
  Future<void> cancelDownload() async {
    if (!isDownloading) return;

    try {
      await _channel.invokeMethod('cancelDownload');
    } on PlatformException {
      // Ignore errors
    }

    _downloadController?.close();
    _downloadController = null;
    _currentlyDownloadingModel = null;
  }

  /// Delete a downloaded model
  Future<void> deleteModel(WhisperModelType modelType) async {
    try {
      await _channel.invokeMethod(MethodNames.deleteModel, {'model': modelType.internalName});
    } on PlatformException catch (e) {
      throw Exception('Failed to delete model: ${e.message}');
    }
  }

  /// Get list of downloaded model names
  Future<List<String>> getDownloadedModelNames() async {
    try {
      final result = await _channel.invokeMethod<List<dynamic>>(MethodNames.getDownloadedModels);
      if (result == null) return [];
      return result.cast<String>();
    } on PlatformException {
      return [];
    }
  }

  /// Get list of downloaded model types
  Future<List<WhisperModelType>> getDownloadedModels() async {
    try {
      final result = await _channel.invokeMethod<List<dynamic>>(MethodNames.getDownloadedModels);
      if (result == null) return [];

      final types = <WhisperModelType>[];
      for (final name in result) {
        try {
          final type = WhisperModelType.values.firstWhere((t) => t.internalName == name.toString());
          types.add(type);
        } catch (_) {
          // Ignore unknown model types
        }
      }
      return types;
    } on PlatformException {
      return [];
    }
  }

  /// Set active model for transcription
  Future<void> setActiveModel(WhisperModelType modelType) async {
    try {
      await _channel.invokeMethod(MethodNames.setActiveModel, {'model': modelType.internalName});
    } on PlatformException catch (e) {
      throw Exception('Failed to set active model: ${e.message}');
    }
  }

  /// Get currently active model name
  Future<String?> getActiveModelName() async {
    try {
      return await _channel.invokeMethod<String>(MethodNames.getActiveModel);
    } on PlatformException {
      return null;
    }
  }

  /// Get currently active model type
  Future<WhisperModelType?> getActiveModel() async {
    try {
      final result = await _channel.invokeMethod<String>(MethodNames.getActiveModel);
      if (result == null) return null;

      return WhisperModelType.values.firstWhere(
        (type) => type.internalName == result,
        orElse: () => WhisperModelType.small, // Default to balance tier
      );
    } on PlatformException {
      return null;
    }
  }

  // ==================== Settings ====================

  /// Get selected language (null = auto-detect)
  Future<String?> getSelectedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kSelectedLanguage); // Default: null (auto-detect)
  }

  /// Set selected language (null = auto-detect)
  Future<void> setSelectedLanguage(String? language) async {
    final prefs = await SharedPreferences.getInstance();
    if (language == null) {
      await prefs.remove(_kSelectedLanguage);
    } else {
      await prefs.setString(_kSelectedLanguage, language);
    }
    _log('Selected language set to: ${language ?? "auto-detect"}');
  }

  /// Get VAD enabled setting
  Future<bool> getEnableVAD() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kEnableVAD) ?? true; // Default: enabled
  }

  /// Set VAD enabled setting
  Future<void> setEnableVAD(bool enable) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kEnableVAD, enable);
    // Also update native side
    try {
      await _channel.invokeMethod('setEnableVAD', {'enable': enable});
    } on PlatformException catch (e) {
      _log('Failed to set VAD: ${e.message}');
    }
  }

  /// Get parallel processing enabled setting
  Future<bool> getEnableParallelProcessing() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kEnableParallelProcessing) ?? true; // Default: enabled
  }

  /// Set parallel processing enabled setting
  Future<void> setEnableParallelProcessing(bool enable) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kEnableParallelProcessing, enable);
    // Also update native side
    try {
      await _channel.invokeMethod('setEnableParallelProcessing', {'enable': enable});
    } on PlatformException catch (e) {
      _log('Failed to set parallel processing: ${e.message}');
    }
  }

  /// Dispose the service
  void dispose() {
    _transcriptionController?.close();
    _transcriptionController = null;
    _downloadController?.close();
    _downloadController = null;
    _currentlyDownloadingModel = null;
  }
}
