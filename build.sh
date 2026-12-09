#!/usr/bin/env bash
# Builds and signs the WorkLife Calendar APK with the Android SDK build tools (no Gradle).
#
# Needs: a JDK 17, Android SDK build-tools (aapt2, d8, zipalign, apksigner) and platform android-33.
#
#   ANDROID_HOME=$HOME/Android/Sdk bash build.sh
#
# Signing: Android only accepts an update if it is signed with the SAME key as the
# installed app. Pass your own keystore and its password through the environment:
#
#   KEYSTORE=worklife.keystore KS_ALIAS=worklife KS_PASS=... bash build.sh
#
# The keystore is never part of this repo. If it is lost, a new build cannot update
# the installed app and the user has to uninstall first, which deletes the saved data.
set -euo pipefail
cd "$(dirname "$0")"

SDK="${ANDROID_HOME:-$HOME/Android/Sdk}"
BUILD_TOOLS="${BUILD_TOOLS:-$(ls -d "$SDK"/build-tools/* 2>/dev/null | sort -V | tail -1)}"
PLATFORM_JAR="${PLATFORM_JAR:-$(ls -d "$SDK"/platforms/android-*/android.jar 2>/dev/null | sort -V | tail -1)}"
KEYSTORE="${KEYSTORE:-worklife.keystore}"
KS_ALIAS="${KS_ALIAS:-worklife}"
: "${KS_PASS:=}"

[ -n "$BUILD_TOOLS" ] || { echo "build-tools not found; set BUILD_TOOLS"; exit 1; }
[ -n "$PLATFORM_JAR" ] || { echo "android.jar not found; set PLATFORM_JAR"; exit 1; }

OUT=out
rm -rf "$OUT"
mkdir -p "$OUT/gen" "$OUT/cls" "$OUT/dex" "$OUT/res/values" "$OUT/res/drawable" "$OUT/assets"

cp res/values/styles.xml  "$OUT/res/values/styles.xml"
cp res/drawable/ic_launcher.xml "$OUT/res/drawable/ic_launcher.xml"
cp assets/index.html "$OUT/assets/index.html"

echo "== resources"
"$BUILD_TOOLS/aapt2" compile --dir "$OUT/res" -o "$OUT/res.zip"
"$BUILD_TOOLS/aapt2" link --auto-add-overlay -o "$OUT/base.apk" \
  -I "$PLATFORM_JAR" --manifest AndroidManifest.xml -R "$OUT/res.zip" -A "$OUT/assets" \
  --min-sdk-version 24 --target-sdk-version 33 --version-code 1 --version-name 1.0 \
  --java "$OUT/gen"

echo "== java"
javac -nowarn -encoding UTF-8 -source 8 -target 8 -bootclasspath "$PLATFORM_JAR" \
  -d "$OUT/cls" src/com/amr/worklife/MainActivity.java $(find "$OUT/gen" -name '*.java')

echo "== dex"
"$BUILD_TOOLS/d8" --lib "$PLATFORM_JAR" --min-api 24 --output "$OUT/dex" \
  $(find "$OUT/cls" -name '*.class')
cp "$OUT/base.apk" "$OUT/unsigned.apk"
( cd "$OUT" && zip -q -j unsigned.apk dex/classes.dex )
"$BUILD_TOOLS/zipalign" -f -p 4 "$OUT/unsigned.apk" "$OUT/aligned.apk"

if [ -f "$KEYSTORE" ] && [ -n "$KS_PASS" ]; then
  echo "== sign"
  "$BUILD_TOOLS/apksigner" sign --ks "$KEYSTORE" --ks-key-alias "$KS_ALIAS" \
    --ks-pass "pass:$KS_PASS" --key-pass "pass:$KS_PASS" \
    --out "$OUT/worklife-calendar.apk" "$OUT/aligned.apk"
  "$BUILD_TOOLS/apksigner" verify "$OUT/worklife-calendar.apk"
  echo "done: $OUT/worklife-calendar.apk"
else
  cp "$OUT/aligned.apk" "$OUT/worklife-calendar-unsigned.apk"
  echo "no keystore/password given: built $OUT/worklife-calendar-unsigned.apk (unsigned)"
fi
