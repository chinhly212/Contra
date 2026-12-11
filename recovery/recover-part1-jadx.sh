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
  echo "Usage: bash recovery/recover-part1-jadx.sh /path/to/vTranslate_sign.apk"
  exit 2
fi
APK_SHA256="$(sha256sum "$APK" | awk '{print $1}')"
for cmd in java curl unzip sha256sum awk find git; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "Missing $cmd. Install with: pkg install openjdk-21 curl unzip coreutils git -y"; exit 3; }
done

VERSION="1.5.7"
ZIP="$TOOLS/jadx-$VERSION.zip"
EXPECTED="1755e4242ade71a077438723689f404079592ec7764a3a0572f98fef94ebcbf3"
if [[ ! -s "$ZIP" ]]; then
  echo "Downloading JADX (~75 MB). This download is kept for later runs."
  curl -fL --retry 5 --retry-delay 3 --continue-at - "https://github.com/skylot/jadx/releases/download/v$VERSION/jadx-$VERSION.zip" -o "$ZIP"
fi
ACTUAL="$(sha256sum "$ZIP" | awk '{print $1}')"
if [[ "$ACTUAL" != "$EXPECTED" ]]; then echo "JADX checksum mismatch; remove $ZIP and retry."; exit 5; fi
JADX_HOME="$TOOLS/jadx"
if [[ ! -x "$JADX_HOME/bin/jadx" ]]; then
  mkdir -p "$JADX_HOME"
  unzip -oq "$ZIP" -d "$JADX_HOME"
  chmod +x "$JADX_HOME/bin/jadx"
fi
if stage_is_current jadx; then
  echo "JADX already marked complete. Nothing to do."
  exit 0
fi
mkdir -p "$OUT/java"
echo "PART 1/2: decompiling DEX with JADX. Keep Termux in foreground."
echo "Partial output is retained if the process is interrupted."
export JAVA_OPTS="${JAVA_OPTS:--Xmx768m}"
"$JADX_HOME/bin/jadx" --show-bad-code --deobf --threads-count 2 -d "$OUT/java" "$APK"
printf '%s\n' "$APK_SHA256" > "$OUT/.stages/jadx.done"
{
  echo "APK: $(basename "$APK")"
  echo "APK SHA256: $(sha256sum "$APK" | awk '{print $1}')"
  echo "JADX version: $VERSION"
  echo "Java files: $(find "$OUT/java" -type f -name '*.java' | wc -l)"
} > "$OUT/jadx-report.txt"
echo "PART 1/2 COMPLETE. Java output: $OUT/java"
echo "Next run: bash recovery/recover-part2-apktool.sh \"$APK\""
