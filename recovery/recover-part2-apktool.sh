#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APK="${1:-}"
TOOLS="$ROOT/.recovery-tools"
OUT="$ROOT/recovered/vTranslate"
mkdir -p "$TOOLS" "$OUT/.stages"
stage_is_current() {
  local stage="$1" marker="$OUT/.stages/$stage.done" recorded
  [[ -f "$marker" ]] || return 1
  recorded="$(cat "$marker")"
  if [[ -z "$recorded" ]]; then
    echo "Legacy $stage marker has no APK fingerprint; rerunning this stage safely."
    rm -f "$marker"
    return 1
  fi
  if [[ "$recorded" != "$APK_SHA256" ]]; then
    echo "ERROR: $stage output belongs to a different APK."
    echo "Current APK SHA-256: $APK_SHA256"
    echo "Recorded APK SHA-256: $recorded"
    echo "Use a clean recovery checkout/output directory for another APK."
    exit 8
  fi
  return 0
}
if [[ -z "$APK" || ! -f "$APK" ]]; then
  echo "Usage: bash recovery/recover-part2-apktool.sh /path/to/vTranslate_sign.apk"
  exit 2
fi
APK_SHA256="$(sha256sum "$APK" | awk '{print $1}')"
for cmd in java curl unzip sha256sum awk find git; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "Missing $cmd. Install with: pkg install openjdk-21 curl unzip coreutils git -y"; exit 3; }
done

VERSION="3.0.3"
JAR="$TOOLS/apktool_$VERSION.jar"
EXPECTED="dbf930b076c6b9be08d57c449cacefc3bdd6b71ebd59b3066fc0e1f5b14f9423"
if [[ ! -s "$JAR" ]]; then
  echo "Downloading APKTool (~15 MB). This download is kept for later runs."
  curl -fL --retry 5 --retry-delay 3 --continue-at - "https://github.com/iBotPeaches/Apktool/releases/download/v$VERSION/apktool_$VERSION.jar" -o "$JAR"
fi
ACTUAL="$(sha256sum "$JAR" | awk '{print $1}')"
if [[ "$ACTUAL" != "$EXPECTED" ]]; then echo "APKTool checksum mismatch; remove $JAR and retry."; exit 5; fi
if stage_is_current apktool; then
  echo "APKTool already marked complete. Nothing to do."
  exit 0
fi
mkdir -p "$OUT/resources"
echo "PART 2/2: decoding manifest, resources, assets and smali."
echo "This runs separately from JADX to reduce peak load."
java -Xmx768m -jar "$JAR" d -f "$APK" -o "$OUT/resources"
printf '%s\n' "$APK_SHA256" > "$OUT/.stages/apktool.done"
{
  echo "APK: $(basename "$APK")"
  echo "APK SHA256: $(sha256sum "$APK" | awk '{print $1}')"
  echo "APKTool version: $VERSION"
  echo "Decoded files: $(find "$OUT/resources" -type f | wc -l)"
} > "$OUT/apktool-report.txt"
cat > "$OUT/RECOVERY_STATUS.md" <<'STATUS'
# vTranslate APK recovery output

- java/: JADX reconstructed Java from DEX bytecode.
- resources/: APKTool decoded manifest, resources, assets and smali.
- jadx-report.txt / apktool-report.txt: stage reports.

APK bytecode does not preserve the original Kotlin/Java source tree, comments,
or all original names. This output is reconstructed and is not guaranteed to
be a directly buildable Android Studio project.
STATUS
echo "PART 2/2 COMPLETE. Decoded resources: $OUT/resources"
echo "Both stages complete. Review the output before attempting any rebuild."
