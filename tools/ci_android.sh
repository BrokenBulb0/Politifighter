#!/bin/bash
# Use only on a disposable, hosted GitHub runner with a preinstalled Android SDK.
set -euo pipefail
cd "$(dirname "$0")/.."
[[ "${GITHUB_ACTIONS:-}" == true && "${RUNNER_OS:-}" == Linux ]]
: "${GODOT:?}" "${RUNNER_TEMP:?}" "${ANDROID_HOME:?}"
export JAVA_HOME="${JAVA_HOME_17_X64:-$JAVA_HOME}"
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
build_tools="$ANDROID_HOME/build-tools/34.0.0"
if [[ ! -x "$build_tools/apksigner" || ! -s "$ANDROID_HOME/platforms/android-34/android.jar" ]]; then
    sdkmanager --sdk_root="$ANDROID_HOME" "build-tools;34.0.0" "platforms;android-34"
fi
export PATH="$build_tools:$ANDROID_HOME/platform-tools:$PATH"
keystore="$RUNNER_TEMP/test-only.keystore"
keytool -genkeypair -keystore "$keystore" -storepass android -alias androiddebugkey \
    -keypass android -dname "CN=Android Debug,O=Android,C=US" -keyalg RSA -keysize 2048 -validity 10000
# Limit settings to this job's temporary configuration directory.
export XDG_CONFIG_HOME="$RUNNER_TEMP/android-editor"
mkdir -p "$XDG_CONFIG_HOME/godot" builds/native/android builds/logs
cat >"$XDG_CONFIG_HOME/godot/editor_settings-4.4.tres" <<EOF
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/java_sdk_path = "$JAVA_HOME"
export/android/android_sdk_path = "$ANDROID_HOME"
export/android/debug_keystore = "$keystore"
export/android/debug_keystore_user = "androiddebugkey"
export/android/debug_keystore_pass = "android"
EOF
"$GODOT" --headless --path "$PWD" --export-debug "Android APK" > builds/logs/android.log 2>&1 || { tail -60 builds/logs/android.log; exit 1; }
python3 tools/check_godot_log.py builds/logs/android.log
apk=builds/native/android/Politifighter.apk
apksigner verify --verbose "$apk"
aapt dump badging "$apk" > builds/logs/apk-info.txt
grep -F "package: name='io.github.brokenbulb0.politifighter'" builds/logs/apk-info.txt
grep -F "native-code: 'arm64-v8a' 'armeabi-v7a'" builds/logs/apk-info.txt
tool="$RUNNER_TEMP/bundletool-all-1.18.3.jar"
curl -fLsS --retry 3 https://github.com/google/bundletool/releases/download/1.18.3/bundletool-all-1.18.3.jar -o "$tool"
echo "a099cfa1543f55593bc2ed16a70a7c67fe54b1747bb7301f37fdfd6d91028e29  $tool" | sha256sum -c -
template="$HOME/.local/share/godot/export_templates/4.4.1.stable/android_debug.apk"
python3 tools/android_bundle.py --template "$template" --bundletool "$tool" >builds/logs/bundletool.log
echo "APK and unsigned test bundle verified."
# x86_64 emulator-only binary with screen diagnostics, separate from phone packages.
mkdir -p builds/emulator
"$GODOT" --headless --path "$PWD" --export-debug "Android QA" > builds/logs/emulator-export.log 2>&1 || { tail -60 builds/logs/emulator-export.log; exit 1; }
python3 tools/check_godot_log.py builds/logs/emulator-export.log
apksigner verify builds/emulator/Politifighter-qa.apk
aapt dump badging builds/emulator/Politifighter-qa.apk > builds/logs/emulator-apk.txt
grep -F "native-code: 'x86_64'" builds/logs/emulator-apk.txt
