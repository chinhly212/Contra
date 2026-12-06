# Contra — Android APK recovery

This repository is the destination for reconstructing the Android project from the supplied `(Mới) vTranslate_sign.apk`.

## Recovery status

- [x] Inspect APK ZIP structure and identify DEX, resources, assets, and native libraries.
- [x] Record the embedded Android Gradle Plugin version and build revision.
- [ ] Decode AndroidManifest.xml and resources.arsc (Termux helper committed; not yet run on the APK).
- [ ] Decompile classes.dex and classes2.dex into readable Java/Kotlin (Termux helper committed; not yet run on the APK).
- [ ] Reconstruct Gradle project configuration and source layout.
- [ ] Restore assets and native libraries with their required licenses/notices.
- [ ] Build and test a new APK.

**Important:** This is not yet a restored/buildable Android source project. APKs contain compiled bytecode, not the original source tree. Decompilation can produce approximate source and may not recover original names, comments, or all Kotlin constructs.

See [recovery/APK_INVENTORY.md](recovery/APK_INVENTORY.md) for the verified APK inventory.

## Run the recovery tools on Android (Termux)

The helper script is at [recovery/termux-recover.sh](recovery/termux-recover.sh). From a Termux clone of this repository:

```bash
pkg install openjdk-17 curl unzip coreutils git
termux-setup-storage
git clone https://github.com/chinhly212/Contra.git
cd Contra
bash recovery/termux-recover.sh "/sdcard/Download/vTranslate_sign.apk"
```

It downloads JADX 1.5.7 (~75 MB) and APKTool 3.0.3 (~15 MB), then writes decompiled output under `recovered/vTranslate/`. Keep enough free storage for the APK, tools, and extracted output. The script has not yet been executed against the uploaded APK; successful completion is not claimed.
