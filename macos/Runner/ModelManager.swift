import Foundation

/// Manager for Whisper model downloads and storage
/// Note: Model definitions (name, size, downloadURL) are managed in Flutter side (whisper_model.dart)
/// This class only handles file operations and download management
class ModelManager {

    // MARK: - Singleton
    static let shared = ModelManager()

    // MARK: - Debug Logging
    private func log(_ message: String) {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        print("[\(timestamp)] [ModelManager] \(message)")
    }

    // MARK: - Constants
    private let modelsDirectoryName = "whisper_models"
    private let activeModelKey = "activeWhisperModel"
    
    // MARK: - Model Download URLs (passed from Flutter)
    /// Download URLs for each model - these match the Flutter definitions
    private let modelDownloadURLs: [String: String] = [
        "small": "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-small.bin",
        "medium": "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-medium.bin",
        "large-v3": "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3.bin",
        "large-v3-turbo": "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo.bin",
    ]

    // MARK: - Properties
    private let fileManager = FileManager.default
    private var downloadTask: URLSessionDownloadTask?
    private var downloadProgressHandler: ((Double) -> Void)?
    private var downloadSession: URLSession?

    /// Currently downloading model name (nil if not downloading)
    private(set) var currentlyDownloadingModel: String?

    /// Check if a download is in progress
    var isDownloading: Bool {
        return currentlyDownloadingModel != nil
    }

    // MARK: - Initialization
    private init() {
        createModelsDirectoryIfNeeded()
    }

    // MARK: - Directory Management

    /// Get the models directory path
    var modelsDirectory: URL {
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)
            .first!
        let bundleID = Bundle.main.bundleIdentifier ?? "com.audinote"
        return appSupport.appendingPathComponent(bundleID).appendingPathComponent(
            modelsDirectoryName)
    }

    /// Create models directory if it doesn't exist
    private func createModelsDirectoryIfNeeded() {
        if !fileManager.fileExists(atPath: modelsDirectory.path) {
            do {
                try fileManager.createDirectory(
                    at: modelsDirectory, withIntermediateDirectories: true)
                log("Created models directory at \(modelsDirectory.path)")
            } catch {
                log("Failed to create models directory: \(error)")
            }
        }
    }

    // MARK: - Model Path

    /// Get the file name for a model
    private func getModelFileName(for modelName: String) -> String {
        return "ggml-\(modelName).bin"
    }

    /// Get the file path for a model
    /// - Parameter modelName: Name of the model (tiny, small, medium)
    /// - Returns: Full path to the model file, or nil if not downloaded
    func getModelPath(for modelName: String) -> String? {
        let fileName = getModelFileName(for: modelName)
        let modelFile = modelsDirectory.appendingPathComponent(fileName)
        if fileManager.fileExists(atPath: modelFile.path) {
            return modelFile.path
        }
        return nil
    }

    /// Get download URL for a model
    func getDownloadURL(for modelName: String) -> String? {
        return modelDownloadURLs[modelName]
    }

    // MARK: - Downloaded Models

    /// Get list of downloaded model names
    func getDownloadedModels() -> [String] {
        // Check all known model names
        return modelDownloadURLs.keys.filter { getModelPath(for: $0) != nil }
    }

    /// Check if a model is downloaded
    func isModelDownloaded(_ modelName: String) -> Bool {
        return getModelPath(for: modelName) != nil
    }

    // MARK: - Active Model

    /// Get the currently active model name
    func getActiveModel() -> String? {
        return UserDefaults.standard.string(forKey: activeModelKey)
    }

    /// Set the active model
    func setActiveModel(_ modelName: String) {
        UserDefaults.standard.set(modelName, forKey: activeModelKey)
        log("Active model set to \(modelName)")
    }

    // MARK: - Download

    /// Download a model
    /// - Parameters:
    ///   - modelName: Name of the model to download
    ///   - progressHandler: Callback for download progress (0.0 to 1.0)
    ///   - completion: Callback when download completes
    func downloadModel(
        _ modelName: String,
        progressHandler: ((Double) -> Void)? = nil,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        // Check if already downloading
        if isDownloading {
            completion(.failure(ModelError.downloadInProgress))
            return
        }

        guard let downloadURLString = getDownloadURL(for: modelName) else {
            completion(.failure(ModelError.modelNotFound))
            return
        }

        guard let url = URL(string: downloadURLString) else {
            completion(.failure(ModelError.invalidURL))
            return
        }

        // Set currently downloading model
        self.currentlyDownloadingModel = modelName
        self.downloadProgressHandler = progressHandler

        let fileName = getModelFileName(for: modelName)
        let destinationURL = modelsDirectory.appendingPathComponent(fileName)

        // Create download session with delegate for progress
        let delegate = DownloadDelegate(
            modelName: modelName,
            progressHandler: { [weak self] progress in
                guard let self = self else { return }
                guard self.currentlyDownloadingModel == modelName else { return }
                self.downloadProgressHandler?(progress)
            },
            completionHandler: { [weak self] tempURL, error in
                guard let self = self else { return }
                guard self.currentlyDownloadingModel == modelName else { return }

                // Clean up state
                self.downloadTask = nil
                self.downloadSession?.invalidateAndCancel()
                self.downloadSession = nil
                self.downloadProgressHandler = nil
                self.currentlyDownloadingModel = nil

                if let error = error {
                    if (error as NSError).code == NSURLErrorCancelled {
                        completion(.failure(ModelError.downloadCancelled))
                    } else {
                        self.log("Download failed: \(error.localizedDescription)")
                        completion(.failure(error))
                    }
                    return
                }

                guard let tempURL = tempURL else {
                    completion(.failure(ModelError.downloadFailed))
                    return
                }

                // Move downloaded file to models directory
                do {
                    if self.fileManager.fileExists(atPath: destinationURL.path) {
                        try self.fileManager.removeItem(at: destinationURL)
                    }
                    try self.fileManager.moveItem(at: tempURL, to: destinationURL)
                    self.log("Model \(modelName) downloaded to \(destinationURL.path)")
                    completion(.success(()))
                } catch {
                    self.log("Failed to move file: \(error.localizedDescription)")
                    completion(.failure(error))
                }
            }
        )

        downloadSession = URLSession(
            configuration: .default,
            delegate: delegate,
            delegateQueue: nil
        )
        downloadTask = downloadSession?.downloadTask(with: url)
        downloadTask?.resume()
        log("Download started for \(modelName)")
    }

    /// Cancel ongoing download
    func cancelDownload() {
        guard currentlyDownloadingModel != nil else { return }

        downloadTask?.cancel()
        downloadTask = nil
        downloadSession?.invalidateAndCancel()
        downloadSession = nil
        downloadProgressHandler = nil
        currentlyDownloadingModel = nil
        log("Download cancelled")
    }

    /// Get the name of the currently downloading model
    func getCurrentlyDownloadingModel() -> String? {
        return currentlyDownloadingModel
    }

    // MARK: - Delete

    /// Delete a downloaded model
    /// - Parameter modelName: Name of the model to delete
    /// - Returns: True if deletion was successful
    @discardableResult
    func deleteModel(_ modelName: String) -> Bool {
        guard let modelPath = getModelPath(for: modelName) else {
            return false
        }

        do {
            try fileManager.removeItem(atPath: modelPath)
            log("Model \(modelName) deleted")

            // Clear active model if this was the active one
            if getActiveModel() == modelName {
                UserDefaults.standard.removeObject(forKey: activeModelKey)
            }
            return true
        } catch {
            log("Failed to delete model \(modelName): \(error)")
            return false
        }
    }
}

// MARK: - Errors

enum ModelError: LocalizedError {
    case modelNotFound
    case invalidURL
    case downloadFailed
    case deleteFailed
    case downloadInProgress
    case downloadCancelled

    var errorDescription: String? {
        switch self {
        case .modelNotFound:
            return "Model not found"
        case .invalidURL:
            return "Invalid download URL"
        case .downloadFailed:
            return "Download failed"
        case .deleteFailed:
            return "Failed to delete model"
        case .downloadInProgress:
            return "Another download is already in progress"
        case .downloadCancelled:
            return "Download was cancelled"
        }
    }
}

// MARK: - Download Delegate

private class DownloadDelegate: NSObject, URLSessionDownloadDelegate {
    let progressHandler: (Double) -> Void
    let completionHandler: (URL?, Error?) -> Void
    private var lastReportedProgress: Double = -1
    private var hasCompleted: Bool = false

    init(
        modelName: String,
        progressHandler: @escaping (Double) -> Void,
        completionHandler: @escaping (URL?, Error?) -> Void
    ) {
        self.progressHandler = progressHandler
        self.completionHandler = completionHandler
        super.init()
    }

    func urlSession(
        _ session: URLSession, downloadTask: URLSessionDownloadTask,
        didFinishDownloadingTo location: URL
    ) {
        guard !hasCompleted else { return }
        hasCompleted = true
        completionHandler(location, nil)
    }

    func urlSession(
        _ session: URLSession, downloadTask: URLSessionDownloadTask,
        didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64
    ) {
        guard !hasCompleted else { return }

        let progress = Double(totalBytesWritten) / Double(totalBytesExpectedToWrite)

        // Only report if progress changed significantly (at least 1%)
        if progress - lastReportedProgress >= 0.01 || progress >= 1.0 {
            lastReportedProgress = progress
            DispatchQueue.main.async { [weak self] in
                guard let self = self, !self.hasCompleted else { return }
                self.progressHandler(progress)
            }
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?)
    {
        guard !hasCompleted else { return }
        if let error = error {
            hasCompleted = true
            completionHandler(nil, error)
        }
    }
}
