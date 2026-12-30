#!/usr/bin/env bash
# iOS 18 sanal iPhone: Safari'den gerçekten ana ekrana ekler, simgeden açar
set -x; mkdir -p /tmp/g; python3 -m http.server 8000 >/dev/null 2>&1 &
ID=$(xcrun simctl list devices -j available | python3 -c "
import json,sys;d=json.load(sys.stdin)['devices']
for r in sorted(d,reverse=True):
  if 'iOS-18' in r:
    for x in d[r]:
      if x['name']=='iPhone 16e':print(x['udid']);sys.exit()"); [ -z "$ID" ] && ID=$(xcrun simctl create D "iPhone 16e" com.apple.CoreSimulator.SimRuntime.iOS-18-6)
xcrun simctl boot "$ID"; xcrun simctl bootstatus "$ID" -b | tail -1
which xcodegen || brew install xcodegen >/dev/null 2>&1; (cd test/ui && xcodegen generate && xcodebuild build-for-testing -project Dene.xcodeproj -scheme Bos -destination "id=$ID" -derivedDataPath /tmp/dd 2>&1 | tail -4)
(cd test/ui && perl -e 'alarm 900; exec @ARGV' xcodebuild test-without-building -project Dene.xcodeproj -scheme Bos -destination "id=$ID" -derivedDataPath /tmp/dd 2>&1 | grep -E "ROTA|error|passed|failed" | cut -c1-9000 | head -200)
cp /tmp/g/* g/; xcrun simctl io "$ID" screenshot g/son.png
for f in ~/Library/Developer/CoreSimulator/Devices/$ID/data/Library/WebClips/*/Info.plist; do plutil -p "$f"; done
