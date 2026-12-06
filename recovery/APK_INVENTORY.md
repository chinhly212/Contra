# APK inventory — vTranslate_sign.apk

## Input

- File: `(Mới) vTranslate_sign.apk`
- Size: approximately 180 MiB (188,743,680 bytes as displayed by the runtime)
- ZIP entries: 1,432
- DEX files: `classes.dex` (10,462,628 bytes), `classes2.dex` (2,423,204 bytes)
- Android Gradle Plugin recorded in APK metadata: `8.13.2`
- Embedded build revision: `327d5eb1220f8de8102e647096df2e7ea5df9475`

## Application identity recovered from DEX strings

- App package namespace observed in DEX descriptors: `com.tieuhongtuyen.vtranslate`
- Main activity descriptor: `com.tieuhongtuyen.vtranslate.MainActivity`
- Application class descriptor: `com.tieuhongtuyen.vtranslate.vTranslateApp`
- Other app-owned class families include `core.ocr`, `core.subtitle`, `core.tts.vieneu`, `core.tts.vieneu.clone`, `data.db`, `data.network`, and `overlay`.
- Confirmed app-owned class examples: `PaddleOcrEngine`, `MlKitOcrEngineImpl`, `SubtitleForegroundService`, `VieNeuModelManager`, `VieNeuPhonemizer`, `VieNeuTokenizer`, `VieNeuTtsEngine`, `VieNeuVoiceCloner`, `AppDatabase`, `GeminiWebClient`, `BubbleService`, and `CapturePermissionActivity`.
- The DEX contains the model URL `https://huggingface.co/datasets/hongtuyen/vTranslate/resolve/main/kokoro.onnx`.
- APK build metadata contains revision `327d5eb1220f8de8102e647096df2e7ea5df9475`; the source repository corresponding to this revision has not yet been identified.

## Verified archive structure

- `res/`: 755 entries
- `assets/`: 479 entries, approximately 57.6 MB uncompressed
- `lib/arm64-v8a/`: 32 native libraries
- `classes.dex`, `classes2.dex`: compiled Dalvik bytecode
- `resources.arsc`, `AndroidManifest.xml`: compiled Android resources and manifest

## Asset families observed

- PaddleOCR model files: PP-OCRv5 mobile detection and recognition models
- ML Kit OCR model data
- Kokoro voice/model data and speaker arrays
- Piper / eSpeak NG voice data
- Vietnamese G2P data: `vieneu_vi_g2p.json`
- Vietnamese tokenizer: `vieneu_tokenizer.json`
- OCR character maps: `paddleocr_keys.txt`, `ppocrv5_keys.txt`
- Fonts under `assets/fonts/`

## Native libraries observed

Examples include `libffmpegkit.so`, FFmpeg codec/filter/format/util libraries, `libpaddleocrncnn.so`, `libonnxruntime.so`, `libopencv_java4.so`, `libsherpa-onnx-jni.so`, `libllama.so`, and `libtranslate_jni.so`.

## Dependencies / framework evidence

The APK includes AndroidX Compose and Material 3 metadata, Navigation Compose, Hilt, Kotlin coroutines, Firebase components, ML Kit components, and FFmpegKit-related native components. This is evidence of packaged dependencies, not proof that every library is directly used by the app's own feature code.

## What remains

The two DEX files still need a DEX decompiler (for example JADX) and the compiled resources need an Android resource decoder (for example APKTool). Neither tool is installed in the current execution environment, and outbound package downloads are unavailable here. Therefore no Java/Kotlin source has yet been reconstructed, and no buildable Gradle project has been created.

Do not treat this inventory as recovered source code. The next stage is decompilation and manifest/resource decoding, followed by manual reconstruction and an Android build/test pass.
