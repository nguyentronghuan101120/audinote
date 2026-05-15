/// Application constants
library;

/// Supported audio file extensions
const List<String> kSupportedAudioExtensions = ['mp3', 'wav', 'm4a', 'flac', 'ogg', 'aac'];

/// Supported video file extensions
const List<String> kSupportedVideoExtensions = ['mp4', 'mkv', 'webm', 'mov', 'avi'];

/// All supported file extensions
const List<String> kSupportedExtensions = [
  ...kSupportedAudioExtensions,
  ...kSupportedVideoExtensions,
];

/// Method channel name for native communication
const String kMethodChannelName = 'com.audinote/whisper';

/// Method names for MethodChannel
class MethodNames {
  MethodNames._();

  static const String transcribe = 'transcribe';
  static const String cancelTranscription = 'cancelTranscription';
  static const String downloadModel = 'downloadModel';
  static const String deleteModel = 'deleteModel';
  static const String getAvailableModels = 'getAvailableModels';
  static const String getDownloadedModels = 'getDownloadedModels';
  static const String setActiveModel = 'setActiveModel';
  static const String getActiveModel = 'getActiveModel';
}

/// Supported languages for transcription (Whisper)
class WhisperSupportedLanguages {
  WhisperSupportedLanguages._();

  static const Map<String, String> languages = {
    'auto': 'Auto-detect',
    'en': 'English',
    'vi': 'Vietnamese',
    'zh': 'Chinese',
    'ja': 'Japanese',
    'ko': 'Korean',
    'fr': 'French',
    'de': 'German',
    'es': 'Spanish',
    'it': 'Italian',
    'pt': 'Portuguese',
    'ru': 'Russian',
    'ar': 'Arabic',
    'hi': 'Hindi',
    'th': 'Thai',
    'id': 'Indonesian',
  };

  static String getDisplayName(String? code) {
    if (code == null) return languages['auto']!;
    return languages[code] ?? code;
  }
}
