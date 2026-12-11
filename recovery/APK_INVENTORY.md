# APK inventory — vTranslate_sign.apk

## Input and metadata

- File gốc: `(Mới) vTranslate_sign.apk`
- Size: khoảng 180 MiB (188,743,680 bytes theo inventory ban đầu)
- ZIP entries: 1,432
- DEX: `classes.dex` (10,462,628 bytes), `classes2.dex` (2,423,204 bytes)
- Android Gradle Plugin ghi trong APK metadata: 8.13.2
- Embedded build revision: `327d5eb1220f8de8102e647096df2e7ea5df9475`

## Application identity

- Package trong manifest: `com.tieuhongtuyen.vtranslate`
- Main Activity: `com.tieuhongtuyen.vtranslate.MainActivity`
- Application class: `com.tieuhongtuyen.vtranslate.vTranslateApp`
- Version code/name: 75 / 8.0
- minSdk 26, targetSdk 34, compile SDK 34

## Recovery đã được commit

- JADX reconstructed Java: khoảng 9,723 tệp trong `recovered/vTranslate/java/sources/`.
- APKTool Smali: khoảng 11,173 tệp trong `recovered/vTranslate/resources/smali/`.
- APKTool resources, manifest và assets nằm trong `recovered/vTranslate/resources/`.
- Đây là kết quả decompile/giải mã, không phải source Kotlin nguyên bản; tên biến, cấu trúc và một phần logic có thể đã bị mất hoặc biến đổi.

## Framework / dependencies evidence

Manifest và metadata xác nhận component discovery cho Firebase Realtime Database, Firebase Remote Config, Firebase App Check, ML Kit. APK có metadata AndroidX Compose, Material 3, Navigation Compose, Hilt và Kotlin coroutines. Đây là bằng chứng thư viện được đóng gói, không bảo đảm tất cả đều có thể build lại trực tiếp từ Java dump.

## Build configuration gap

Kiểm tra cây repo tại ngày 2026-12-11:
- Không tìm thấy `settings.gradle(.kts)`.
- Không tìm thấy `build.gradle(.kts)`.
- Không tìm thấy Gradle wrapper hoặc `gradle-wrapper.properties`.
- Không tìm thấy `google-services.json`.

Do đó repo chưa phải project Android Gradle buildable. Không được suy đoán dependency graph hoàn chỉnh chỉ từ danh sách thư viện trong APK. Cần khôi phục build configuration từ source revision đáng tin cậy hoặc tái dựng thủ công, sau đó kiểm thử.

## Những nhóm tính năng / asset quan sát được

- OCR: PaddleOCR và ML Kit.
- Subtitle: `SubtitleForegroundService`.
- TTS tiếng Việt: VieNeu/Kokoro, Piper/eSpeak NG assets.
- Overlay: `BubbleService`, `CapturePermissionActivity`.
- Database: `AppDatabase`.
- Network: `GeminiWebClient`.
- Native libraries gồm FFmpeg, PaddleOCR NCNN, ONNX Runtime, OpenCV, sherpa-onnx, llama và translate JNI.

## Cảnh báo

Không thay package `com.tieuhongtuyen.vtranslate`, Firebase configuration hoặc signing identity tùy tiện. Kiểm tra lại provider authorities, Firebase options, deeplinks, backup rules và LicenseManager trước mọi thay đổi. Chi tiết kế hoạch dựng lại nằm trong `docs/ANDROID_REBUILD_BASELINE.md`.
