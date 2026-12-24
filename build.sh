#!/usr/bin/env bash
# Builds VisionForgeAI.apk on Ubuntu 24.04.
# Needs: openjdk, aapt, apksigner, zipalign, android-sdk-platform-23, dalvik-exchange
# Set KEYSTORE and KEYSTORE_PASS to sign with your own key; otherwise a throwaway test key is made.
set -euo pipefail
cd "$(dirname "$0")"
JAR=/usr/lib/android-sdk/platforms/android-23/android.jar
rm -rf build && mkdir -p build/classes build/gen
aapt package -f -m -J build/gen -M app/AndroidManifest.xml -S app/res -A app/assets -I "$JAR" -F build/unsigned.apk
javac --release 8 -cp "$JAR" -d build/classes $(find app/java build/gen -name '*.java') \
  || { echo "compile failed"; exit 1; }
dalvik-exchange --dex --min-sdk-version=26 --output=build/classes.dex build/classes
(cd build && aapt add unsigned.apk classes.dex >/dev/null)
zipalign -f 4 build/unsigned.apk build/aligned.apk
if [ -z "${KEYSTORE:-}" ]; then
  KEYSTORE=build/test.jks; KEYSTORE_PASS=android
  keytool -genkeypair -keystore $KEYSTORE -storepass android -keypass android -alias visionforge \
    -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=VisionForge Test"
fi
export KEYSTORE_PASS
apksigner sign --ks "$KEYSTORE" --ks-key-alias visionforge --ks-pass env:KEYSTORE_PASS --key-pass env:KEYSTORE_PASS \
  --out VisionForgeAI.apk build/aligned.apk
apksigner verify VisionForgeAI.apk
echo "Built VisionForgeAI.apk"
