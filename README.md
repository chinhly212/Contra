# ConTra — Android APK recovery and restoration

This repository reconstructs the Android application from the supplied `vTranslate_sign.apk`. The original APK is not the original source project; recovered Java, Smali and resources are being used to rebuild a maintainable Android project.

## Verified recovery status

- [x] APK inventory and recovery scripts committed.
- [x] JADX Java reconstruction committed under `recovered/vTranslate/java/`.
- [x] APKTool resources, manifest, assets and Smali committed under `recovered/vTranslate/resources/`.
- [x] Main application package identified as `com.tieuhongtuyen.vtranslate`; display name is `ConTra`.
- [x] MainActivity, OCR classes, overlay services, subtitle foreground service and VieNeu TTS/model classes are present in the recovered output.
- [x] LicenseManager and the legacy license flow have been inspected at Smali level.
- [x] Feature entitlement and PRO integration requirements documented in `docs/PRO_INTEGRATION.md`.
- [ ] Reconstruct the Android Gradle project and dependency configuration.
- [ ] Reconnect the recovered source/resources to a reproducible build.
- [ ] Run a successful debug build and device smoke tests.
- [ ] Implement and test feature-level entitlement checks without replacing the legacy identity/device/license safeguards.

**Current state:** the repository contains a large recovered code/resource tree, but does **not** yet contain a complete Android Gradle project at the repository root. A buildable APK has not yet been verified. Do not treat the recovered Java output as a drop-in original source tree: JADX output may contain obfuscated names, decompiler artifacts and incomplete Kotlin/Compose reconstruction.

## Important compatibility constraints

- Keep the existing member-code identity and its stored values. Do not generate a replacement ID for existing users.
- Preserve the legacy secure license cache/HMAC, device tracking, server-time/clock rollback checks and APK signing-certificate validation while the new entitlement system is introduced.
- Do not remove the legacy Firebase license flow until migration and rollback have been tested.
- Never put Supabase `service_role` keys or payment webhook secrets in the APK or Git.
- Do not assign OCR, screen translation, subtitle processing, TTS or voice cloning to a paid tier until the actual UI entry points and product policy have been verified.
- Keep the original OCR, translation, subtitle and TTS implementations intact while adding entitlement checks at their verified entry points.

## Verified recovered components

| Area | Recovered evidence |
|---|---|
| App entry | `com/tieuhongtuyen/vtranslate/MainActivity.java` |
| OCR | `core/ocr/OcrEngine.java`, `PaddleOcrEngine.java`, OCR models/utilities |
| Screen overlay | `overlay/BubbleService.java`, `overlay/CapturePermissionActivity.java` |
| Subtitles | `core/subtitle/SubtitleForegroundService.java` |
| Translation engines | Enum includes Gemini API/Web, DeepSeek Web, Gemma offline, Groq, ML Kit, OCR-only and Marian MT |
| Vietnamese TTS | `core/tts/vieneu/` model, tokenizer, phonemizer and voice classes |
| Voice cloning | `core/tts/vieneu/clone/VieNeuVoiceCloner.java` |
| Legacy license | LicenseManager class `d9/k` and MainActivity metadata/state |

These are code-level findings, not a claim that every component has already been reconnected to a working UI or build.

## Restoration sequence

1. Inventory the APK's build metadata, manifest, dependency hints, native libraries and resource configuration.
2. Reconstruct Gradle settings, module structure, SDK levels, plugin versions and dependency declarations.
3. Reconnect recovered source/resources incrementally; isolate decompiler-generated code that cannot compile as-is.
4. Build a debug APK before changing licensing or feature behavior.
5. Smoke-test launch, existing member ID, OCR, overlay translation, subtitle service and TTS.
6. Add the server-backed entitlement checker as an additive layer; retain all legacy safeguards.
7. Add tier-specific UI descriptions, promo redemption and payment only after the feature matrix is confirmed.
8. Configure release signing through protected GitHub secrets and verify update compatibility.

## Recovery scripts (Termux)

The original recovery scripts remain available:

- `recovery/recover-part1-jadx.sh`
- `recovery/recover-part2-apktool.sh`

The original APK is not committed to Git. See `recovery/APK_INVENTORY.md` for the recorded input inventory and `docs/PRO_INTEGRATION.md` for the entitlement/backend plan.

## Build status

There is currently no verified root `settings.gradle`, root `build.gradle`, `gradle.properties`, `app/build.gradle` or Android workflow in this commit. The next engineering task is therefore Gradle project reconstruction, not a speculative CI workflow that assumes a missing project layout.
