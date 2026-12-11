#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# Decode the supplied APK and place recovered output inside this Contra clone.
# Run: pkg install openjdk-21 curl unzip coreutils git
# Then: termux-setup-storage
# Then: bash recovery/termux-recover.sh "/sdcard/Download/vTranslate_sign.apk"
# The APK itself is not copied into Git.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APK="${1:-}"
TOOLS="$ROOT/.recovery-tools"
OUT="$ROOT/recovered/vTranslate"
JADX_VERSION="1.5.7"
APKTOOL_VERSION="3.0.3"
JADX_ZIP="$TOOLS/jadx-$JADX_VERSION.zip"
APKTOOL_JAR="$TOOLS/apktool_$APKTOOL_VERSION.jar"
JADX_SHA256="1755e4242ade71a077438723689f404079592ec7764a3a0572f98fef94ebcbf3"
APKTOOL_SHA256="dbf930b076c6b9be08d57c449cacefc3bdd6b71ebd59b3066fc0e1f5b14f9423"

if [[ -z "$APK" || ! -f "$APK" ]]; then
  echo "Usage: bash recovery/termux-recover.sh /path/to/vTranslate_sign.apk"
  echo "APK path not found. On Android, try /sdcard/Download/<filename>.apk"
  exit 2
fi

for cmd in java curl unzip find sha256sum awk date git; do
  command -v "$cmd" >/dev/null 2>&1 || {
    echo "Missing command: $cmd"
    echo "Install requirements: pkg install openjdk-17 curl unzip coreutils git"
    exit 3
  }
done

if ! git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "Contra repository clone not found at: $ROOT"
  exit 3
fi

mkdir -p "$TOOLS" "$OUT" "$OUT/.stages"
APK_SHA256="$(sha256sum "$APK" | awk '{print $1}')"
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

verify_file() {
  local file="$1" expected="$2" label="$3" actual
  actual="$(sha256sum "$file" | awk '{print $1}')"
  if [[ "$actual" != "$expected" ]]; then
    echo "ERROR: $label checksum mismatch."
    echo "Expected: $expected"
    echo "Actual:   $actual"
    rm -f "$file"
    exit 5
  fi
  echo "Verified $label SHA-256."
}

if [[ ! -s "$JADX_ZIP" ]]; then
  echo "Downloading JADX $JADX_VERSION (about 75 MB; kept for future runs)..."
  curl -fL --retry 3 --retry-delay 2 --continue-at - \
    "https://github.com/skylot/jadx/releases/download/v$JADX_VERSION/jadx-$JADX_VERSION.zip" \
    -o "$JADX_ZIP"
fi
verify_file "$JADX_ZIP" "$JADX_SHA256" "JADX"

if [[ ! -s "$APKTOOL_JAR" ]]; then
  echo "Downloading APKTool $APKTOOL_VERSION (about 15 MB; kept for future runs)..."
  curl -fL --retry 3 --retry-delay 2 --continue-at - \
    "https://github.com/iBotPeaches/Apktool/releases/download/v$APKTOOL_VERSION/apktool_$APKTOOL_VERSION.jar" \
    -o "$APKTOOL_JAR"
fi
verify_file "$APKTOOL_JAR" "$APKTOOL_SHA256" "APKTool"

JADX_HOME="$TOOLS/jadx"
if [[ ! -x "$JADX_HOME/bin/jadx" ]]; then
  rm -rf "$JADX_HOME"
  mkdir -p "$JADX_HOME"
  unzip -oq "$JADX_ZIP" -d "$JADX_HOME"
fi
JADX_BIN="$JADX_HOME/bin/jadx"
if [[ ! -f "$JADX_BIN" ]]; then
  echo "Could not locate JADX launcher at $JADX_BIN"
  exit 4
fi
chmod +x "$JADX_BIN"

if ! stage_is_current jadx; then
  echo "[1/4] Decompiling APK bytecode (existing partial output will be kept)..."
  mkdir -p "$OUT/java"
  "$JADX_BIN" --show-bad-code --deobf -d "$OUT/java" "$APK"
  printf '%s\n' "$APK_SHA256" > "$OUT/.stages/jadx.done"
else
  echo "[1/4] JADX already completed; skipping."
fi

if ! stage_is_current apktool; then
  echo "[2/4] Decoding manifest, resources, and assets (existing partial output will be kept)..."
  mkdir -p "$OUT/resources"
  java -jar "$APKTOOL_JAR" d -f "$APK" -o "$OUT/resources"
  printf '%s\n' "$APK_SHA256" > "$OUT/.stages/apktool.done"
else
  echo "[2/4] APKTool already completed; skipping."
fi

echo "[3/4] Recording APK identity and output inventory..."
{
  printf 'APK filename: %s\n' "$(basename "$APK")"
  printf 'APK SHA256: '
  printf '%s\n' "$APK_SHA256"
  printf 'Recovered at: '
  date -Iseconds
  printf '\nJADX version: %s\nAPKTool version: %s\n' "$JADX_VERSION" "$APKTOOL_VERSION"
  printf '\nRecovered Java files: '
  find "$OUT/java" -type f -name '*.java' | wc -l
  printf 'Decoded resource/assets files: '
  find "$OUT/resources" -type f | wc -l
} > "$OUT/recovery-input.txt"

cat > "$OUT/RECOVERY_STATUS.md" <<'STATUS'
# APK recovery output

This directory contains JADX reconstructed Java output and APKTool decoded
Android resources/assets from the supplied APK.

- java/: decompiled Java reconstruction from DEX bytecode.
- resources/: decoded manifest, resources, assets, and smali output.
- recovery-input.txt: source APK hash and output counts.

Important: the APK does not contain the original Kotlin/Java source tree.
Names, comments, and some source-level structure may be lost or reconstructed.
This output is not automatically a complete, buildable Gradle project.
Review JADX warnings and verify native libraries/model assets before attempting
a rebuild.
STATUS

echo "[4/4] Committing recovered output to Contra..."
git -C "$ROOT" add recovered/vTranslate
if git -C "$ROOT" diff --cached --quiet; then
  echo "No new recovered files to commit."
else
  git -C "$ROOT" -c user.name="Contra APK Recovery" \
    -c user.email="actions@users.noreply.github.com" \
    commit -m "Recover vTranslate APK source and resources"
fi

BRANCH="$(git -C "$ROOT" branch --show-current)"
if [[ -z "$BRANCH" ]]; then
  echo "Detached HEAD: recovery is committed locally, but cannot push automatically."
  exit 6
fi
if git -C "$ROOT" push origin "$BRANCH"; then
  echo "SUCCESS: recovered output committed and pushed to Contra/$BRANCH."
else
  echo "Recovery finished and committed locally, but push failed."
  echo "Check GitHub authentication/network, then run: git -C \"$ROOT\" push origin \"$BRANCH\""
  exit 7
fi

echo "Recovered output: $OUT"
echo "Review the decompiler logs for any classes that could not be reconstructed."
