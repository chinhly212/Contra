# Contra — Android APK recovery

This repository is the destination for reconstructing the Android project from the supplied `(Mới) vTranslate_sign.apk`.

## Recovery status

- [x] Inspect APK ZIP structure and identify DEX, resources, assets, and native libraries.
- [x] Record the embedded Android Gradle Plugin version and build revision.
- [x] Commit a Termux recovery script using pinned JADX/APKTool versions and SHA-256 verification.
- [ ] Run decompilation against the supplied APK and commit the recovered output.
- [ ] Reconstruct Gradle project configuration and source layout from the recovered output.
- [ ] Build and test a new APK.

**Current state:** the APK has been inventoried, but its DEX bytecode and Android resources have not yet been decoded by JADX/APKTool. The repository is not yet a restored/buildable Android source project.

An APK contains compiled bytecode, not the original source tree. Decompilation can reconstruct readable Java and decoded resources, but may not recover original Kotlin files, names, comments, or all source-level structures.

See [recovery/APK_INVENTORY.md](recovery/APK_INVENTORY.md) for the verified APK inventory.

## Run recovery on Android (Termux)

1. Put `vTranslate_sign.apk` in the phone's Download folder.
2. In Termux, run:

```bash
pkg install openjdk-17 curl unzip coreutils git
termux-setup-storage
git clone https://github.com/chinhly212/Contra.git
cd Contra
bash recovery/termux-recover.sh "/sdcard/Download/vTranslate_sign.apk"
```

The script downloads JADX 1.5.7 (~75 MB) and APKTool 3.0.3 (~15 MB), verifies their SHA-256 hashes, decompiles the DEX bytecode, decodes the manifest/resources/assets, and writes the results under `recovered/vTranslate/`. It then creates a Git commit and pushes the recovered files to the current Contra branch.

Keep sufficient free storage for the 180 MB APK, tools, and extracted output. The APK itself is not committed to Git. If the push fails, the script leaves the recovery commit locally and prints the command to retry.

## Recovery output

- `recovered/vTranslate/java/`: JADX reconstructed Java output.
- `recovered/vTranslate/resources/`: APKTool decoded manifest, resources, assets, and smali.
- `recovered/vTranslate/recovery-input.txt`: input APK SHA-256 and output counts.

The decompiler output must still be inspected for errors. This procedure does not automatically recreate the original Gradle project or guarantee that a rebuilt APK will compile.
