import 'package:localization/localization.dart';

/// Model tier for user-friendly selection
enum ModelTier { fast, balanced, accurate, best }

/// Extension for ModelTier
extension ModelTierExtension on ModelTier {
  /// Get display name (localized)
  String get displayName {
    switch (this) {
      case ModelTier.fast:
        return LocaleKeys.audinote_tierFast.tr();
      case ModelTier.balanced:
        return LocaleKeys.audinote_tierBalanced.tr();
      case ModelTier.accurate:
        return LocaleKeys.audinote_tierAccurate.tr();
      case ModelTier.best:
        return LocaleKeys.audinote_tierBest.tr();
    }
  }

  /// Get description (localized)
  String get description {
    switch (this) {
      case ModelTier.fast:
        return LocaleKeys.audinote_tierFastDescription.tr();
      case ModelTier.balanced:
        return LocaleKeys.audinote_tierBalancedDescription.tr();
      case ModelTier.accurate:
        return LocaleKeys.audinote_tierAccurateDescription.tr();
      case ModelTier.best:
        return LocaleKeys.audinote_tierBestDescription.tr();
    }
  }

  /// Get the underlying model type
  WhisperModelType get modelType {
    switch (this) {
      case ModelTier.fast:
        return WhisperModelType.small;
      case ModelTier.balanced:
        return WhisperModelType.medium;
      case ModelTier.accurate:
        return WhisperModelType.largeV3;
      case ModelTier.best:
        return WhisperModelType.largeV3Turbo;
    }
  }
}

/// Whisper model types (internal)
/// Based on whisper.cpp official models: https://huggingface.co/ggerganov/whisper.cpp/tree/main
enum WhisperModelType { small, medium, largeV3, largeV3Turbo }

/// Extension for WhisperModelType
extension WhisperModelTypeExtension on WhisperModelType {
  /// Get display name (technical name, not localized)
  String get displayName {
    switch (this) {
      case WhisperModelType.small:
        return 'Small';
      case WhisperModelType.medium:
        return 'Medium';
      case WhisperModelType.largeV3:
        return 'Large V3';
      case WhisperModelType.largeV3Turbo:
        return 'Large V3 Turbo';
    }
  }

  /// Get model file name for download
  String get fileName {
    switch (this) {
      case WhisperModelType.small:
        return 'ggml-small.bin';
      case WhisperModelType.medium:
        return 'ggml-medium.bin';
      case WhisperModelType.largeV3:
        return 'ggml-large-v3.bin';
      case WhisperModelType.largeV3Turbo:
        return 'ggml-large-v3-turbo.bin';
    }
  }

  /// Get internal name (used for native communication)
  String get internalName {
    switch (this) {
      case WhisperModelType.small:
        return 'small';
      case WhisperModelType.medium:
        return 'medium';
      case WhisperModelType.largeV3:
        return 'large-v3';
      case WhisperModelType.largeV3Turbo:
        return 'large-v3-turbo';
    }
  }

  /// Get size in bytes
  int get sizeInBytes {
    switch (this) {
      case WhisperModelType.small:
        return 466000000; // ~466 MB
      case WhisperModelType.medium:
        return 1500000000; // ~1.5 GB
      case WhisperModelType.largeV3:
        return 3090000000; // ~3.09 GB
      case WhisperModelType.largeV3Turbo:
        return 1620000000; // ~1.62 GB
    }
  }

  /// Get formatted size string (MB or GB)
  String get formattedSize {
    switch (this) {
      case WhisperModelType.small:
        return '466 MB';
      case WhisperModelType.medium:
        return '1.5 GB';
      case WhisperModelType.largeV3:
        return '3.09 GB';
      case WhisperModelType.largeV3Turbo:
        return '1.62 GB';
    }
  }

  /// Get the tier this model belongs to
  ModelTier get tier {
    switch (this) {
      case WhisperModelType.small:
        return ModelTier.fast;
      case WhisperModelType.medium:
        return ModelTier.balanced;
      case WhisperModelType.largeV3:
        return ModelTier.accurate;
      case WhisperModelType.largeV3Turbo:
        return ModelTier.best;
    }
  }

  /// Get download URL
  String get downloadURL {
    switch (this) {
      case WhisperModelType.small:
        return 'https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-small.bin';
      case WhisperModelType.medium:
        return 'https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-medium.bin';
      case WhisperModelType.largeV3:
        return 'https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3.bin';
      case WhisperModelType.largeV3Turbo:
        return 'https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo.bin';
    }
  }
}

/// Whisper model status
enum WhisperModelStatus { notDownloaded, downloading, downloaded, active }

/// Whisper model information
class WhisperModel {
  const WhisperModel({required this.type, required this.status, this.downloadProgress = 0.0});

  final WhisperModelType type;
  final WhisperModelStatus status;
  final double downloadProgress;

  /// Get the tier for this model
  ModelTier get tier => type.tier;

  /// Check if model is available for use
  bool get isAvailable =>
      status == WhisperModelStatus.downloaded || status == WhisperModelStatus.active;

  /// Check if model is currently downloading
  bool get isDownloading => status == WhisperModelStatus.downloading;

  /// Check if model is active
  bool get isActive => status == WhisperModelStatus.active;

  /// Get unique identifier for this model
  String get id => type.internalName;

  /// Get formatted size
  String get formattedSize => type.formattedSize;

  /// Get display name (tier + model name)
  String get displayName => '${tier.displayName} (${type.displayName})';

  /// Create a copy with updated values
  WhisperModel copyWith({
    WhisperModelType? type,
    WhisperModelStatus? status,
    double? downloadProgress,
  }) {
    return WhisperModel(
      type: type ?? this.type,
      status: status ?? this.status,
      downloadProgress: downloadProgress ?? this.downloadProgress,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WhisperModel &&
        other.type == type &&
        other.status == status &&
        other.downloadProgress == downloadProgress;
  }

  @override
  int get hashCode => Object.hash(type, status, downloadProgress);
}
