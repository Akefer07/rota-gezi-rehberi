#!/usr/bin/env bash
# sanal iPhone: ana ekran simgesi elle yerleştirilir, simgeden açılıp ölçülür
set -x; mkdir -p /tmp/g; xcrun simctl list runtimes | grep iOS
ID=$(xcrun simctl list devices available | grep -E "iPhone 16e|iPhone 1[4-7] \(|iPhone 1[4-7]e" | head -1 | grep -oE "[0-9A-F-]{36}"); xcrun simctl list devices available | grep "$ID"
python3 -m http.server 8000 >/dev/null 2>&1 &
W=~/Library/Developer/CoreSimulator/Devices/$ID/data/Library/WebClips; mkdir -p "$W"
V=(X UIWebClipStatusBarStyleBlackTranslucent UIStatusBarStyleBlackTranslucent black-translucent BlackTranslucent)
R=$(xcrun simctl list runtimes -j | python3 -c "import json,sys;print([r['runtimeRoot'] for r in json.load(sys.stdin)['runtimes'] if 'iOS' in r['name']][-1])"); echo "KOK $R"
(find "$R/System/Library/PrivateFrameworks/UIKitCore.framework" "$R/Applications/Web.app" "$R/System/Library/Frameworks/UIKit.framework" "$R/System/Library/PrivateFrameworks/WebUI.framework" -type f -size +20k 2>/dev/null; find "$R" ~/Library/Developer/CoreSimulator/Caches /Library/Developer/CoreSimulator/Caches -name "dyld_sim_shared_cache*" 2>/dev/null) | head -60 | while read f; do strings -a "$f" 2>/dev/null | grep -E "^.{0,60}(WebClip.{0,30}StatusBar|StatusBarStyle.{0,30}|black-translucent|BlackTranslucent).{0,40}$" | sort -u | head -60 | sed "s/^/METIN /"; done | sort -u | head -150
for v in 1 2 3 4 5 6; do for a in 1 0; do n=$v$a; C="$W/000000$n-1111-4222-8333-4444444444$n.webclip"; mkdir -p "$C"; cp harita/simge/elma-180.png "$C/icon.png"
if [ $v -lt 5 ]; then T="<string>${V[$v]}</string>"; elif [ $v = 5 ]; then T="<integer>2</integer>"; else T="<integer>3</integer>"; fi
cat > "$C/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd"><plist version="1.0"><dict><key>FullScreen</key><true/><key>IconIsPrecomposed</key><true/><key>RemovalDisallowed</key><false/><key>UIStatusBarStyle</key>$T<key>StatusBarStyle</key>$T<key>WebClipStatusBarStyle</key>$T<key>UIWebClipStatusBarStyle</key>$T<key>Title</key><string>R$n</string><key>URL</key><string>http://localhost:8000/aday/a$a/</string></dict></plist>
P
done; done
xcrun simctl boot "$ID"; xcrun simctl bootstatus "$ID" -b | tail -1
brew install xcodegen >/dev/null 2>&1; (cd test/ui && xcodegen generate && xcodebuild build-for-testing -project Dene.xcodeproj -scheme Bos -destination "id=$ID" -derivedDataPath /tmp/dd 2>&1 | tail -4)
xcrun simctl io "$ID" screenshot g/ana.png
(cd test/ui && perl -e 'alarm 1100; exec @ARGV' xcodebuild test-without-building -project Dene.xcodeproj -scheme Bos -destination "id=$ID" -derivedDataPath /tmp/dd 2>&1 | grep -E "ROTA|error|passed|failed" | cut -c1-1500 | head -60)
cp /tmp/g/* g/; xcrun simctl io "$ID" screenshot g/son.png; ls -R "$W" | head -20
