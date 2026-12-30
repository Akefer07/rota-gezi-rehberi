#!/usr/bin/env bash
# sanal iPhone: ana ekran simgesi elle yerleştirilir, simgeden açılıp ölçülür
set -x; mkdir -p /tmp/g; xcrun simctl list runtimes | grep iOS
ID=$(xcrun simctl list devices available | grep -E "iPhone 16e|iPhone 1[4-7] \(|iPhone 1[4-7]e" | head -1 | grep -oE "[0-9A-F-]{36}"); xcrun simctl list devices available | grep "$ID"
python3 -m http.server 8000 >/dev/null 2>&1 &
W=~/Library/Developer/CoreSimulator/Devices/$ID/data/Library/WebClips; mkdir -p "$W"
for n in 0 1 2 3; do C="$W/0000000$n-1111-4222-8333-44444444444$n.webclip"; mkdir -p "$C"; cp harita/simge/$(ls harita/simge | grep 180) "$C/icon.png"
cat > "$C/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd"><plist version="1.0"><dict><key>ClassicMode</key><false/><key>ConfigurationIsManaged</key><false/><key>ContentMode</key><string>UIWebClipContentModeRecommended</string><key>FullScreen</key><true/><key>IconIsPrecomposed</key><true/><key>IconIsScreenShotBased</key><false/><key>IgnoreManifestScope</key><false/><key>IsAppClip</key><false/><key>Orientations</key><integer>0</integer><key>RemovalDisallowed</key><false/><key>StatusBarStyle</key><string>UIWebClipStatusBarStyleBlackTranslucent</string><key>Title</key><string>RA$n</string><key>URL</key><string>http://localhost:8000/aday/a$n/</string><key>WebClipStatusBarStyle</key><string>UIWebClipStatusBarStyleBlackTranslucent</string></dict></plist>
P
done
xcrun simctl boot "$ID"; xcrun simctl bootstatus "$ID" -b | tail -1
brew install xcodegen >/dev/null 2>&1; (cd test/ui && xcodegen generate && xcodebuild build-for-testing -project Dene.xcodeproj -scheme Bos -destination "id=$ID" -derivedDataPath /tmp/dd 2>&1 | tail -4)
xcrun simctl io "$ID" screenshot g/ana.png
(cd test/ui && perl -e 'alarm 700; exec @ARGV' xcodebuild test-without-building -project Dene.xcodeproj -scheme Bos -destination "id=$ID" -derivedDataPath /tmp/dd 2>&1 | grep -E "ROTA|error|passed|failed" | cut -c1-1500 | head -60)
cp /tmp/g/* g/; xcrun simctl io "$ID" screenshot g/son.png; ls -R "$W" | head -20
