#!/bin/bash
# The headless driver cannot validate final GPU draw calls.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p builds/visual builds/logs
if ! command -v xvfb-run >/dev/null || ! command -v xauth >/dev/null; then
    sudo apt-get update
    sudo apt-get install -y xvfb xauth libgl1-mesa-dri
fi
export LIBGL_ALWAYS_SOFTWARE=1
timeout 105 xvfb-run -a -s "-screen 0 1440x900x24" \
    "${GODOT:?}" --path "$PWD" --display-driver x11 --audio-driver Dummy \
    --resolution 1280x720 --rendering-method gl_compatibility --disable-vsync \
    --script res://tests/visual.gd 2>&1 | tee builds/logs/graphics.log
python3 tools/check_godot_log.py builds/logs/graphics.log
test "$(grep -c '^PF_FRAME ' builds/logs/graphics.log)" = 10
