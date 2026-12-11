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
