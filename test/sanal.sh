#!/usr/bin/env bash
# sanal iPhone: gerçek Safari, ana ekrana ekleme, simgeden açma
set -x; ID=$(xcrun simctl list devices available | grep -E "iPhone 1[5-9]" | grep -v Max | tail -1 | grep -oE "[0-9A-F-]{36}")
xcrun simctl boot "$ID"; xcrun simctl bootstatus "$ID" -b | tail -2; sleep 5
brew install xcodegen >/dev/null 2>&1; (cd test/ui && xcodegen generate && xcodebuild build-for-testing -project Dene.xcodeproj -scheme Bos -destination "id=$ID" -derivedDataPath /tmp/dd 2>&1 | tail -5)
xcrun simctl openurl "$ID" "https://akefer07.github.io/rota-gezi-rehberi/harita/"; sleep 25; xcrun simctl io "$ID" screenshot g/safari-1.png
(for i in $(seq -w 60); do xcrun simctl io "$ID" screenshot g/k-$i.png >/dev/null 2>&1; sleep 3; done) & A=$!
(cd test/ui && perl -e 'alarm 420; exec @ARGV' xcodebuild test-without-building -project Dene.xcodeproj -scheme Bos -destination "id=$ID" -derivedDataPath /tmp/dd 2>&1 | grep -E "ROTA|error|passed|failed" | cut -c1-9000 | head -150); kill $A; xcrun simctl io "$ID" screenshot g/son.png; (cd g; for f in k-*.png son.png safari-1.png; do sips -Z 900 $f >/dev/null; done)
