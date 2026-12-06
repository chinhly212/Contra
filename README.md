# Contra — Android APK recovery

This repository is the destination for reconstructing the Android project from the supplied `(Mới) vTranslate_sign.apk`.

## Recovery status

- [x] Inspect APK ZIP structure and identify DEX, resources, assets, and native libraries.
- [x] Record the embedded Android Gradle Plugin version and build revision.
- [ ] Decode AndroidManifest.xml and resources.arsc.
- [ ] Decompile classes.dex and classes2.dex into readable Java/Kotlin.
- [ ] Reconstruct Gradle project configuration and source layout.
- [ ] Restore assets and native libraries with their required licenses/notices.
- [ ] Build and test a new APK.

**Important:** This is not yet a restored/buildable Android source project. APKs contain compiled bytecode, not the original source tree. Decompilation can produce approximate source and may not recover original names, comments, or all Kotlin constructs.

See [recovery/APK_INVENTORY.md](recovery/APK_INVENTORY.md) for the verified APK inventory.
