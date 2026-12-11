# ConTra — build reconstruction audit

Audit ref: `98f8db89457db771c3217e95db365fe33a119095` (recovery source baseline).

## Verified APK metadata

| Item | Evidence | Value |
|---|---|---|
| Android package | `recovered/vTranslate/resources/AndroidManifest.xml` | `com.tieuhongtuyen.vtranslate` |
| App label | `res/values/strings.xml` | `ConTra` |
| Launch activity | Manifest | `com.tieuhongtuyen.vtranslate.MainActivity` |
| Application class | Manifest | `com.tieuhongtuyen.vtranslate.vTranslateApp` |
| Minimum Android | `apktool.yml` | API 26 / Android 8.0 |
| Target Android | `apktool.yml` | API 34 |
| Original version | `apktool.yml` | versionCode 75, versionName 8.0 |
| Compile SDK | Manifest | 34 |
| Recorded Android Gradle Plugin | `java/resources/META-INF/com/android/build/gradle/app-metadata.properties` | 8.13.2 |

## Native library inventory

The recovered APK contains native libraries under `recovered/vTranslate/resources/lib/arm64-v8a/`, including FFmpeg, llama/ggml, ONNX Runtime, OpenCV, PaddleOCR, Sherpa-ONNX, and translation/OCR JNI libraries.

The audited tree contains this `arm64-v8a` native-library directory. Do not claim other ABIs are supported until they are found and verified. Any Gradle reconstruction must preserve these binaries and their expected load paths; removing them would break native features.

## Build-project status

The repository root currently contains only `.gitignore`, `README.md`, `docs/`, `recovered/`, and `recovery/`. The audited tree has no root-level Gradle settings/build files, wrapper, version catalog, or Android build workflow. The recovered Java tree is JADX output, not proof of a compilable Android Studio project.

The recovered resource tree includes the decoded manifest/resources and native libraries. A complete Gradle project still needs a deliberate reconstruction of dependencies, source sets, assets, JNI libraries, generated resources, and Firebase configuration. Do not create a speculative build file and describe it as build-ready.

## Critical release integrity constraint

`MainActivity.onCreate` computes the installed APK signing certificate SHA-256 and compares its Base64 value against a hard-coded expected value before rendering the Compose UI. The original expected digest observed in the recovered source is:

```
vrb5ZrwQ5d8pGl5fVmRMoIit4n6PV3Z6IYO7unJwzpQ=
```

A newly generated signing key will produce a different certificate digest. Therefore, a build signed with a new key is expected to fail this integrity gate unless the original signing key is recovered or a separately designed, explicit test-build trust configuration is implemented and reviewed. Do not silently remove the integrity check, weaken release validation, or put a signing bypass/backdoor into production builds.

A new signing key also cannot update an existing installation signed by a different key. Treat test installation and production upgrade continuity as separate acceptance checks.

## Required reconstruction sequence

1. Inventory all recovered source, assets, resource directories, native libraries, and Firebase identifiers/configuration.
2. Identify exact dependency versions from APK metadata, embedded library manifests, and imports; distinguish confirmed dependencies from guesses.
3. Reconstruct a minimal Gradle project using the recorded AGP 8.13.2 only after the dependency/source-set inventory is sufficient.
4. Build a debug artifact first; do not claim success until GitHub Actions reports a successful build and the artifact is install-tested.
5. Resolve the signing-integrity strategy explicitly before attempting a release build.
6. Preserve the legacy member ID, secure license cache/HMAC, device tracking, anti-clock-rollback behavior, Firebase license flow, OCR, translation, subtitles, and TTS during initial build recovery.
7. Only after a working baseline exists, implement the backend entitlement integration and feature-level policy from `PRO_INTEGRATION.md`. Do not assign individual features to paid tiers without a verified feature map and confirmed product policy.

## Current conclusion

The recovered APK gives reliable packaging metadata and a substantial native-library inventory, but the repository is not yet a complete Gradle project. The immediate blockers are source/dependency reconstruction and the original signing-certificate integrity gate—not merely the absence of a keystore file.


## Firebase configuration evidence

The decoded resource strings contain the legacy Firebase project identifiers (project ID `vtranslate-ffe59`, storage bucket `vtranslate-ffe59.firebasestorage.app`, and matching sender/app identifiers). The tree does not contain a `google-services.json` file. This is evidence of the old APK's Firebase project, not proof that the old backend is still available or that a replacement project is configured.

Do not paste the decoded API key into new source files or treat it as a server secret. Before rebuilding, decide whether to restore the legacy Firebase project configuration or migrate the relevant services; preserve the old license path until the migration is proven. Any Supabase service-role key and SePay webhook secret must remain server-side.


## Smali rebuild path (preferred first test)

The repository contains two Apktool dex source roots: `smali/` and `smali_classes2/`, totaling 13,426 Smali files. The recovered directory also contains `AndroidManifest.xml`, `apktool.yml`, `assets/`, `lib/arm64-v8a/`, and decoded `res/`. This is a much closer rebuild input than the JADX Java tree.

A manual GitHub Actions workflow was added at `.github/workflows/contra-test-apk.yml`. It is intentionally `workflow_dispatch` only and:

1. Downloads Apktool 3.0.3 and verifies its published SHA-256.
2. Creates a disposable test signing key inside the runner.
3. Calculates that test certificate's SHA-256/Base64 fingerprint and changes the integrity pin only in the runner's checkout (not in Git).
4. Rebuilds the decoded tree with Apktool, aligns and signs the APK, then verifies the APK signature.
5. Uploads a temporary test artifact with seven-day retention.

This is a **test-only** path. Its signing key is regenerated on every run, so APKs from separate runs cannot update each other; uninstall the prior test build before installing a later one. It is not a production signing solution. Production releases require a persistent, securely stored signing key and a separately reviewed migration/upgrade plan. The original source pin remains unchanged in Git.

The workflow has been committed but has not yet been executed. A successful CI run, signature verification, installation, and on-device smoke test are still required before calling the rebuild successful.
