#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# Reconstruct readable Java + decoded Android resources from the supplied APK.
# Run from a clone of chinhly212/Contra:
#   pkg install openjdk-17 curl unzip coreutils
#   termux-setup-storage
#   bash recovery/termux-recover.sh "/sdcard/Download/vTranslate_sign.apk"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APK="${1:-}"
TOOLS="$ROOT/.recovery-tools"
OUT="$ROOT/recovered/vTranslate"
JADX_VERSION="1.5.7"
APKTOOL_VERSION="3.0.3"
JADX_ZIP="$TOOLS/jadx-$JADX_VERSION.zip"
APKTOOL_JAR="$TOOLS/apktool_$APKTOOL_VERSION.jar"

if [[ -z "$APK" || ! -f "$APK" ]]; then
  echo "Usage: bash recovery/termux-recover.sh /path/to/vTranslate_sign.apk"
  echo "APK path not found. On Android, try /sdcard/Download/<filename>.apk"
  exit 2
fi

for cmd in java curl unzip find sha256sum; do
  command -v "$cmd" >/dev/null 2>&1 || {
    echo "Missing command: $cmd"
    echo "Install requirements: pkg install openjdk-17 curl unzip coreutils"
    exit 3
  }
done

mkdir -p "$TOOLS" "$OUT"

if [[ ! -s "$JADX_ZIP" ]]; then
  echo "Downloading JADX $JADX_VERSION (about 75 MB; kept for future runs)..."
  curl -fL --retry 3 --continue-at - \
    "https://github.com/skylot/jadx/releases/download/v$JADX_VERSION/jadx-$JADX_VERSION.zip" \
    -o "$JADX_ZIP"
fi

if [[ ! -s "$APKTOOL_JAR" ]]; then
  echo "Downloading APKTool $APKTOOL_VERSION (about 15 MB; kept for future runs)..."
  curl -fL --retry 3 --continue-at - \
    "https://github.com/iBotPeaches/Apktool/releases/download/v$APKTOOL_VERSION/apktool_$APKTOOL_VERSION.jar" \
    -o "$APKTOOL_JAR"
fi

JADX_HOME="$TOOLS/jadx"
if [[ ! -d "$JADX_HOME" ]]; then
  mkdir -p "$JADX_HOME"
  unzip -oq "$JADX_ZIP" -d "$JADX_HOME"
fi
JADX_BIN="$(find "$JADX_HOME" -type f -path '*/bin/jadx' -print -quit)"
if [[ -z "$JADX_BIN" ]]; then
  echo "Could not locate JADX launcher after extracting $JADX_ZIP"
  echo "Extracted files are retained in $JADX_HOME"
  exit 4
fi
chmod +x "$JADX_BIN" || true

echo "[1/3] Decompiling APK bytecode (this can take several minutes)..."
"$JADX_BIN" --show-bad-code --deobf -d "$OUT/java" "$APK"

echo "[2/3] Decoding manifest and Android resources..."
java -jar "$APKTOOL_JAR" d -f "$APK" -o "$OUT/resources"

echo "[3/3] Recording input identity..."
{
  printf 'APK: %s\n' "$APK"
  printf 'SHA256: '
  sha256sum "$APK" | awk '{print $1}'
  printf 'Recovered at: '
  date -Iseconds
} > "$OUT/recovery-input.txt"

echo
echo "Decompilation output:"
echo "  $OUT/java"
echo "  $OUT/resources"
echo
echo "IMPORTANT: JADX output is reconstructed Java, not the original Kotlin source."
echo "This step does not yet create a buildable Android Studio/Gradle project."
echo "Keep the original APK and inspect compiler/decompiler warnings before rebuilding."
