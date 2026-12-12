#!/usr/bin/env bash
set -euo pipefail
sdkmanager "platforms;android-35" "build-tools;35.0.0"
ANDROID_JAR="$ANDROID_HOME/platforms/android-35/android.jar"
BT="$ANDROID_HOME/build-tools/35.0.0"
mkdir -p "$RUNNER_TEMP/pro-classes" "$RUNNER_TEMP/pro-dex"
javac -source 8 -target 8 -bootclasspath "$ANDROID_JAR" \
  -d "$RUNNER_TEMP/pro-classes" \
  android-integration/src/com/tieuhongtuyen/vtranslate/pro/ContraProManager.java \
  android-integration/src/com/tieuhongtuyen/vtranslate/pro/ContraAccessActivity.java
"$BT/d8" --min-api 26 --lib "$ANDROID_JAR" \
  --output "$RUNNER_TEMP/pro-dex" \
  $(find "$RUNNER_TEMP/pro-classes" -name "*.class" -print)
test -s "$RUNNER_TEMP/pro-dex/classes.dex"
mv "$RUNNER_TEMP/pro-dex/classes.dex" "$RUNNER_TEMP/classes2.dex"
