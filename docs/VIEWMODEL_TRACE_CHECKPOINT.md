> **LƯU Ý — TÀI LIỆU LỊCH SỬ, KHÔNG CÒN LÀ CHÍNH SÁCH HIỆN HÀNH (2026-12-11):** Các mô tả PRO, paywall TTS, gói trả phí hoặc feature entitlement bên dưới đã bị thay thế. Chính sách hiện tại: mọi chức năng đều miễn phí trong thời gian dùng thử 14 ngày; khi hết hạn, toàn bộ ứng dụng bị khóa cho đến khi giấy phép hợp lệ được kích hoạt. Không triển khai các đề xuất PRO trong tài liệu này. Giữ nội dung để tra cứu lịch sử và đối chiếu mã APK.

# ConTra ViewModel Trace Checkpoint

Date: 2026-12-11

## Correction: the ViewModel was found

The earlier checkpoint incorrectly stated that the ViewModel class was absent. The class is present in the committed Smali tree under its obfuscated runtime descriptor:

- Runtime descriptor: `Lw8/m;`
- File: `recovered/vTranslate/resources/smali/w8/m.smali`
- JADX mapped/deobfuscated reference: `p315w8.C8651m`

The descriptor mismatch explains why a filename search for `C8651m` did not find it.

## Confirmed ViewModel dependencies

`Lw8/m;` extends AndroidX `ViewModel` and its constructor receives:

- `Ld9/k;` — LicenseManager
- `Lga/a;` — data repository
- `Lv9/a;` — app update checker
- `Lv9/b;` — app update downloader

The ViewModel exposes state backed by the LicenseManager, including the existing activation/trial/member-code state observed from MainActivity.

## Confirmed legacy LicenseManager

File: `recovered/vTranslate/resources/smali/d9/k.smali`

Constructor dependencies explicitly identify:
- DataStoreManager
- SecureLicenseStore
- MemberCodeOverrideManager
- DeviceTrackerManager
- DeviceFingerprintHelper
- LicenseDeviceResolver

It initializes Firebase Realtime Database and Firebase Remote Config. It observes the legacy license node and active-device records. The effective member code is resolved by method `c()`, which reads encrypted stored code `adc_enc`, falls back to the device resolver's default code, and applies a member-code override when present.

Do not replace or bypass this legacy flow. In particular, preserve its secure storage, device tracking, Firebase listener behavior, and certificate pin check.

## Safe integration direction

1. Treat `Lw8/m;` as the actual ViewModel and `Ld9/k;` as the legacy license authority.
2. Trace the existing member-code verification result and the exact authenticated owner signal before issuing a Supabase account claim. A displayed member code alone is not proof of ownership.
3. Integrate Supabase Auth and one-time account claiming alongside the existing flow, not by replacing the LicenseManager.
4. Fetch effective entitlements from the authenticated Supabase session. Never accept an arbitrary account ID from the APK and never embed a service-role/admin secret.
5. Gate only these three execution permissions: `tts_vieneu`, `voice_cloning`, and `voice_model_download`. All other app features remain FREE.
6. Preserve the original signing-certificate SHA-256 pin check.

## Current implementation status

The ViewModel and LicenseManager have now been located and their dependency boundary identified. Android Supabase Auth integration, TTS execution guards, and a PRO APK are still not implemented. The existing baseline test APK is not PRO-gated.
## Deeper LicenseManager verification trace (2026-12-11)

Additional Smali inspection confirms the following:

- `Ld9/k;->a(...)` is an offline-cache integrity/time check. It reads `ce_enc` and `ce_hmac` from the secure preferences store, verifies the HMAC when possible, rejects a mismatched HMAC, rejects a missing/tampered cache sentinel, and rejects local time earlier than the cached timestamp. A legacy entry with no HMAC is explicitly trusted once; a Keystore-unavailable case also logs that the cached value is trusted.
- `Ld9/k;->b(...)` performs a related server-time-offset / last-seen anti-clock-rollback check. When local real time is behind the last-seen time it sets the legacy activation state false and the associated integer state to 1. It also persists the time through the DataStore flow when the check passes.
- `Ld9/i;` contains the 8-second Firebase-response timeout coroutine. If the license state remains null after the timeout, it marks the offline/timeout state and sets the license-state flow false.
- License observation is attached to `licenses/<effective_member_code>` using Firebase Realtime Database `addValueEventListener`. The listener object is instantiated as `com.google.android.gms.internal.measurement.t4` with constructor discriminator `0xf`; its implementation still needs to be mapped to determine the exact license record fields and validation rules.
- The constructor also observes `.info/serverTimeOffset`. Device metadata reporting is throttled to approximately 30 minutes in the inspected `Ld9/k;` flow and includes device/app information.

### Security conclusion

These checks establish integrity of a locally cached timestamp and consistency with Firebase/server time, but they do **not yet establish that the current person controls or owns the legacy member account**. The listener's record parsing and any device-binding/activation checks must be understood before using legacy state to issue a Supabase account claim. A member code, a locally cached HMAC, or a non-null activation flag alone must not be treated as sufficient ownership proof.

No Android Smali patch or PRO APK was produced by this trace. Keep the current integration status unchanged until the Firebase listener and the exact account-ownership proof are verified.
## Firebase license listener mapped (2026-12-11)

The listener class has now been identified: `com.google.android.gms.internal.measurement.t4` implements Firebase `ValueEventListener`; the constructor used by `LicenseManager` is `(Object, 0xf, Object)`, storing the `LicenseManager` and effective member-code string.

Confirmed behavior in `onDataChange`:
- It rate-limits callback processing to 10 events per 60 seconds.
- It compares the listener's member code with stored/override codes and can switch to a different effective code to avoid duplicate-code collisions.
- If the license node does not exist, it creates a numeric timestamp value at `licenses/<member_code>` representing a trial expiry, using Remote Config `trial_days_limit` (default 7 days) and Firebase server-time offset.
- If the node exists, it passes the raw snapshot value into the coroutine for further validation; the exact successful/expired state transition still needs the remainder of that coroutine traced.
- The listener does not show a user-authentication step. The Firebase node is keyed by a member code resolved on the device, and the client can create a missing trial record itself.

Ownership implication: this listener is not proof of account ownership. The legacy system appears to identify a device/member-code slot and manage a timestamp/trial value, not authenticate a human account. Do not auto-claim a Supabase account based only on this listener, member code, or its timestamp. A separate explicit account recovery/verification flow is needed before linking a legacy code to a Supabase user.