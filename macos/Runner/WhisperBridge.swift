import AVFoundation
import FlutterMacOS
import Foundation
import whisper

// MARK: - Whisper Log Callback (C-compatible)

/// Custom log callback to filter whisper.cpp verbose logs
/// Only prints ERROR level logs (level >= 4)
private let whisperLogCallback:
    @convention(c) (
        ggml_log_level, UnsafePointer<CChar>?, UnsafeMutableRawPointer?
    ) -> Void = { level, text, userData in
        // Only print ERROR level logs (GGML_LOG_LEVEL_ERROR = 4)
        if level.rawValue >= GGML_LOG_LEVEL_ERROR.rawValue {
            if let text = text {
                let message = String(cString: text)
                print("[Whisper][ERROR] \(message)", terminator: "")
            }
        }
    }

/// Protocol defining the Whisper transcription interface
protocol WhisperTranscriber {
    func transcribe(
        filePath: String, language: String?, progressHandler: @escaping (Double) -> Void,
        segmentHandler: ((String, Int64, Int64) -> Void)?,
        completion: @escaping (Result<String, Error>) -> Void)
    func cancelTranscription()
    var isTranscribing: Bool { get }
}

/// Error types for Whisper operations
enum WhisperError: LocalizedError {
    case modelNotLoaded
    case transcriptionFailed(String)
    case cancelled
    case fileNotFound
    case unsupportedFormat
    case whisperNotInitialized
    case audioConversionFailed

    var errorDescription: String? {
        switch self {
        case .modelNotLoaded:
            return "Whisper model is not loaded"
        case .transcriptionFailed(let message):
            return "Transcription failed: \(message)"
        case .cancelled:
            return "Transcription was cancelled"
        case .fileNotFound:
            return "Audio file not found"
        case .unsupportedFormat:
            return "Unsupported audio format"
        case .whisperNotInitialized:
            return "Whisper is not initialized"
        case .audioConversionFailed:
            return "Failed to convert audio to required format"
        }
    }
}

/// Bridge class for Whisper.cpp integration
/// This class handles communication between Flutter and native Whisper implementation
class WhisperBridge: NSObject, WhisperTranscriber {

    // MARK: - Singleton
    static let shared = WhisperBridge()

    // MARK: - Properties
    private var whisperContext: OpaquePointer?
    private var currentModelType: String?
    private var isCancelled = false
    private(set) var isTranscribing = false

    // VAD model path (kept as property to prevent deallocation)
    private var vadModelPathCString: UnsafeMutablePointer<CChar>?
    
    // Language string (kept as property to prevent deallocation during transcription)
    private var languageCString: UnsafeMutablePointer<CChar>?

    // MARK: - Configurable Settings
    /// Enable Voice Activity Detection (skip silence)
    var enableVAD: Bool = true

    /// Enable parallel processing for long audio
    var enableParallelProcessing: Bool = true

    // MARK: - Performance Metrics
    private var transcriptionStartTime: CFAbsoluteTime = 0
    private var audioLoadStartTime: CFAbsoluteTime = 0
    private var audioDurationSeconds: Double = 0

    // MARK: - Model Management
    private let modelManager = ModelManager.shared

    // MARK: - Logging
    private func log(_ message: String) {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        print("[\(timestamp)] [WhisperBridge] \(message)")
    }

    private func logPerformance(_ message: String) {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        print("[\(timestamp)] [WhisperBridge][PERF] \(message)")
    }

    // MARK: - Initialization
    private override init() {
        super.init()
        // Set custom log callback to filter verbose logs from whisper.cpp
        // Only ERROR level logs will be printed
        whisper_log_set(whisperLogCallback, nil)
        printSystemInfo()
    }

    /// Print whisper.cpp system information
    private func printSystemInfo() {
        log("=== WHISPER.CPP SYSTEM INFO ===")
        if let systemInfo = whisper_print_system_info() {
            let info = String(cString: systemInfo)
            log("System: \(info)")
        }
        log("Available CPU cores: \(ProcessInfo.processInfo.processorCount)")
        log("Active CPU cores: \(ProcessInfo.processInfo.activeProcessorCount)")
        log("Physical memory: \(ProcessInfo.processInfo.physicalMemory / 1024 / 1024 / 1024) GB")
        log("================================")
    }

    deinit {
        unloadModel()
        // Free VAD model path
        if let vadPath = vadModelPathCString {
            vadPath.deallocate()
        }
        // Free language string
        if let langStr = languageCString {
            langStr.deallocate()
        }
    }

    // MARK: - Model Loading

    /// Load a Whisper model
    /// - Parameter modelType: The type of model to load (tiny, base, small, medium, large)
    /// - Returns: True if model loaded successfully
    func loadModel(modelType: String) -> Bool {
        // Unload previous model if any
        if whisperContext != nil {
            unloadModel()
        }

        guard let modelPath = modelManager.getModelPath(for: modelType) else {
            print("WhisperBridge: Model \(modelType) not found")
            return false
        }

        // Initialize whisper context with optimized params
        var params = whisper_context_default_params()
        params.use_gpu = true  // Enable GPU acceleration (Metal)
        params.flash_attn = true  // Enable Flash Attention for faster encoder

        // Log optimization settings
        log("Loading model with optimizations:")
        log("  - GPU (Metal): \(params.use_gpu)")
        log("  - Flash Attention: \(params.flash_attn)")

        whisperContext = whisper_init_from_file_with_params(modelPath, params)

        if whisperContext != nil {
            currentModelType = modelType
            log("Model \(modelType) loaded successfully from \(modelPath)")
            log("Optimizations enabled: GPU=true, FlashAttention=true")
            return true
        } else {
            log("ERROR: Failed to load model from \(modelPath)")
            return false
        }
    }

    /// Unload the current model
    func unloadModel() {
        if whisperContext != nil {
            whisper_free(whisperContext)
            whisperContext = nil
        }
        currentModelType = nil
        print("WhisperBridge: Model unloaded")
    }

    /// Check if a model is currently loaded
    var isModelLoaded: Bool {
        return whisperContext != nil
    }

    /// Get the currently loaded model type
    var loadedModelType: String? {
        return currentModelType
    }

    // MARK: - Transcription

    /// Transcribe an audio/video file
    /// - Parameters:
    ///   - filePath: Path to the audio/video file
    ///   - language: Language code (nil for auto-detect)
    ///   - progressHandler: Callback for progress updates (0.0 to 1.0)
    ///   - segmentHandler: Callback for new segments (streaming output)
    ///   - completion: Callback with result (transcribed text or error)
    func transcribe(
        filePath: String,
        language: String?,
        progressHandler: @escaping (Double) -> Void,
        segmentHandler: ((String, Int64, Int64) -> Void)? = nil,
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        let totalStartTime = CFAbsoluteTimeGetCurrent()
        logPerformance("=== TRANSCRIPTION START ===")
        logPerformance("File: \(filePath)")
        logPerformance("Model: \(currentModelType ?? "unknown")")
        logPerformance("Language: \(language ?? "auto-detect")")

        // Check if file exists
        guard FileManager.default.fileExists(atPath: filePath) else {
            log("ERROR: File not found")
            completion(.failure(WhisperError.fileNotFound))
            return
        }

        // Check if model is loaded
        guard isModelLoaded, let ctx = whisperContext else {
            log("ERROR: Model not loaded")
            completion(.failure(WhisperError.modelNotLoaded))
            return
        }

        isTranscribing = true
        isCancelled = false

        // Run transcription on background thread
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }

            // Convert audio to PCM float format
            let audioLoadStart = CFAbsoluteTimeGetCurrent()
            self.logPerformance("Loading audio samples...")

            guard let samples = self.loadAudioSamples(from: filePath) else {
                DispatchQueue.main.async {
                    self.isTranscribing = false
                    completion(.failure(WhisperError.audioConversionFailed))
                }
                return
            }

            let audioLoadTime = CFAbsoluteTimeGetCurrent() - audioLoadStart
            let audioDuration = Double(samples.count) / Double(WHISPER_SAMPLE_RATE)
            self.audioDurationSeconds = audioDuration

            self.logPerformance("Audio loaded: \(samples.count) samples")
            self.logPerformance("Audio duration: \(String(format: "%.2f", audioDuration)) seconds")
            self.logPerformance("Audio load time: \(String(format: "%.3f", audioLoadTime)) seconds")

            // Setup whisper parameters
            let processorCount = ProcessInfo.processInfo.processorCount
            let activeProcessors = ProcessInfo.processInfo.activeProcessorCount

            // Optimization: Use more threads for CPU work
            // When GPU is enabled, CPU handles mel spectrogram and some decoding
            // Using more threads can help with these CPU-bound tasks
            let optimalThreads = max(4, min(8, activeProcessors))

            var params = whisper_full_default_params(WHISPER_SAMPLING_GREEDY)
            params.print_progress = false
            params.print_special = false
            params.print_realtime = false
            params.print_timestamps = false
            params.translate = false
            params.n_threads = Int32(optimalThreads)

            // Additional optimizations
            params.no_context = false  // Use context for better accuracy
            params.single_segment = false  // Allow multiple segments
            params.suppress_blank = true  // Suppress blank tokens
            params.suppress_nst = true  // Suppress non-speech tokens

            // Speed optimizations (may slightly reduce quality)
            // params.audio_ctx = 0  // Use default audio context
            params.no_timestamps = false  // Enable timestamps for timeline feature

            // VAD (Voice Activity Detection) - only transcribe speech segments
            var vadEnabled = false
            if self.enableVAD,
                let vadModelPath = Bundle.main.path(
                    forResource: "ggml-silero-v5.1.2", ofType: "bin")
            {
                // Free previous VAD model path if exists
                if let oldPath = self.vadModelPathCString {
                    oldPath.deallocate()
                }
                // Allocate and copy the path string to keep it alive
                self.vadModelPathCString = strdup(vadModelPath)

                params.vad = true
                params.vad_model_path = UnsafePointer(self.vadModelPathCString)

                // Configure VAD parameters
                params.vad_params.threshold = 0.5  // Speech detection threshold
                params.vad_params.min_speech_duration_ms = 250  // Min speech segment duration
                params.vad_params.min_silence_duration_ms = 100  // Min silence to split segments
                params.vad_params.max_speech_duration_s = 30.0  // Max segment before auto-split
                params.vad_params.speech_pad_ms = 30  // Padding before/after speech
                params.vad_params.samples_overlap = 0.1  // Overlap between segments
                vadEnabled = true
                self.log("VAD model loaded from bundle: \(vadModelPath)")
            } else {
                params.vad = false
                if !self.enableVAD {
                    self.log("VAD disabled by user setting")
                } else {
                    self.log("VAD model not found in bundle, VAD disabled")
                }
            }

            self.logPerformance("=== TRANSCRIPTION CONFIG ===")
            self.logPerformance(
                "CPU threads: \(optimalThreads) (total: \(processorCount), active: \(activeProcessors))"
            )
            self.logPerformance("Strategy: GREEDY")
            self.logPerformance("Suppress blank: true")
            self.logPerformance("Suppress non-speech: true")
            self.logPerformance("VAD enabled: \(vadEnabled)")

            // Set language if specified
            // Note: We need to keep the C string alive for the duration of transcription
            // So we store it as a property instead of using withCString which only keeps it alive in the closure
            if let lang = language {
                // Free previous language string if exists
                if let oldLang = self.languageCString {
                    oldLang.deallocate()
                }
                // Allocate and copy the language string to keep it alive
                self.languageCString = strdup(lang)
                params.language = UnsafePointer(self.languageCString)
                self.log("Language set to: \(lang)")
            } else {
                params.language = nil  // Auto-detect
                self.log("Language: auto-detect")
            }

            // Setup progress callback
            let progressContext = ProgressContext(
                handler: progressHandler, cancelled: { self.isCancelled })
            let progressContextPtr = Unmanaged.passRetained(progressContext).toOpaque()

            params.progress_callback = { (ctx, state, progress, user_data) in
                guard let userData = user_data else { return }
                let context = Unmanaged<ProgressContext>.fromOpaque(userData).takeUnretainedValue()

                DispatchQueue.main.async {
                    context.handler(Double(progress) / 100.0)
                }
            }
            params.progress_callback_user_data = progressContextPtr

            // Setup abort callback - this actually stops whisper processing
            let abortContext = AbortContext(cancelled: { self.isCancelled })
            let abortContextPtr = Unmanaged.passRetained(abortContext).toOpaque()

            params.abort_callback = { (user_data) -> Bool in
                guard let userData = user_data else { return false }
                let context = Unmanaged<AbortContext>.fromOpaque(userData).takeUnretainedValue()
                return context.cancelled()
            }
            params.abort_callback_user_data = abortContextPtr

            // Setup streaming segment callback
            // Track the first segment's start time to normalize all timestamps to start from 0
            let segmentContext = SegmentContext(handler: segmentHandler)
            let segmentContextPtr = Unmanaged.passRetained(segmentContext).toOpaque()

            params.new_segment_callback = { (ctx, state, n_new, user_data) in
                guard let userData = user_data,
                    let ctx = ctx
                else { return }
                let context = Unmanaged<SegmentContext>.fromOpaque(userData).takeUnretainedValue()

                guard let handler = context.handler else { return }

                // Get total segments
                let totalSegments = whisper_full_n_segments(ctx)

                // Process only new segments
                for i in (totalSegments - n_new)..<totalSegments {
                    let text = whisper_full_get_segment_text(ctx, i)
                    let t0 = whisper_full_get_segment_t0(ctx, i)  // Start time in centiseconds
                    let t1 = whisper_full_get_segment_t1(ctx, i)  // End time in centiseconds

                    // Normalize timestamps: capture first segment's start time and subtract from all
                    if context.firstSegmentStartTime < 0 {
                        context.firstSegmentStartTime = t0
                    }
                    let normalizedT0 = t0 - context.firstSegmentStartTime
                    let normalizedT1 = t1 - context.firstSegmentStartTime

                    if let textPtr = text {
                        let segmentText = String(cString: textPtr)
                        DispatchQueue.main.async {
                            handler(segmentText, normalizedT0, normalizedT1)
                        }
                    }
                }
            }
            params.new_segment_callback_user_data = segmentContextPtr

            // Run transcription
            // Use parallel processing for long audio (> 60 seconds) if enabled
            let useParallel = self.enableParallelProcessing && audioDuration > 60.0

            // Calculate optimal number of processors based on system resources
            let nProcessors: Int
            if useParallel {
                // Get available memory
                let physicalMemory = ProcessInfo.processInfo.physicalMemory
                let physicalMemoryGB = Double(physicalMemory) / 1024 / 1024 / 1024

                // Estimate memory per processor (model size + buffers)
                let estimatedMemoryPerProcessor: Double
                let modelType = self.currentModelType?.lowercased() ?? ""
                if modelType.contains("medium") {
                    estimatedMemoryPerProcessor = 2.0  // ~1.5GB model + buffers
                } else if modelType.contains("small") {
                    estimatedMemoryPerProcessor = 0.8  // ~0.5GB model + buffers
                } else {
                    estimatedMemoryPerProcessor = 0.5  // tiny
                }

                // Reserve 8GB for system and app, use rest for parallel processing
                let availableMemoryForWhisper = max(4.0, physicalMemoryGB - 8.0)
                let maxProcessorsByMemory = Int(
                    availableMemoryForWhisper / estimatedMemoryPerProcessor)

                // Also consider CPU cores (each processor needs threads)
                let maxProcessorsByCPU = activeProcessors / 2

                // Calculate optimal: min of limits, max 8 processors
                let calculatedProcessors = min(maxProcessorsByMemory, maxProcessorsByCPU, 8)
                nProcessors = max(2, calculatedProcessors)

                self.logPerformance("=== PARALLEL PROCESSING CONFIG ===")
                self.logPerformance(
                    "Physical memory: \(String(format: "%.1f", physicalMemoryGB)) GB")
                self.logPerformance(
                    "Available for Whisper: \(String(format: "%.1f", availableMemoryForWhisper)) GB"
                )
                self.logPerformance(
                    "Memory per processor: \(String(format: "%.1f", estimatedMemoryPerProcessor)) GB"
                )
                self.logPerformance("Max by memory: \(maxProcessorsByMemory)")
                self.logPerformance("Max by CPU: \(maxProcessorsByCPU)")
                self.logPerformance("Optimal processors: \(nProcessors)")
                self.logPerformance(
                    "Using whisper_full_parallel with \(nProcessors) processors (audio > 60s)")
            } else {
                nProcessors = 1
                if !self.enableParallelProcessing {
                    self.logPerformance("Using whisper_full (parallel processing disabled)")
                } else {
                    self.logPerformance("Using whisper_full (audio <= 60s)")
                }
            }

            let whisperStart = CFAbsoluteTimeGetCurrent()

            let result: Int32
            if useParallel {
                result = samples.withUnsafeBufferPointer { samplesPtr in
                    whisper_full_parallel(
                        ctx, params, samplesPtr.baseAddress, Int32(samples.count),
                        Int32(nProcessors))
                }
            } else {
                result = samples.withUnsafeBufferPointer { samplesPtr in
                    whisper_full(ctx, params, samplesPtr.baseAddress, Int32(samples.count))
                }
            }

            let whisperTime = CFAbsoluteTimeGetCurrent() - whisperStart
            self.logPerformance(
                "whisper processing completed in \(String(format: "%.3f", whisperTime)) seconds")

            // Release contexts
            Unmanaged<ProgressContext>.fromOpaque(progressContextPtr).release()
            Unmanaged<SegmentContext>.fromOpaque(segmentContextPtr).release()
            Unmanaged<AbortContext>.fromOpaque(abortContextPtr).release()

            self.isTranscribing = false

            DispatchQueue.main.async {
                let totalTime = CFAbsoluteTimeGetCurrent() - totalStartTime

                if self.isCancelled {
                    self.logPerformance("Transcription cancelled")
                    completion(.failure(WhisperError.cancelled))
                    return
                }

                if result != 0 {
                    self.logPerformance("ERROR: whisper_full returned \(result)")
                    completion(
                        .failure(
                            WhisperError.transcriptionFailed("whisper_full returned \(result)")))
                    return
                }

                // Get detailed timing information
                if let timings = whisper_get_timings(ctx) {
                    self.logPerformance("=== DETAILED TIMINGS ===")
                    self.logPerformance(
                        "  Sample (mel spectrogram): \(String(format: "%.2f", timings.pointee.sample_ms)) ms"
                    )
                    self.logPerformance(
                        "  Encode (encoder forward): \(String(format: "%.2f", timings.pointee.encode_ms)) ms"
                    )
                    self.logPerformance(
                        "  Decode (decoder forward): \(String(format: "%.2f", timings.pointee.decode_ms)) ms"
                    )
                    self.logPerformance(
                        "  Batch decode: \(String(format: "%.2f", timings.pointee.batchd_ms)) ms")
                    self.logPerformance(
                        "  Prompt: \(String(format: "%.2f", timings.pointee.prompt_ms)) ms")

                    // Calculate where time is spent
                    let totalTimingMs =
                        timings.pointee.sample_ms + timings.pointee.encode_ms
                        + timings.pointee.decode_ms + timings.pointee.batchd_ms
                        + timings.pointee.prompt_ms
                    if totalTimingMs > 0 {
                        self.logPerformance("  --- Time Distribution ---")
                        self.logPerformance(
                            "  Encode: \(String(format: "%.1f", (timings.pointee.encode_ms / totalTimingMs) * 100))%"
                        )
                        self.logPerformance(
                            "  Decode: \(String(format: "%.1f", (timings.pointee.decode_ms / totalTimingMs) * 100))%"
                        )
                        self.logPerformance(
                            "  Other: \(String(format: "%.1f", ((timings.pointee.sample_ms + timings.pointee.batchd_ms + timings.pointee.prompt_ms) / totalTimingMs) * 100))%"
                        )
                    }
                }

                // Get transcription result
                let nSegments = whisper_full_n_segments(ctx)
                var fullText = ""

                for i in 0..<nSegments {
                    if let segmentText = whisper_full_get_segment_text(ctx, i) {
                        fullText += String(cString: segmentText)
                    }
                }

                let trimmedText = fullText.trimmingCharacters(in: .whitespacesAndNewlines)

                // Performance summary
                self.logPerformance("=== TRANSCRIPTION COMPLETE ===")
                self.logPerformance("Model: \(self.currentModelType ?? "unknown")")

                // Print model info
                if let ctx = self.whisperContext {
                    let modelType = whisper_model_type_readable(ctx)
                    if let typeStr = modelType {
                        self.logPerformance("Model type: \(String(cString: typeStr))")
                    }
                    self.logPerformance("Model vocab: \(whisper_model_n_vocab(ctx))")
                    self.logPerformance("Model audio ctx: \(whisper_model_n_audio_ctx(ctx))")
                    self.logPerformance("Model text ctx: \(whisper_model_n_text_ctx(ctx))")
                }

                self.logPerformance("Optimizations: GPU=true, FlashAttention=true")
                self.logPerformance("Segments: \(nSegments)")
                self.logPerformance("Characters: \(trimmedText.count)")
                self.logPerformance(
                    "Audio duration: \(String(format: "%.2f", audioDuration)) seconds")
                self.logPerformance(
                    "Total processing time: \(String(format: "%.3f", totalTime)) seconds")
                self.logPerformance(
                    "Whisper processing time: \(String(format: "%.3f", whisperTime)) seconds")

                let realtimeFactor = audioDuration / whisperTime
                self.logPerformance(
                    "Real-time factor: \(String(format: "%.2f", realtimeFactor))x (higher is better)"
                )

                if realtimeFactor >= 1.0 {
                    self.logPerformance("✅ Faster than real-time!")
                } else {
                    self.logPerformance("⚠️ Slower than real-time")
                }

                // Note: whisper_print_timings(ctx) removed to reduce verbose output
                // Timing info is already logged above via whisper_get_timings()

                self.logPerformance("==============================")

                completion(.success(trimmedText))
            }
        }
    }

    /// Cancel ongoing transcription
    func cancelTranscription() {
        isCancelled = true
        isTranscribing = false
        print("WhisperBridge: Transcription cancelled")
    }

    // MARK: - Audio Processing

    /// Load audio samples from file and convert to 16kHz mono float format
    /// Includes retry logic to handle corrupted frames in MP4/AAC files
    private func loadAudioSamples(from filePath: String) -> [Float]? {
        let url = URL(fileURLWithPath: filePath)

        do {
            let audioFile = try AVAudioFile(forReading: url)

            // Calculate expected duration from file length
            let expectedDurationSeconds = Double(audioFile.length) / audioFile.processingFormat.sampleRate
            log("Loading audio: \(String(format: "%.1f", expectedDurationSeconds / 60)) minutes, \(Int(audioFile.processingFormat.sampleRate))Hz")

            // Target format: 16kHz mono float
            guard
                let targetFormat = AVAudioFormat(
                    commonFormat: .pcmFormatFloat32,
                    sampleRate: Double(WHISPER_SAMPLE_RATE),
                    channels: 1,
                    interleaved: false
                )
            else {
                log("ERROR: Failed to create target audio format")
                return nil
            }

            // Create converter
            guard
                let converter = AVAudioConverter(from: audioFile.processingFormat, to: targetFormat)
            else {
                log("ERROR: Failed to create audio converter")
                return nil
            }

            // Calculate output frame count
            let ratio = targetFormat.sampleRate / audioFile.processingFormat.sampleRate
            let outputFrameCount = AVAudioFrameCount(Double(audioFile.length) * ratio)

            // Create output buffer
            guard
                let outputBuffer = AVAudioPCMBuffer(
                    pcmFormat: targetFormat, frameCapacity: outputFrameCount)
            else {
                log("ERROR: Failed to create output buffer")
                return nil
            }

            // Track statistics
            var totalFramesRead: AVAudioFrameCount = 0
            var totalSkippedFrames: AVAudioFramePosition = 0
            var totalRetries = 0
            var errorRegionCount = 0
            
            // Retry configuration for handling corrupted AAC frames
            let skipFramesOnError: AVAudioFramePosition = 1024  // Skip ~0.064 second at 16kHz
            let maxRetriesPerCall = 200  // Max retries per inputBlock call
            let maxTotalRetries = 5000  // Max total retries for entire file

            // Read and convert with retry logic
            let inputBlock: AVAudioConverterInputBlock = { inNumPackets, outStatus in
                let inputBuffer = AVAudioPCMBuffer(
                    pcmFormat: audioFile.processingFormat, frameCapacity: inNumPackets)!
                
                var retryCount = 0
                var inErrorRegion = false
                
                // Keep trying until we get data or reach end of file
                while retryCount < maxRetriesPerCall && totalRetries < maxTotalRetries {
                    // Check if we've reached the end
                    if audioFile.framePosition >= audioFile.length {
                        if inErrorRegion {
                            errorRegionCount += 1
                        }
                        outStatus.pointee = .endOfStream
                        return nil
                    }
                    
                    do {
                        try audioFile.read(into: inputBuffer)
                        
                        // Track error region recovery
                        if inErrorRegion {
                            errorRegionCount += 1
                        }
                        
                        totalFramesRead += inputBuffer.frameLength
                        outStatus.pointee = .haveData
                        return inputBuffer
                        
                    } catch {
                        // Mark start of error region
                        if !inErrorRegion {
                            inErrorRegion = true
                        }
                        
                        retryCount += 1
                        totalRetries += 1
                        
                        // Skip forward
                        let currentPosition = audioFile.framePosition
                        let newPosition = min(currentPosition + skipFramesOnError, audioFile.length)
                        audioFile.framePosition = newPosition
                        totalSkippedFrames += (newPosition - currentPosition)
                    }
                }
                
                // If we exhausted retries, try aggressive skip
                if retryCount >= maxRetriesPerCall || totalRetries >= maxTotalRetries {
                    // Aggressive skip: 1 second worth of frames
                    let aggressiveSkip = AVAudioFramePosition(audioFile.processingFormat.sampleRate)
                    let newPosition = min(audioFile.framePosition + aggressiveSkip, audioFile.length)
                    audioFile.framePosition = newPosition
                    totalSkippedFrames += aggressiveSkip
                    
                    if newPosition >= audioFile.length {
                        outStatus.pointee = .endOfStream
                        return nil
                    }
                    
                    // Try one more read after aggressive skip
                    do {
                        try audioFile.read(into: inputBuffer)
                        totalFramesRead += inputBuffer.frameLength
                        outStatus.pointee = .haveData
                        return inputBuffer
                    } catch {
                        outStatus.pointee = .endOfStream
                        return nil
                    }
                }
                
                // Should not reach here
                outStatus.pointee = .endOfStream
                return nil
            }

            var error: NSError?
            let status = converter.convert(
                to: outputBuffer, error: &error, withInputFrom: inputBlock)

            if status == .error {
                log("ERROR: Audio conversion failed: \(error?.localizedDescription ?? "unknown")")
                return nil
            }

            // Extract float samples
            guard let floatData = outputBuffer.floatChannelData else {
                log("ERROR: Failed to get float channel data")
                return nil
            }

            let samples = Array(
                UnsafeBufferPointer(start: floatData[0], count: Int(outputBuffer.frameLength)))
            
            // Log summary
            let actualDuration = Double(samples.count) / Double(WHISPER_SAMPLE_RATE)
            let skippedDuration = Double(totalSkippedFrames) / audioFile.processingFormat.sampleRate
            
            if totalRetries > 0 {
                log("Audio loaded: \(String(format: "%.1f", actualDuration / 60)) min, skipped \(String(format: "%.1f", skippedDuration))s (\(errorRegionCount) error regions)")
            } else {
                log("Audio loaded: \(String(format: "%.1f", actualDuration / 60)) min (no errors)")
            }
            
            return samples

        } catch {
            print("WhisperBridge: Failed to load audio file: \(error)")
            return nil
        }
    }
}

// MARK: - Progress Context

private class ProgressContext {
    let handler: (Double) -> Void
    let cancelled: () -> Bool

    init(handler: @escaping (Double) -> Void, cancelled: @escaping () -> Bool) {
        self.handler = handler
        self.cancelled = cancelled
    }
}

/// Context for abort callback - used to actually stop whisper processing
private class AbortContext {
    let cancelled: () -> Bool

    init(cancelled: @escaping () -> Bool) {
        self.cancelled = cancelled
    }
}

/// Context for streaming segment callbacks
private class SegmentContext {
    let handler: ((String, Int64, Int64) -> Void)?
    var lastSegmentCount: Int32 = 0
    /// First segment's start time in centiseconds, used to normalize all timestamps to start from 0
    /// Initialized to -1 to indicate not yet set
    var firstSegmentStartTime: Int64 = -1

    init(handler: ((String, Int64, Int64) -> Void)?) {
        self.handler = handler
    }
}

// MARK: - Flutter Method Channel Handler

extension WhisperBridge {

    /// Handle method calls from Flutter
    func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "ping":
            result("pong")

        case "transcribe":
            handleTranscribe(call: call, result: result)

        case "cancelTranscription":
            cancelTranscription()
            result(nil)

        case "downloadModel":
            handleDownloadModel(call: call, result: result)

        case "deleteModel":
            handleDeleteModel(call: call, result: result)

        case "getDownloadedModels":
            result(modelManager.getDownloadedModels())

        case "setActiveModel":
            handleSetActiveModel(call: call, result: result)

        case "getActiveModel":
            result(modelManager.getActiveModel())

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func handleTranscribe(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
            args["filePath"] as? String != nil  // filePath is validated but used by WhisperMethodChannel
        else {
            result(
                FlutterError(code: "INVALID_ARGUMENTS", message: "Missing filePath", details: nil))
            return
        }

        // language is validated but used by WhisperMethodChannel
        _ = args["language"] as? String

        // Ensure model is loaded
        if !isModelLoaded {
            if let activeModel = modelManager.getActiveModel() {
                _ = loadModel(modelType: activeModel)
            } else {
                result(
                    FlutterError(
                        code: "MODEL_NOT_LOADED", message: "No model is loaded", details: nil))
                return
            }
        }

        // Note: Progress and completion are sent via separate method channel calls
        // This is handled by the WhisperMethodChannel class
        result(nil)
    }

    private func handleDownloadModel(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
            let modelName = args["model"] as? String
        else {
            result(
                FlutterError(code: "INVALID_ARGUMENTS", message: "Missing model name", details: nil)
            )
            return
        }

        modelManager.downloadModel(modelName) { downloadResult in
            switch downloadResult {
            case .success:
                result(nil)
            case .failure(let error):
                result(
                    FlutterError(
                        code: "DOWNLOAD_FAILED", message: error.localizedDescription, details: nil))
            }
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

        if modelManager.deleteModel(modelName) {
            // Unload if this was the active model
            if currentModelType == modelName {
                unloadModel()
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

        modelManager.setActiveModel(modelName)

        // Load the new model
        if loadModel(modelType: modelName) {
            result(nil)
        } else {
            result(FlutterError(code: "LOAD_FAILED", message: "Failed to load model", details: nil))
        }
    }
}
