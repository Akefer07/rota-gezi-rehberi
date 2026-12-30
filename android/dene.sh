#!/usr/bin/env bash
# sanal telefonda (kamera delikli ekran) kurar, açılışı ve kullanımı görüntüler
set -x; export ANDROID_AVD_HOME=/tmp/avd; mkdir -p /tmp/avd; ls -la /dev/kvm; S="$ANDROID_HOME"; export PATH="$S/platform-tools:$S/emulator:$S/cmdline-tools/latest/bin:$PATH"; T=$(ls -d "$S"/build-tools/3[5-9]* | sort -V | tail -1)
I="system-images;android-35;google_apis;x86_64"; yes | sdkmanager "platform-tools" "emulator" "$I" 2>&1 | tail -3
echo no | avdmanager create avd -n tel -k "$I" -d pixel_7 --force; printf 'hw.gpu.enabled=yes\nhw.gpu.mode=swiftshader_indirect\nhw.ramSize=4096\nhw.keyboard=yes\n' >> /tmp/avd/tel.avd/config.ini
(emulator -avd tel -no-window -no-audio -no-boot-anim -no-snapshot -gpu swiftshader_indirect -accel on >g/emu.txt 2>&1 &)
timeout 200 adb wait-for-device || { tail -30 g/emu.txt; exit 0; }; for i in $(seq 120); do [ "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1 ] && break; sleep 2; done; sleep 15
keytool -genkeypair -keystore /tmp/d.p12 -storetype PKCS12 -alias d -keyalg RSA -keysize 2048 -validity 99 -dname CN=deneme -storepass deneme1 2>/dev/null
"$T/apksigner" sign --ks /tmp/d.p12 --ks-pass pass:deneme1 --min-sdk-version 29 --out /tmp/ROTA.apk derleme/ROTA-imzasiz.apk; adb install -r /tmp/ROTA.apk
adb shell cmd uimode night yes; adb shell cmd overlay enable-exclusive --category com.android.internal.display.cutout.emulation.hole; sleep 4
adb shell dumpsys webviewupdate | grep -i "current webview"; adb shell wm size; adb shell wm density
adb shell screenrecord --time-limit 25 --bit-rate 6000000 /sdcard/v.mp4 & sleep 1
timeout 60 adb shell am start -W -n io.github.akefer07.rota/.Ana; sleep 22; adb exec-out screencap -p > g/1-acildi.png; wait; adb pull /sdcard/v.mp4 g/v.mp4
adb shell input tap 540 1500; sleep 3; adb exec-out screencap -p > g/2-dokundu.png
adb shell input swipe 540 1700 540 700 300; sleep 3; adb exec-out screencap -p > g/3-kaydi.png
adb shell input keyevent BACK; sleep 2; adb exec-out screencap -p > g/4-geri.png; adb shell input tap 675 2200; sleep 4; adb exec-out screencap -p > g/4b-kesfet.png; for k in 1 2 3 4; do adb shell input keyevent BACK; sleep 1.5; done; sleep 2; adb exec-out screencap -p > g/5-geri3.png; adb shell dumpsys activity activities | grep -m2 -i topResumed
adb shell am start -W -n io.github.akefer07.rota/.Ana; sleep 3; adb shell input tap 960 170; sleep 4; adb exec-out screencap -p > g/5b-gece.png; adb shell svc wifi disable; adb shell svc data disable; adb shell am force-stop io.github.akefer07.rota; sleep 2; timeout 60 adb shell am start -W -n io.github.akefer07.rota/.Ana; sleep 15; adb exec-out screencap -p > g/6-internetsiz.png
adb logcat -d | grep -iE "chromium.*CONSOLE|AndroidRuntime|FATAL" | tail -40; adb emu kill; exit 0
