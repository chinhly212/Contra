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

## Run recovery in two separate stages (Termux)

Put `vTranslate_sign.apk` in Download. Install the tools and clone the repository:

```bash
pkg update
pkg install openjdk-21 curl unzip coreutils git -y
termux-setup-storage
git clone https://github.com/chinhly212/Contra.git
cd Contra
```

**Stage 1 — decompile DEX to reconstructed Java (JADX):**

```bash
bash recovery/recover-part1-jadx.sh "$HOME/storage/downloads/vTranslate_sign.apk"
```

**Stage 2 — decode manifest, resources, assets and smali (APKTool):**

```bash
bash recovery/recover-part2-apktool.sh "$HOME/storage/downloads/vTranslate_sign.apk"
```

Run Stage 2 only after Stage 1 completes. The tools are downloaded once and kept in `.recovery-tools/`. Each stage has a completion marker and does not intentionally erase existing partial output. JADX is limited to two worker threads and a 768 MB Java heap to reduce peak resource use. If Android kills Termux during an active stage, that stage may need to be rerun; completed stages are skipped.

After both stages complete, publish the recovered output to GitHub:

```bash
git add recovered/vTranslate
git commit -m "Add recovered vTranslate APK sources and resources"
git push origin main
```

Keep sufficient free storage for the 180 MB APK, tools, and extracted output. The APK itself is not committed to Git. If the push fails, the script leaves the recovery commit locally and prints the command to retry.

## Recovery output

- `recovered/vTranslate/java/`: JADX reconstructed Java output.
- `recovered/vTranslate/resources/`: APKTool decoded manifest, resources, assets, and smali.
- `recovered/vTranslate/recovery-input.txt`: input APK SHA-256 and output counts.

The decompiler output must still be inspected for errors. This procedure does not automatically recreate the original Gradle project or guarantee that a rebuilt APK will compile.
