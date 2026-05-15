/// Transcription status
enum TranscriptionStatus { idle, processing, streaming, completed, cancelled, error }

/// Transcription result
/// Segment data for streaming output
class TranscriptionSegment {
  const TranscriptionSegment({
    required this.text,
    required this.startTime,
    required this.endTime,
  });

  final String text;
  final int startTime; // in centiseconds (100ths of a second)
  final int endTime;

  /// Get start time as Duration
  Duration get startDuration => Duration(milliseconds: startTime * 10);

  /// Get end time as Duration
  Duration get endDuration => Duration(milliseconds: endTime * 10);

  /// Format timestamp as HH:MM:SS
  String get formattedStartTime => _formatTime(startTime);
  String get formattedEndTime => _formatTime(endTime);

  String _formatTime(int centiseconds) {
    final totalSeconds = centiseconds ~/ 100;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

class TranscriptionResult {
  const TranscriptionResult({
    required this.status,
    this.text = '',
    this.progress = 0.0,
    this.errorMessage,
    this.filePath,
    this.duration,
    this.segment,
  });

  /// Initial idle state
  factory TranscriptionResult.idle() {
    return const TranscriptionResult(status: TranscriptionStatus.idle);
  }

  /// Processing state with progress
  factory TranscriptionResult.processing({required double progress, String? filePath}) {
    return TranscriptionResult(
      status: TranscriptionStatus.processing,
      progress: progress,
      filePath: filePath,
    );
  }

  /// Completed state with result text
  factory TranscriptionResult.completed({
    required String text,
    String? filePath,
    Duration? duration,
  }) {
    return TranscriptionResult(
      status: TranscriptionStatus.completed,
      text: text,
      progress: 1.0,
      filePath: filePath,
      duration: duration,
    );
  }

  /// Cancelled state
  factory TranscriptionResult.cancelled() {
    return const TranscriptionResult(status: TranscriptionStatus.cancelled);
  }

  /// Error state
  factory TranscriptionResult.error(String message) {
    return TranscriptionResult(status: TranscriptionStatus.error, errorMessage: message);
  }

  /// Streaming segment state (new segment received)
  factory TranscriptionResult.streaming({
    required TranscriptionSegment segment,
    double progress = 0.0,
  }) {
    return TranscriptionResult(
      status: TranscriptionStatus.streaming,
      segment: segment,
      progress: progress,
    );
  }

  final TranscriptionStatus status;
  final String text;
  final double progress;
  final String? errorMessage;
  final String? filePath;
  final Duration? duration;
  final TranscriptionSegment? segment;

  /// Check if transcription is in progress
  bool get isProcessing => status == TranscriptionStatus.processing;

  /// Check if streaming segment
  bool get isStreaming => status == TranscriptionStatus.streaming;

  /// Check if transcription is completed
  bool get isCompleted => status == TranscriptionStatus.completed;

  /// Check if transcription has error
  bool get hasError => status == TranscriptionStatus.error;

  /// Check if transcription is idle
  bool get isIdle => status == TranscriptionStatus.idle;

  /// Check if transcription was cancelled
  bool get isCancelled => status == TranscriptionStatus.cancelled;

  /// Check if there is text result
  bool get hasText => text.isNotEmpty;

  /// Get progress as percentage string
  String get progressPercentage => '${(progress * 100).toInt()}%';

  /// Create a copy with updated values
  TranscriptionResult copyWith({
    TranscriptionStatus? status,
    String? text,
    double? progress,
    String? errorMessage,
    String? filePath,
    Duration? duration,
    TranscriptionSegment? segment,
  }) {
    return TranscriptionResult(
      status: status ?? this.status,
      text: text ?? this.text,
      progress: progress ?? this.progress,
      errorMessage: errorMessage ?? this.errorMessage,
      filePath: filePath ?? this.filePath,
      duration: duration ?? this.duration,
      segment: segment ?? this.segment,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TranscriptionResult &&
        other.status == status &&
        other.text == text &&
        other.progress == progress &&
        other.errorMessage == errorMessage &&
        other.filePath == filePath &&
        other.duration == duration &&
        other.segment == segment;
  }

  @override
  int get hashCode => Object.hash(status, text, progress, errorMessage, filePath, duration, segment);
}
