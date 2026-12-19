#!/usr/bin/env bash
set -euo pipefail
APK="$RUNNER_TEMP/contra-unsigned.apk"
DEX="$RUNNER_TEMP/classes3.dex"
test -s "$APK"
test -s "$DEX"

# The recovered app already contains smali_classes2, so Apktool creates classes2.dex.
# Add the separately compiled entitlement code as the next free DEX file.
if zipinfo -1 "$APK" | grep -Fxq "classes3.dex"; then
  echo "classes3.dex already exists; refusing to create a duplicate ZIP entry"
  exit 1
fi
(cd "$RUNNER_TEMP" && zip -q "$APK" classes3.dex)
test "$(zipinfo -1 "$APK" | grep -Fc "classes3.dex")" -eq 1
test "$(zipinfo -1 "$APK" | grep -Fc "classes2.dex")" -eq 1
