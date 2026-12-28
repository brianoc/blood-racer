#!/bin/sh
# Build libracer.so for Android arm64, package it into a NativeActivity APK, and sign it.
set -eu

cd "$(dirname "$0")"
export PATH="$HOME/.blood/bin:$PATH"
export ANDROID_HOME="${ANDROID_HOME:-/opt/homebrew/share/android-commandlinetools}"
export ANDROID_NDK_HOME="${ANDROID_NDK_HOME:-$ANDROID_HOME/ndk/28.2.13676358}"
export JAVA_HOME="${JAVA_HOME:-/opt/homebrew/opt/openjdk@17}"
BT="$ANDROID_HOME/build-tools/35.0.0"
ANDROID_JAR="$ANDROID_HOME/platforms/android-35/android.jar"

blood build racer_android --emit cdylib --target android-arm64 -o libracer.so

rm -rf apk-stage
mkdir -p apk-stage/lib/arm64-v8a
cp libracer.so apk-stage/lib/arm64-v8a/libracer.so
"$BT/aapt2" link \
  -o apk-stage/unsigned.apk \
  -I "$ANDROID_JAR" \
  --manifest AndroidManifest.xml \
  --min-sdk-version 28 \
  --target-sdk-version 34 \
  --version-code 1 \
  --version-name 0.1.0
(cd apk-stage && zip -q -r unsigned.apk lib)
"$BT/zipalign" -f 4 apk-stage/unsigned.apk apk-stage/aligned.apk

if [ ! -f debug.keystore ]; then
  "$JAVA_HOME/bin/keytool" -genkeypair \
    -keystore debug.keystore \
    -storepass android \
    -alias androiddebugkey \
    -keypass android \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US"
fi
"$BT/apksigner" sign \
  --ks debug.keystore \
  --ks-pass pass:android \
  --key-pass pass:android \
  --out racer.apk \
  apk-stage/aligned.apk
"$BT/apksigner" verify racer.apk
echo "Built $(pwd)/racer.apk"
