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
    if grep -Eq 'SCRIPT ERROR|ERROR:|Parse Error|Compilation failed' "builds/logs/$label.log"; then
        echo "Godot reported an error during $label" >&2
        exit 1
    fi
}
run_engine import --import
run_engine checks --script res://tests/native.gd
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
if [[ "$(uname -s)" == Darwin ]]; then
    run_engine mac --export-release macOS
fi
if [[ "${PF_ANDROID:-0}" == "1" ]]; then
    run_engine android --export-debug 'Android APK'
    test -s builds/native/android/Politifighter.apk
fi
