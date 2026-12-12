#!/usr/bin/env bash
set -euo pipefail
APK="$RUNNER_TEMP/contra-unsigned.apk"
DEX="$RUNNER_TEMP/classes2.dex"
test -s "$APK"
test -s "$DEX"
(cd "$RUNNER_TEMP" && zip -q "$APK" classes2.dex)
zipinfo -1 "$APK" | grep -Fx "classes2.dex"
