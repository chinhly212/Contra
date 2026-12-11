> **LƯU Ý — TÀI LIỆU LỊCH SỬ, KHÔNG CÒN LÀ CHÍNH SÁCH HIỆN HÀNH (2026-12-11):** Các mô tả PRO, paywall TTS, gói trả phí hoặc feature entitlement bên dưới đã bị thay thế. Chính sách hiện tại: mọi chức năng đều miễn phí trong thời gian dùng thử 14 ngày; khi hết hạn, toàn bộ ứng dụng bị khóa cho đến khi giấy phép hợp lệ được kích hoạt. Không triển khai các đề xuất PRO trong tài liệu này. Giữ nội dung để tra cứu lịch sử và đối chiếu mã APK.

# ConTra Legacy ViewModel and LicenseManager Located

Date: 2026-12-11

This supersedes the earlier assumption that the ViewModel was missing from Smali. The original classes are present under R8-obfuscated package names.

## Exact class mapping

- JADX-visible ViewModel type referenced by MainActivity: `p315w8.C8651m`.
- Actual Smali descriptor: `Lw8/m;`.
- File: `recovered/vTranslate/resources/smali/w8/m.smali`.
- `w8/m` extends AndroidX Lifecycle ViewModel.
- Its constructor receives:
  - `Ld9/k;` — dependency named `licenseManager`.
  - `Lga/a;` — dependency named `dataRepository`.
  - `Lv9/a;` — `appUpdateChecker`.
  - `Lv9/b;` — `appUpdateDownloader`.
- MainActivity factory/provider support is in `recovered/vTranslate/resources/smali/w8/e.smali` and `w8/f.smali`.

## Legacy LicenseManager

- Exact Smali descriptor: `Ld9/k;`.
- File: `recovered/vTranslate/resources/smali/d9/k.smali`.
- Constructor parameter names in Kotlin metadata/debug strings include:
  - `secureLicenseStore`
  - `memberCodeOverrideManager`
  - `deviceTrackerManager`
  - `deviceFingerprintHelper`
  - `licenseDeviceResolver`
- The class directly uses Firebase Realtime Database and Firebase Remote Config.
- It logs device ID and member code, manages secure-license state, and includes cached PRO/trial validation paths.
- It observes the Firebase license node and active-device records.

## Implications for safe migration

1. Do not replace or bypass `Ld9/k;` or its Firebase checks.
2. Supabase account linking should be additive and separate from legacy member-code authentication.
3. The app must not trust a typed member code as proof of ownership; issue one-time claim tokens only after server-side legacy-owner verification.
4. Before editing Smali, map the exact public methods and state flows in `d9/k.smali`, `w8/m.smali`, and TTS classes. Preserve secure cache, HMAC/device tracking, and signing certificate pin.
5. Entitlement execution checks remain limited to:
   - `tts_vieneu`
   - `voice_cloning`
   - `voice_model_download`
   All other functionality remains FREE.

## Current status

The key ViewModel and LicenseManager classes are now located. This is a source-tracing milestone only: no Android Supabase Auth integration, TTS guards, or new PRO APK have been built yet.
