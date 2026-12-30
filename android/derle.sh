#!/usr/bin/env bash
# Android SDK araçlarıyla doğrudan derler: imzasız, hizalanmış APK üretir
set -euo pipefail
cd "$(dirname "$0")"; S="$ANDROID_HOME"; P=$(ls -d "$S"/platforms/android-36* | sort -V | head -1); T=$(ls -d "$S"/build-tools/3[5-9]* | sort -V | tail -1); C=$(cat surum); echo "platform $P araç $T sürüm $C"
rm -rf cikti && mkdir -p cikti/sinif cikti/dex
"$T/aapt2" compile --dir res -o cikti/res.zip
"$T/aapt2" link -o cikti/temel.apk -I "$P/android.jar" --manifest AndroidManifest.xml --min-sdk-version 29 --target-sdk-version 36 --version-code "$C" --version-name "1.$C" cikti/res.zip
javac -encoding UTF-8 --release 11 -Xlint:-options -cp "$P/android.jar" -d cikti/sinif $(find java -name '*.java')
"$T/d8" --release --min-api 29 --lib "$P/android.jar" --output cikti/dex $(find cikti/sinif -name '*.class')
cp cikti/temel.apk cikti/ham.apk; (cd cikti/dex && zip -q ../ham.apk classes.dex)
"$T/zipalign" -f -P 16 4 cikti/ham.apk cikti/ROTA-imzasiz.apk
cp "$T/lib/apksigner.jar" cikti/; "$T/aapt2" dump badging cikti/ROTA-imzasiz.apk > cikti/bilgi.txt
