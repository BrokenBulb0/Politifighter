#!/bin/bash
# Only on an ephemeral hosted Linux runner. The device image has no Google account.
set -euo pipefail
cd "$(dirname "$0")/.."
[[ "${GITHUB_ACTIONS:-}" == true && "${RUNNER_OS:-}" == Linux ]]
: "${RUNNER_TEMP:?}" "${ANDROID_HOME:?}"
out=builds/device
mkdir -p "$out"
export ANDROID_AVD_HOME="$RUNNER_TEMP/pf-avd"
mkdir -p "$ANDROID_AVD_HOME"
# GitHub's Linux image provides cmdline-tools without adding its bin/ to PATH.
sdkbin="$ANDROID_HOME/cmdline-tools/latest/bin"
if [[ ! -x "$sdkbin/sdkmanager" ]]; then
    sdk=$(find "$ANDROID_HOME/cmdline-tools" -type f -name sdkmanager -print | sort -V | tail -1)
    sdkbin=$(dirname "${sdk:?Android command line tools unavailable}")
fi
export JAVA_HOME="${JAVA_HOME_17_X64:-$JAVA_HOME}"
export PATH="$sdkbin:$ANDROID_HOME/emulator:$ANDROID_HOME/platform-tools:$JAVA_HOME/bin:$PATH"
command -v sdkmanager
command -v avdmanager
image='system-images;android-34;default;x86_64'
test -c /dev/kvm
if ! [[ -r /dev/kvm && -w /dev/kvm ]]; then
    sudo chgrp "$(id -gn)" /dev/kvm
    sudo chmod g+rw /dev/kvm
fi
sdkmanager --sdk_root="$ANDROID_HOME" "emulator" "$image" >"$out/sdk.log" 2>&1 || { tail -c 1300 "$out/sdk.log"; exit 1; }
echo no | avdmanager create avd -n plaza --package "$image" --device pixel_2
cat >> "$ANDROID_AVD_HOME/plaza.avd/config.ini" <<'AVD'
hw.lcd.width=720
hw.lcd.height=1280
hw.lcd.density=280
hw.mainKeys=yes
hw.keyboard=yes
hw.gpu.enabled=yes
hw.gpu.mode=auto
showDeviceFrame=no
AVD
emulator -accel-check
adb start-server
# Some SwiftShader versions cap fragment uniforms below Godot's CanvasShader.
# Use Mesa's software path on a hosted runner without a discrete GPU.
grep -F 'Pkg.Revision' "$ANDROID_HOME/emulator/source.properties" || true
emulator -avd plaza -port 5554 -no-window -no-boot-anim -no-audio -gpu lavapipe \
    -no-snapshot -no-metrics -memory 2048 -cores 2 -camera-back none -camera-front none \
    -no-skin > "$out/emulator.log" 2>&1 &
pid=$!
cleanup() {
    if [[ "$?" != 0 ]]; then
        tail -24 "$out/emulator.log"
        timeout 8 adb exec-out screencap -p > "$out/last.png" || true
    fi
    timeout 8 adb emu kill >/dev/null 2>&1 || kill "$pid" 2>/dev/null || true
}
trap cleanup EXIT
timeout 100 adb wait-for-device
timeout 180 bash -c 'until [[ "$(adb shell getprop sys.boot_completed | tr -d "\r")" == 1 ]]; do sleep 2; done'
adb shell input keyevent KEYCODE_WAKEUP
adb shell wm dismiss-keyguard
adb shell settings put global window_animation_scale 0
adb shell settings put global transition_animation_scale 0
adb shell settings put global animator_duration_scale 0
adb install -t builds/emulator/Politifighter-qa.apk
python3 tools/android_smoke.py
