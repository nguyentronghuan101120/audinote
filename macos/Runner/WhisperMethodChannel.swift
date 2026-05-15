import FlutterMacOS
import Foundation

/// Method channel handler for Whisper communication between Flutter and native code
class WhisperMethodChannel: NSObject {

    // MARK: - Constants
    private static let channelName = "com.audinote/whisper"

    // MARK: - Properties
    private let channel: FlutterMethodChannel
    private let whisperBridge = WhisperBridge.shared

    // MARK: - Debug Logging
    private func log(_ message: String) {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        print("[\(timestamp)] [WhisperMethodChannel] \(message)")
    }

    // MARK: - Initialization

    /// Initialize the method channel with a Flutter binary messenger
    /// - Parameter messenger: The Flutter binary messenger from the view controller
    init(messenger: FlutterBinaryMessenger) {
        channel = FlutterMethodChannel(
            name: WhisperMethodChannel.channelName, binaryMessenger: messenger)
        super.init()

        setupMethodCallHandler()
        log("Initialized")
    }

    // MARK: - Setup

    private func setupMethodCallHandler() {
        channel.setMethodCallHandler { [weak self] call, result in
            self?.handleMethodCall(call, result: result)
        }
    }

    // MARK: - Method Call Handler

    private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "ping":
            result("pong")

        case "transcribe":
            handleTranscribe(call: call, result: result)

        case "cancelTranscription":
            whisperBridge.cancelTranscription()
            result(nil)

        case "downloadModel":
            handleDownloadModel(call: call, result: result)

        case "cancelDownload":
            handleCancelDownload(result: result)

        case "deleteModel":
            handleDeleteModel(call: call, result: result)

        case "getDownloadedModels":
            result(ModelManager.shared.getDownloadedModels())

        case "setActiveModel":
            handleSetActiveModel(call: call, result: result)

        case "getActiveModel":
            result(ModelManager.shared.getActiveModel())

        case "isDownloading":
            result(ModelManager.shared.isDownloading)

        case "getCurrentlyDownloadingModel":
            result(ModelManager.shared.getCurrentlyDownloadingModel())

        case "setEnableVAD":
            if let args = call.arguments as? [String: Any],
                let enable = args["enable"] as? Bool
            {
                whisperBridge.enableVAD = enable
                result(nil)
            } else {
                result(
                    FlutterError(
                        code: "INVALID_ARGUMENTS", message: "Missing enable parameter", details: nil
                    ))
            }

        case "setEnableParallelProcessing":
            if let args = call.arguments as? [String: Any],
                let enable = args["enable"] as? Bool
            {
                whisperBridge.enableParallelProcessing = enable
                result(nil)
            } else {
                result(
                    FlutterError(
                        code: "INVALID_ARGUMENTS", message: "Missing enable parameter", details: nil
                    ))
            }

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    // MARK: - Transcription

    private func handleTranscribe(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
            let filePath = args["filePath"] as? String
        else {
            result(
                FlutterError(code: "INVALID_ARGUMENTS", message: "Missing filePath", details: nil))
            return
        }

        let language = args["language"] as? String

        // Ensure a model is loaded
        if !whisperBridge.isModelLoaded {
            if let activeModel = ModelManager.shared.getActiveModel() {
                if !whisperBridge.loadModel(modelType: activeModel) {
                    result(
                        FlutterError(
                            code: "MODEL_NOT_LOADED",
                            message: "Failed to load model \(activeModel)", details: nil))
                    return
                }
            } else {
                result(
                    FlutterError(
                        code: "NO_MODEL",
                        message: "No model is selected. Please download and select a model first.",
                        details: nil))
                return
            }
        }

        // Start transcription
        whisperBridge.transcribe(
            filePath: filePath,
            language: language,
            progressHandler: { [weak self] progress in
                self?.sendProgressToFlutter(progress: progress)
            },
            segmentHandler: { [weak self] text, startTime, endTime in
                self?.sendSegmentToFlutter(text: text, startTime: startTime, endTime: endTime)
            },
            completion: { [weak self] transcriptionResult in
                switch transcriptionResult {
                case .success(let text):
                    self?.sendCompletionToFlutter(text: text)
                case .failure(let error):
                    self?.sendErrorToFlutter(error: error.localizedDescription)
                }
            }
        )

        // Return immediately, progress/completion sent via callbacks
        result(nil)
    }

    // MARK: - Model Management

    private func handleDownloadModel(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
            let modelName = args["model"] as? String
        else {
            result(
                FlutterError(code: "INVALID_ARGUMENTS", message: "Missing model name", details: nil)
            )
            return
        }

        // Check if already downloading
        if ModelManager.shared.isDownloading {
            let currentModel = ModelManager.shared.getCurrentlyDownloadingModel() ?? "unknown"
            result(
                FlutterError(
                    code: "DOWNLOAD_IN_PROGRESS",
                    message: "Already downloading \(currentModel). Please wait or cancel first.",
                    details: nil)
            )
            return
        }

        ModelManager.shared.downloadModel(
            modelName,
            progressHandler: { [weak self] progress in
                self?.sendDownloadProgressToFlutter(model: modelName, progress: progress)
            },
            completion: { [weak self] downloadResult in
                switch downloadResult {
                case .success:
                    self?.sendDownloadCompleteToFlutter(model: modelName)
                    result(nil)
                case .failure(let error):
                    self?.sendDownloadErrorToFlutter(
                        model: modelName, error: error.localizedDescription)
                    result(
                        FlutterError(
                            code: "DOWNLOAD_FAILED", message: error.localizedDescription,
                            details: nil))
                }
            }
        )
    }

    private func handleCancelDownload(result: @escaping FlutterResult) {
        if let modelName = ModelManager.shared.getCurrentlyDownloadingModel() {
            ModelManager.shared.cancelDownload()
            sendDownloadCancelledToFlutter(model: modelName)
            result(nil)
        } else {
            result(
                FlutterError(
                    code: "NO_DOWNLOAD",
                    message: "No download in progress to cancel",
                    details: nil)
            )
        }
    }

    private func handleDeleteModel(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
            let modelName = args["model"] as? String
        else {
            result(
                FlutterError(code: "INVALID_ARGUMENTS", message: "Missing model name", details: nil)
            )
            return
        }

        if ModelManager.shared.deleteModel(modelName) {
            // Unload if this was the active model
            if whisperBridge.loadedModelType == modelName {
                whisperBridge.unloadModel()
            }
            result(nil)
        } else {
            result(
                FlutterError(code: "DELETE_FAILED", message: "Failed to delete model", details: nil)
            )
        }
    }

    private func handleSetActiveModel(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
            let modelName = args["model"] as? String
        else {
            result(
                FlutterError(code: "INVALID_ARGUMENTS", message: "Missing model name", details: nil)
            )
            return
        }

        // Check if model is downloaded
        guard ModelManager.shared.isModelDownloaded(modelName) else {
            result(
                FlutterError(
                    code: "MODEL_NOT_DOWNLOADED", message: "Model \(modelName) is not downloaded",
                    details: nil))
            return
        }

        ModelManager.shared.setActiveModel(modelName)

        // Load the new model on background thread to avoid blocking UI
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let success = self?.whisperBridge.loadModel(modelType: modelName) ?? false

            DispatchQueue.main.async {
                if success {
                    result(nil)
                } else {
                    result(
                        FlutterError(
                            code: "LOAD_FAILED", message: "Failed to load model", details: nil))
                }
            }
        }
    }

    // MARK: - Flutter Callbacks

    /// Send transcription progress to Flutter
    private func sendProgressToFlutter(progress: Double) {
        channel.invokeMethod("onTranscriptionProgress", arguments: ["progress": progress])
    }

    /// Send transcription completion to Flutter
    private func sendCompletionToFlutter(text: String) {
        channel.invokeMethod("onTranscriptionComplete", arguments: ["text": text])
    }

    /// Send transcription error to Flutter
    private func sendErrorToFlutter(error: String) {
        channel.invokeMethod("onTranscriptionError", arguments: ["error": error])
    }

    /// Send new segment to Flutter (streaming output)
    private func sendSegmentToFlutter(text: String, startTime: Int64, endTime: Int64) {
        channel.invokeMethod(
            "onNewSegment",
            arguments: [
                "text": text,
                "startTime": startTime,  // in centiseconds (100ths of a second)
                "endTime": endTime,  // in centiseconds
            ])
    }

    /// Send download progress to Flutter
    private func sendDownloadProgressToFlutter(model: String, progress: Double) {
        DispatchQueue.main.async { [weak self] in
            self?.channel.invokeMethod(
                "onDownloadProgress", arguments: ["model": model, "progress": progress])
        }
    }

    /// Send download complete to Flutter
    private func sendDownloadCompleteToFlutter(model: String) {
        DispatchQueue.main.async { [weak self] in
            self?.channel.invokeMethod(
                "onDownloadComplete", arguments: ["model": model])
        }
    }

    /// Send download error to Flutter
    private func sendDownloadErrorToFlutter(model: String, error: String) {
        DispatchQueue.main.async { [weak self] in
            self?.channel.invokeMethod(
                "onDownloadError", arguments: ["model": model, "error": error])
        }
    }

    /// Send download cancelled to Flutter
    private func sendDownloadCancelledToFlutter(model: String) {
        DispatchQueue.main.async { [weak self] in
            self?.channel.invokeMethod(
                "onDownloadCancelled", arguments: ["model": model])
        }
    }
}
