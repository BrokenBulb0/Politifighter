#!/bin/bash
# Run from a machine with Godot 4.4.1 and matching export templates installed.
set -euo pipefail
cd "$(dirname "$0")/.."
engine=${GODOT:-godot}
mkdir -p builds/native/{windows,linux,web,mac,android,ios} builds/logs
python3 tools/build_web.py
run_engine() {
    local label="$1"
    shift
    "$engine" --headless --path "$PWD" "$@" 2>&1 | tee "builds/logs/$label.log"
    python3 tools/check_godot_log.py "builds/logs/$label.log"
}
run_engine import --import
run_engine checks --script res://tests/native.gd --quit-after 10
grep -Fq 'PF_NATIVE failures=0' builds/logs/checks.log
node tests/parity.cjs builds/logs/checks.log
run_engine boot --quit-after 100
if [[ "${1:-}" == "--test" ]]; then exit 0; fi
run_engine linux --export-release Linux
run_engine windows --export-release Windows
run_engine web --export-release Web
for path in linux/Politifighter.x86_64 windows/Politifighter.exe web/index.html web/index.wasm web/index.pck; do
    test -s "builds/native/$path"
done
# Godot may move an existing archive to the system trash. Export to an
# empty staging directory first and keep the previous build until verification.
staging=$(mktemp -d "$PWD/builds/native/.export.XXXXXXXX")
trap 'rm -rf "$staging"' EXIT
if [[ "$(uname -s)" == Darwin ]]; then
    run_engine mac --export-release macOS "$staging/Politifighter.zip"
    unzip -tq "$staging/Politifighter.zip"
    mv "$staging/Politifighter.zip" builds/native/mac/
fi
if [[ "${PF_ANDROID:-0}" == "1" ]]; then
    run_engine android --export-debug 'Android APK' "$staging/Politifighter.apk"
    unzip -tq "$staging/Politifighter.apk"
    if command -v apksigner >/dev/null; then apksigner verify "$staging/Politifighter.apk"; fi
    mv "$staging/Politifighter.apk" builds/native/android/
    if [[ -f "$staging/Politifighter.apk.idsig" ]]; then
        mv "$staging/Politifighter.apk.idsig" builds/native/android/
    fi
fi
