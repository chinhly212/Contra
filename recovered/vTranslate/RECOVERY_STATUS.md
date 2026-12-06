# vTranslate APK recovery output

- java/: JADX reconstructed Java from DEX bytecode.
- resources/: APKTool decoded manifest, resources, assets and smali.
- jadx-report.txt / apktool-report.txt: stage reports.

APK bytecode does not preserve the original Kotlin/Java source tree, comments,
or all original names. This output is reconstructed and is not guaranteed to
be a directly buildable Android Studio project.
