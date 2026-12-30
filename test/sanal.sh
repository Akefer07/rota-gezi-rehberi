#!/usr/bin/env bash
# Apple'ın sanal iPhone'unda gerçek Safari
set -x; xcodebuild -version; xcrun simctl list runtimes | tail -8
ID=$(xcrun simctl list devices available | grep -E "iPhone 1[5-9]" | grep -v Max | tail -1 | grep -oE "[0-9A-F-]{36}"); xcrun simctl list devices available | grep "$ID"
xcrun simctl boot "$ID"; xcrun simctl bootstatus "$ID" -b | tail -2; sleep 10
xcrun simctl openurl "$ID" "https://akefer07.github.io/rota-gezi-rehberi/harita/"; sleep 45; xcrun simctl io "$ID" screenshot g/safari-1.png
xcrun simctl openurl "$ID" "https://akefer07.github.io/rota-gezi-rehberi/harita/#yol=bel-sar&sv=1"; sleep 30; xcrun simctl io "$ID" screenshot g/safari-2.png
