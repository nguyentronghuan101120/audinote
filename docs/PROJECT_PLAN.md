# 📱 AUDINOTE - Project Plan

> **Ứng dụng chuyển đổi Video/Audio thành Text sử dụng Whisper AI**

---

## 📋 Mục lục

1. [Tổng quan dự án](#tổng-quan-dự-án)
2. [Yêu cầu chức năng](#yêu-cầu-chức-năng)
3. [Kiến trúc hệ thống](#kiến-trúc-hệ-thống)
4. [Công nghệ sử dụng](#công-nghệ-sử-dụng)
5. [Kế hoạch triển khai](#kế-hoạch-triển-khai)
6. [Cấu trúc dự án](#cấu-trúc-dự-án)
7. [Tài liệu tham khảo](#tài-liệu-tham-khảo)

---

## 🎯 Tổng quan dự án

### Mục tiêu

Xây dựng ứng dụng **Audinote** - một công cụ chuyển đổi video và audio thành văn bản (transcription) sử dụng **OpenAI Whisper model** chạy **offline** trên thiết bị.

### Đặc điểm chính

- ✅ **Offline** - Không cần kết nối internet
- ✅ **Miễn phí** - Không tốn phí API
- ✅ **Đa ngôn ngữ** - Hỗ trợ 99+ ngôn ngữ
- ✅ **Hiệu suất cao** - Tận dụng hardware acceleration (CoreML, Metal)
- ✅ **Đa nền tảng** - macOS, iOS, Android (Windows tạm hoãn)

### Nền tảng ưu tiên

| Nền tảng | Ưu tiên       | Trạng thái      |
| -------- | ------------- | --------------- |
| macOS    | 🥇 Cao nhất   | Đang phát triển |
| Android  | 🥇 Cao        | Sẽ phát triển   |
| iOS      | 🥈 Trung bình | Sẽ phát triển   |
| Windows  | ⏸️ Tạm hoãn   | Chưa bắt đầu    |

---

## 📱 Yêu cầu chức năng

### Màn hình HOME

```
┌─────────────────────────────────┐
│           AUDINOTE              │
├─────────────────────────────────┤
│                                 │
│    [📁 Chọn File Video/Audio]   │
│    hoặc kéo thả file vào đây    │
│                                 │
│    Tên file: example.mp3        │
│                                 │
│    [▶️ Transcribe]  [❌ Hủy]    │
│                                 │
│    ████████░░░░░ 60%            │
│                                 │
├─────────────────────────────────┤
│  Kết quả:                       │
│  ┌───────────────────────────┐  │
│  │ Lorem ipsum dolor sit     │  │
│  │ amet, consectetur...      │  │
│  └───────────────────────────┘  │
│                                 │
│         [📋 Copy Text]          │
│                                 │
└─────────────────────────────────┘
```

**Chức năng:**
| # | Chức năng | Mô tả |
|---|-----------|-------|
| 1 | File picker | Chọn file video/audio từ bộ nhớ |
| 2 | **Drag & Drop** | Kéo thả file audio/video vào màn hình Home |
| 3 | Hiển thị tên file | Hiển thị tên file đã chọn |
| 4 | Transcribe button | Bắt đầu quá trình transcribe |
| 5 | Cancel button | Hủy quá trình transcribe |
| 6 | Progress indicator | Hiển thị tiến độ xử lý |
| 7 | Text result | Hiển thị raw text kết quả |
| 8 | Copy button | Copy toàn bộ text vào clipboard |

**Drag & Drop:**
- Hỗ trợ kéo thả file audio/video từ Finder/Desktop vào app
- Chỉ hoạt động ở màn hình Home
- Hiển thị overlay "Drop file here" khi đang drag file hợp lệ
- Validate extension file (chỉ accept audio/video)
- Không cho drop khi đang transcribe
- Sử dụng package `desktop_drop` (hỗ trợ macOS, Windows, Linux, Web)

### Màn hình SETTINGS

```
┌─────────────────────────────────┐
│            SETTINGS             │
├─────────────────────────────────┤
│  📦 WHISPER MODELS              │
│  ─────────────────────────────  │
│  ○ tiny    (75MB)    [Tải]     │
│  ● base    (142MB)   ✅ Đang dùng│
│  ○ small   (466MB)   [Tải]     │
│  ○ medium  (1.5GB)   [Tải]     │
│  ○ large   (3GB)     [Tải]     │
│                                 │
│  ████████████░░░ 80% đang tải...│
│                                 │
├─────────────────────────────────┤
│  🌐 NGÔN NGỮ TRANSCRIBE         │
│  ─────────────────────────────  │
│  [Auto-detect ▼]                │
│                                 │
└─────────────────────────────────┘
```

**Chức năng:**
| # | Chức năng | Mô tả |
|---|-----------|-------|
| 1 | Danh sách model | Hiển thị các model Whisper có thể chọn |
| 2 | Model info | Hiển thị dung lượng mỗi model |
| 3 | Download button | Tải model về máy |
| 4 | Download progress | Hiển thị tiến độ tải |
| 5 | Model status | Trạng thái: chưa tải / đang tải / đã tải / đang dùng |
| 6 | Language selector | Chọn ngôn ngữ transcribe (auto-detect hoặc cụ thể) |

### Định dạng file hỗ trợ

- **Audio:** mp3, wav, m4a, flac, ogg, aac
- **Video:** mp4, mkv, webm, mov, avi

### UI/UX

- Giao diện **đơn giản**, không màu mè
- Tập trung vào **chức năng chính**
- Không có dark/light mode toggle
- Không có share/save to file

---

## 🏗️ Kiến trúc hệ thống

### Tổng quan kiến trúc

```
┌─────────────────────────────────────────────────────────┐
│                    FLUTTER APP                          │
│  ┌───────────────────────────────────────────────────┐  │
│  │                   DART UI                         │  │
│  │  • Home Screen (File picker, Transcribe, Copy)   │  │
│  │  • Settings Screen (Model, Language)             │  │
│  └───────────────────────────────────────────────────┘  │
│                         │                               │
│                         │ MethodChannel                 │
│                         ▼                               │
│  ┌───────────────────────────────────────────────────┐  │
│  │              NATIVE SWIFT CODE                    │  │
│  │  • WhisperBridge.swift                           │  │
│  │  • Model download & management                   │  │
│  │  • Audio processing                              │  │
│  └───────────────────────────────────────────────────┘  │
│                         │                               │
│                         ▼                               │
│  ┌───────────────────────────────────────────────────┐  │
│  │           whisper.cpp XCFramework                │  │
│  │  • CoreML (Apple Neural Engine) ⚡               │  │
│  │  • Metal (GPU acceleration) ⚡                   │  │
│  │  • Optimized for Apple Silicon                   │  │
│  └───────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────┘
```

### Luồng hoạt động

```
┌──────────────────────────────────────────────────────────────┐
│                        USER ACTION                           │
│                    (Chọn file, bấm Transcribe)               │
└──────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌──────────────────────────────────────────────────────────────┐
│                      FLUTTER UI (Dart)                       │
│  1. Nhận file path từ file picker                           │
│  2. Gọi WhisperService.transcribe(filePath)                 │
└──────────────────────────────────────────────────────────────┘
                              │
                              │ MethodChannel.invokeMethod('transcribe')
                              ▼
┌──────────────────────────────────────────────────────────────┐
│                   NATIVE SWIFT CODE                          │
│  1. Nhận file path từ Flutter                               │
│  2. Load Whisper model (nếu chưa load)                      │
│  3. Gọi whisper.cpp để transcribe                           │
│  4. Sử dụng CoreML + Metal để tăng tốc                      │
│  5. Trả kết quả text về Flutter                             │
└──────────────────────────────────────────────────────────────┘
                              │
                              │ MethodChannel result
                              ▼
┌──────────────────────────────────────────────────────────────┐
│                      FLUTTER UI (Dart)                       │
│  1. Nhận text result                                        │
│  2. Hiển thị trên màn hình                                  │
│  3. User có thể copy                                        │
└──────────────────────────────────────────────────────────────┘
```

### Tại sao chọn kiến trúc này?

| Vấn đề                                              | Giải pháp                                |
| --------------------------------------------------- | ---------------------------------------- |
| Flutter packages (whisper_ggml) có thể không tối ưu | Viết native Swift để kiểm soát hoàn toàn |
| Cần tận dụng CoreML + Metal                         | Native Swift có thể gọi trực tiếp        |
| Vẫn muốn UI đẹp, cross-platform                     | Flutter làm UI                           |

---

## 🔧 Công nghệ sử dụng

### Framework & Languages

| Thành phần           | Công nghệ      | Mục đích             |
| -------------------- | -------------- | -------------------- |
| UI Framework         | Flutter (Dart) | Giao diện người dùng |
| Native Code          | Swift          | Xử lý transcription  |
| Transcription Engine | whisper.cpp    | Speech-to-text       |
| Communication        | MethodChannel  | Dart ↔ Swift         |

### Hardware Acceleration

| Backend       | Nền tảng   | Mô tả                              |
| ------------- | ---------- | ---------------------------------- |
| **CoreML**    | macOS, iOS | Apple Neural Engine - cực kỳ nhanh |
| **Metal**     | macOS, iOS | GPU acceleration cho Apple Silicon |
| **NEON SIMD** | Android    | ARM CPU optimizations              |
| **Vulkan**    | Android    | GPU acceleration (nếu hỗ trợ)      |

### Whisper Models (Simplified - 3 Tiers)

| Tier | Model  | Size   | Speed | Độ chính xác | Use Case |
| ---- | ------ | ------ | ----- | ------------ | -------- |
| **Fast** | tiny   | 75 MB  | 32x faster | ~12-15% WER | Quick notes, drafts |
| **Balance** | small  | 466 MB | 6x faster  | ~5-6% WER   | Daily use, general |
| **Accurate** | medium | 1.5 GB | 2x faster  | ~5% WER     | Important meetings |

> **Note:** Large models đã bị loại bỏ vì size quá lớn (~3GB) và cải thiện không đáng kể so với medium.

### Flutter Packages (Tham khảo)

| Package                | Version | Downloads | License | Ghi chú                 |
| ---------------------- | ------- | --------- | ------- | ----------------------- |
| whisper_ggml           | 1.7.0   | 444       | MIT     | Được sử dụng nhiều nhất |
| whisper_kit            | 0.3.0   | 211       | MIT     | Nhiều tính năng         |
| whisper_flutter_coreml | 1.0.1   | 35        | GPL-3.0 | Hạn chế license         |

> **Lưu ý:** Dự án này sử dụng native Swift thay vì Flutter packages để đạt hiệu suất tối đa.

---

## 📅 Kế hoạch triển khai

### Phase 1: Flutter UI (Ưu tiên cao nhất)

| #   | Task                     | Mô tả                                     | Trạng thái    |
| --- | ------------------------ | ----------------------------------------- | ------------- |
| 1   | Tạo Flutter project      | Setup project với macOS support           | ✅ Hoàn thành |
| 2   | Setup dependencies       | provider ^6.1.5+1, file_picker ^10.3.8    | ✅ Hoàn thành |
| 3   | Cấu trúc thư mục         | presentation/, services/, models/, utils/ | ✅ Hoàn thành |
| 4   | Utils (constants, theme) | Constants và Theme configuration          | ✅ Hoàn thành |
| 5   | Models                   | whisper_model, transcription_result       | ✅ Hoàn thành |
| 6   | Services                 | whisper_service (MethodChannel interface) | ✅ Hoàn thành |
| 7   | Providers                | transcription_provider, settings_provider | ✅ Hoàn thành |
| 8   | Widgets                  | file_picker_button, progress, result_view | ✅ Hoàn thành |
| 9   | Screens                  | home_screen, settings_screen              | ✅ Hoàn thành |
| 10  | Integration              | Kết nối tất cả components                 | ✅ Hoàn thành |

### Phase 2: Native macOS Code

| #   | Task              | Mô tả                            | Trạng thái    |
| --- | ----------------- | -------------------------------- | ------------- |
| 1   | Setup whisper.cpp | Thêm XCFramework vào Xcode       | ✅ Hoàn thành |
| 2   | Native Swift code | WhisperBridge với CoreML + Metal | ✅ Hoàn thành |
| 3   | Platform Channel  | MethodChannel Dart ↔ Swift       | ✅ Hoàn thành |
| 4   | Model management  | Download, select, delete models  | ✅ Hoàn thành |
| 5   | Bug fixes         | Threading, cancel, edge cases    | ✅ Hoàn thành |
| 6   | Performance       | Benchmark, logging               | ✅ Hoàn thành |

#### Chi tiết Phase 2:

**Task 1 - Setup whisper.cpp:** ✅

- Clone và build whisper.cpp v1.8.3 XCFramework
- Copy vào `macos/Frameworks/whisper.xcframework`
- Cấu hình Xcode project (Framework Search Paths, Embed & Sign)
- Fix symlink và code signing

**Task 2-4 - Các file đã tạo:** ✅

- `macos/Runner/WhisperBridge.swift` - Tích hợp whisper.cpp API thực sự
  - Load/unload model
  - Transcribe audio với progress callback
  - Audio conversion (AVFoundation → PCM float 16kHz)
  - Performance logging (real-time factor, processing time)
- `macos/Runner/ModelManager.swift` - Quản lý download/delete/select models
  - Download với progress tracking
  - Cancel download support
  - Model validation
- `macos/Runner/WhisperMethodChannel.swift` - Platform Channel handler
  - Thread-safe callbacks (DispatchQueue.main.async)

**Task 5 - Bug fixes:** ✅

- Fix threading issue: Wrap tất cả `channel.invokeMethod` trong `DispatchQueue.main.async`
- Fix download cancel: Thêm `hasCompleted` flag trong DownloadDelegate
- Ngăn chuyển màn khi đang download: PopScope + AlertDialog
- Thêm network entitlements cho macOS sandbox

**Task 6 - Performance:** ✅

- Thêm performance logging (audio load time, whisper processing time, real-time factor)
- Tối ưu n_threads: `min(4, processorCount)` theo khuyến nghị whisper.cpp
- GPU Metal đang hoạt động: Real-time factor ~45x với model small

**Build Status:** ✅ Build thành công

**Performance Benchmark (model: small, Apple M4 Pro):**
| Metric | Value |
|--------|-------|
| Video 4.9 phút | ~6.5 giây xử lý |
| Real-time factor | 45x |
| GPU | Metal (active) |
| Flash Attention | Enabled |

### Phase 3: Android

| #   | Task                | Mô tả                          | Trạng thái |
| --- | ------------------- | ------------------------------ | ---------- |
| 1   | Native Kotlin code  | WhisperBridge với JNI          | ⏳ Pending |
| 2   | whisper.cpp Android | Build với NEON/Vulkan          | ⏳ Pending |
| 3   | Platform Channel    | MethodChannel Dart ↔ Kotlin    | ⏳ Pending |
| 4   | Testing             | Benchmark trên Android devices | ⏳ Pending |

### Phase 4: iOS

| #   | Task             | Mô tả                       | Trạng thái |
| --- | ---------------- | --------------------------- | ---------- |
| 1   | Reuse macOS code | Swift code tương tự macOS   | ⏳ Pending |
| 2   | iOS specific     | Permissions, UI adjustments | ⏳ Pending |
| 3   | Testing          | Benchmark trên iOS devices  | ⏳ Pending |

### Phase 5: Windows (Tạm hoãn)

| #   | Task           | Mô tả                  | Trạng thái  |
| --- | -------------- | ---------------------- | ----------- |
| 1   | Research       | Tìm hiểu cách tích hợp | ⏸️ Tạm hoãn |
| 2   | Implementation | Native C++/Dart FFI    | ⏸️ Tạm hoãn |

---

## 📂 Cấu trúc dự án

```
audinote/
├── lib/                                    # FLUTTER/DART CODE
│   ├── main.dart                           # Entry point + App config
│   ├── presentation/                       # UI LAYER
│   │   ├── screens/
│   │   │   ├── home_screen.dart            # Màn hình chính (UI only)
│   │   │   └── settings_screen.dart        # Màn hình cài đặt (UI only)
│   │   ├── providers/                      # STATE MANAGEMENT + LOGIC
│   │   │   ├── transcription_provider.dart # Logic transcription
│   │   │   └── settings_provider.dart      # Logic settings/model
│   │   └── widgets/
│   │       ├── file_picker_button.dart     # Button chọn file
│   │       ├── transcription_progress.dart # Progress bar
│   │       ├── result_view.dart            # Hiển thị kết quả
│   │       └── model_list_item.dart        # Model item trong settings
│   ├── services/
│   │   └── whisper_service.dart            # MethodChannel interface
│   ├── models/
│   │   ├── whisper_model.dart              # Whisper model info
│   │   └── transcription_result.dart       # Kết quả transcription
│   └── utils/
│       ├── constants.dart                  # File extensions, method names
│       ├── strings.dart                    # UI strings (English)
│       └── theme.dart                      # Theme configuration
│
├── macos/                                  # NATIVE MACOS CODE
│   ├── Runner/
│   │   ├── AppDelegate.swift               # Setup MethodChannel
│   │   ├── WhisperBridge.swift             # Wrapper cho whisper.cpp
│   │   └── ModelManager.swift              # Quản lý model
│   └── Frameworks/
│       └── whisper.xcframework             # whisper.cpp compiled library
│
├── ios/                                    # NATIVE IOS CODE (tương tự macOS)
│   └── Runner/
│       ├── AppDelegate.swift
│       └── WhisperBridge.swift
│
├── android/                                # NATIVE ANDROID CODE
│   └── app/src/main/
│       ├── kotlin/.../
│       │   ├── MainActivity.kt
│       │   └── WhisperBridge.kt
│       └── jniLibs/                        # whisper.cpp compiled libraries
│
├── pubspec.yaml                            # Flutter dependencies
├── PROJECT_PLAN.md                         # File này
└── README.md                               # Hướng dẫn sử dụng
```

### Kiến trúc Flutter

```
┌─────────────────────────────────────────┐
│           PRESENTATION LAYER            │
│  ┌───────────┐  ┌────────────────────┐  │
│  │  Screens  │  │      Widgets       │  │
│  └─────┬─────┘  └─────────┬──────────┘  │
│        └──────────┬───────┘             │
│                   │                     │
│          ┌───────┴────────┐             │
│          │   Providers    │             │
│          └───────┬────────┘             │
└──────────────────┼──────────────────────┘
                   │
          ┌───────┴────────┐
          │    Services    │
          └───────┬────────┘
                   │
          ┌───────┴────────┐
          │     Models     │
          └────────────────┘
```

**Nguyên tắc:**

- UI (Screens/Widgets) chỉ hiển thị, không xử lý logic
- Providers chứa toàn bộ business logic và state
- Services giao tiếp với native code qua MethodChannel
- Models định nghĩa cấu trúc dữ liệu

---

## 📚 Tài liệu tham khảo

### whisper.cpp

- **Repository:** https://github.com/ggml-org/whisper.cpp
- **XCFramework releases:** https://github.com/ggml-org/whisper.cpp/releases
- **Swift integration:** https://github.com/ggml-org/whisper.cpp/tree/master/examples/whisper.swiftui

### Flutter Platform Channels

- **Documentation:** https://docs.flutter.dev/platform-integration/platform-channels
- **Swift example:** https://docs.flutter.dev/platform-integration/platform-channels#example-swift

### OpenAI Whisper

- **Original repo:** https://github.com/openai/whisper
- **Model sizes:** https://github.com/openai/whisper#available-models-and-languages

### Flutter Packages (Tham khảo)

- **whisper_ggml:** https://pub.dev/packages/whisper_ggml
- **whisper_kit:** https://pub.dev/packages/whisper_kit

---

## 📝 Ghi chú

### Quyết định thiết kế

1. **Tại sao dùng native code thay vì Flutter package?**

   - Kiểm soát hoàn toàn hardware acceleration
   - Hiệu suất tối đa với CoreML + Metal
   - Không phụ thuộc vào package bên thứ 3

2. **Tại sao tập trung macOS trước?**

   - Apple Silicon có hiệu suất AI tốt nhất
   - CoreML + Metal được tối ưu sẵn
   - Dễ debug và phát triển

3. **Tại sao tạm hoãn Windows?**
   - Cần research thêm về integration
   - Không có hardware acceleration tốt như Apple
   - Ưu tiên các nền tảng mobile trước

### Rủi ro và giải pháp

| Rủi ro                   | Giải pháp                          |
| ------------------------ | ---------------------------------- |
| Model quá lớn cho mobile | Sử dụng model tiny/base cho mobile |
| Transcription chậm       | Sử dụng hardware acceleration      |
| Memory issues            | Lazy loading, model unloading      |
| File format không hỗ trợ | Sử dụng FFmpeg để convert          |

### Known Issues: Large-v3 Repetition Problem

**Vấn đề:** Khi sử dụng model Large-v3 hoặc Large-v3-Turbo, transcription có thể bị lặp lại liên tục. Ví dụ: audio nói "A - B - C - D" nhưng output là "A - A - A - B - C...".

**Nguyên nhân gốc (đã xác nhận từ whisper.cpp source code và GitHub issues):**

1. **`no_context = false` trong WhisperBridge.swift (line 282)**
   - Hiện tại code đang set `params.no_context = false` (dùng previous context)
   - Default của whisper.cpp là `no_context = true`
   - Khi `no_context = false`, model dùng text đã transcribe trước đó làm context
   - Nếu một segment bị lặp, context mang theo text lặp đó → model tiếp tục lặp
   - Theo GitHub issues, đổi sang `no_context = true` giảm ~90% hallucination/repetition

2. **Large-v3 đặc biệt dễ bị lỗi này**
   - Large-v3 có WER cao hơn Large-v2 ~4x trong một số trường hợp
   - Vấn đề không xảy ra với small/medium models

3. **Default parameters đã có fallback mechanism:**
   ```cpp
   temperature = 0.0f          // Bắt đầu deterministic
   temperature_inc = 0.2f      // Tăng 0.2 mỗi lần retry
   entropy_thold = 2.4f        // Phát hiện repetition
   logprob_thold = -1.0f       // Phát hiện low quality
   greedy.best_of = 5          // 5 candidates
   ```

**Giải pháp tiềm năng (TODO):**

| Option | Mô tả | Độ phức tạp | Hiệu quả |
|--------|-------|-------------|----------|
| A | Đổi `no_context = true` cho large models | Thấp | Cao (~90%) |
| B | Điều chỉnh `n_max_text_ctx = 64` (giảm context window) | Thấp | Trung bình |
| C | Tăng `entropy_thold = 2.8` (phát hiện lặp sớm hơn) | Thấp | Trung bình |
| D | Dùng Large-v3-Turbo thay vì Large-v3 | Thấp | Chưa rõ |
| E | Post-processing: Phát hiện và loại bỏ segments lặp | Cao | Trung bình |
| F | Kết hợp nhiều giải pháp | Cao | Rất cao |

**Tham khảo:**
- https://github.com/ggml-org/whisper.cpp/issues/1507 (Large-v3 repeats)
- https://github.com/ggml-org/whisper.cpp/issues/2445 (Hallucinations with previous context)
- https://github.com/openai/whisper/discussions/679 (condition_on_previous_text solution)

---

## 🚀 Tối ưu hiệu năng (TODO)

### Đã thực hiện ✅

| Tối ưu              | Mô tả                                      | Kết quả           |
| ------------------- | ------------------------------------------ | ----------------- |
| GPU Metal           | Enable `use_gpu = true`                    | Hardware accel    |
| Flash Attention     | Enable `flash_attn = true`                 | Tăng tốc encoder  |
| ~~CoreML Encoder~~  | ~~Chạy encoder trên Apple Neural Engine~~  | **Đã loại bỏ** (phức tạp, lợi ích không đáng kể với model nhỏ)|
| Thread optimization | `n_threads = max(4, min(8, activeProcs))`  | Tận dụng CPU hơn  |
| BLAS backend        | Accelerate framework                       | Matrix operations |
| Parallel processing | `whisper_full_parallel` cho audio > 60s    | Tăng tốc file dài |
| Auto processors     | Tự động tính toán dựa trên memory/CPU/CoreML| Tối ưu tài nguyên |
| CoreML limit        | Giới hạn 4 processors khi có CoreML        | Tránh ANE bottleneck|
| Suppress tokens     | `suppress_blank=true, suppress_nst=true`   | Giảm noise        |
| Detailed logging    | System info, timings, model info           | Debug hiệu năng   |
| **VAD (Voice Activity Detection)** | Silero VAD v5.1.2 bundled (~864KB) | **58% audio reduction** |

**Benchmark kết quả (Apple M4 Pro, 48GB RAM, model medium + CoreML):**

| Config | Processing Time | Real-time Factor | Ghi chú |
|--------|-----------------|------------------|---------|
| Không VAD | 7.5s | 39x | Xử lý toàn bộ 292s audio |
| **Có VAD** | **6.2s** | **46.9x** | Chỉ xử lý 116.77s speech (58% reduction) |

**VAD Details:**
- Model: Silero VAD v5.1.2 (~864KB, bundled)
- Detected: 59 speech segments
- Speech duration: 116.77s / 292.66s (40% là speech)
- VAD processing time: 710ms

### Đã loại bỏ ❌

| Tối ưu           | Lý do loại bỏ                                                    |
| ---------------- | ---------------------------------------------------------------- |
| CoreML Encoder   | Phức tạp, lợi ích không đáng kể với model nhỏ (tiny/small/medium)|
| Quantized models | Đơn giản hóa - chỉ dùng full precision models                   |

### Chưa thực hiện ⏳

| Tối ưu           | Mô tả                           | Độ phức tạp | Ước tính cải thiện            |
| ---------------- | ------------------------------- | ----------- | ----------------------------- |
| Streaming mode   | Real-time transcription         | Cao         | UX tốt hơn cho audio dài      |
| Batch processing | Xử lý nhiều file cùng lúc       | Trung bình  | Productivity                  |

### Cần đánh giá lại ⚠️

| Tối ưu              | Vấn đề                                                                |
| ------------------- | --------------------------------------------------------------------- |
| Parallel processing | Theo whisper.cpp docs: "transcription quality may be degraded near boundaries". Cần benchmark so sánh speed vs accuracy. |

### Ước tính thời gian xử lý (model: medium + VAD)

| Video Duration | Processing Time | Real-time Factor | Ghi chú |
| -------------- | --------------- | ---------------- | ------- |
| 5 phút         | ~6 giây         | 47x              | VAD giảm 58% |
| 1 giờ          | ~77 giây        | 47x              | ~1.3 phút |
| 5 giờ          | ~6.4 phút       | 47x              | |
| 10 giờ         | ~12.8 phút      | 47x              | |

> **Note:** Thời gian thực tế phụ thuộc vào tỷ lệ speech/silence trong audio. Audio có nhiều silence sẽ nhanh hơn.

---

## 🔄 Changelog

| Ngày       | Thay đổi                                                                          |
| ---------- | --------------------------------------------------------------------------------- |
| 2026-01-14 | Tạo project plan, khởi tạo Flutter project                                        |
| 2026-01-14 | Cập nhật cấu trúc dự án (presentation layer), thêm kiến trúc Flutter với Provider |
| 2026-01-14 | Hoàn thành Phase 1: Flutter UI (models, services, providers, widgets, screens)    |
| 2026-01-14 | Thêm strings.dart, mock transcription, cập nhật 25 whisper models                 |
| 2026-01-16 | Phase 2: Tạo WhisperBridge.swift, ModelManager.swift, WhisperMethodChannel.swift  |
| 2026-01-16 | Phase 2: Setup Platform Channel (MethodChannel Dart ↔ Swift)                      |
| 2026-01-16 | Phase 2: Cập nhật WhisperService để nhận download progress từ native              |
| 2026-01-16 | Refactor UI: Sử dụng AppSnackbar, AppLoading từ design_system                     |
| 2026-01-16 | Phase 2: Clone và build whisper.cpp v1.8.3 XCFramework                            |
| 2026-01-16 | Phase 2: Cấu hình Xcode project, fix symlink và code signing                      |
| 2026-01-16 | Phase 2: Cập nhật WhisperBridge.swift với whisper.cpp API thực sự                 |
| 2026-01-16 | Phase 2: Build thành công audinote.app (54.0MB)                                   |
| 2026-01-16 | Fix: Threading issue - wrap channel.invokeMethod trong DispatchQueue.main.async   |
| 2026-01-16 | Fix: Download cancel - thêm hasCompleted flag trong DownloadDelegate              |
| 2026-01-16 | Feature: Ngăn chuyển màn khi đang download (PopScope + AlertDialog)               |
| 2026-01-16 | Feature: Thêm performance logging (real-time factor, processing time)             |
| 2026-01-16 | Optimize: n_threads = min(4, processorCount) theo khuyến nghị whisper.cpp         |
| 2026-01-16 | Benchmark: Real-time factor ~45x với model small trên Apple M4 Pro                |
| 2026-01-17 | Cleanup: Xóa whisper.cpp source folders (sử dụng pre-built xcframework)           |
| 2026-01-17 | Cleanup: Xóa whisper.xcframework.backup (không cần backup)                        |
| 2026-01-17 | Fix: Thêm **/whisper.cpp/ vào .gitignore để tránh embedded git repo warning       |
| 2026-01-17 | Perf: Thêm detailed logging (system info, timings, model info)                    |
| 2026-01-17 | Perf: Tăng n_threads từ 4 lên 8 để tận dụng CPU tốt hơn                          |
| 2026-01-17 | Perf: Thêm whisper_full_parallel cho audio > 60s                                  |
| 2026-01-17 | Perf: Enable suppress_blank và suppress_nst để tăng tốc                           |
| 2026-01-17 | Perf: Tự động tính toán số processors dựa trên memory, CPU, CoreML                |
| 2026-01-17 | Perf: Giới hạn 4 processors khi có CoreML (ANE bottleneck)                        |
| 2026-01-17 | Benchmark: 39x real-time với model medium trên Apple M4 Pro + CoreML              |
| 2026-01-17 | Feature: Thêm VAD (Voice Activity Detection) với Silero VAD v5.1.2                |
| 2026-01-17 | Feature: VAD model bundled vào app (~864KB), không cần download riêng             |
| 2026-01-17 | Perf: VAD giảm 58% audio cần xử lý (chỉ transcribe speech segments)               |
| 2026-01-17 | Benchmark: 46.9x real-time với VAD + model medium (cải thiện 20% so với không VAD)|
| 2026-01-17 | Feature: Thêm Drag & Drop file audio/video vào màn hình Home                      |
| 2026-01-17 | Feature: Sử dụng package `desktop_drop` cho drag & drop (macOS, Windows, Linux, Web)|
| 2026-01-17 | Feature: Hiển thị overlay "Drop file here" khi đang drag file hợp lệ              |
| 2026-01-17 | Rule: Cập nhật flutter-monorepo.mdc với melos commands và generated files rules   |

---

_Document created: 2026-01-14_
_Last updated: 2026-01-22_
|| 2026-01-18 | **REFACTOR: Đơn giản hóa Model System**                                           |
|| 2026-01-18 | - Loại bỏ CoreML encoder support (phức tạp, lợi ích không đáng kể)                |
|| 2026-01-18 | - Loại bỏ Quantized models (q8) - chỉ giữ full precision                          |
|| 2026-01-18 | - Loại bỏ Large models - chỉ giữ 3 tiers: Fast (tiny), Balance (small), Accurate (medium) |
|| 2026-01-18 | - ModelManager.swift giảm từ ~770 dòng xuống ~320 dòng                            |
|| 2026-01-18 | - Thêm ModelTier enum với localization support                                    |
|| 2026-01-18 | Fix: Cancel transcription - thêm abort_callback để dừng whisper thực sự          |
|| 2026-01-18 | Rule: Thêm localization rules vào flutter-monorepo.mdc (NEVER hardcode text)      |
|| 2026-01-18 | UI: Hiển thị tier badge (Fast/Balance/Accurate) với icon và màu sắc              |
|| 2026-01-18 | Benchmark: tiny model - 117x real-time factor cho file 2 tiếng                    |
|| 2026-01-22 | Doc: Thêm Known Issues section về Large-v3 Repetition Problem                     |
|| 2026-01-22 | - Nguyên nhân: `no_context = false` gây context propagation của text lặp          |
|| 2026-01-22 | - Tham khảo: whisper.cpp issues #1507, #2445, openai/whisper #679                 |
|| 2026-01-22 | - Giải pháp tiềm năng: Option A-F với độ phức tạp và hiệu quả khác nhau           |