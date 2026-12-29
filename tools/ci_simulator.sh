#!/bin/bash
# An isolated Xcode Simulator on a hosted macOS runner.
set -euo pipefail
cd "$(dirname "$0")/.."
[[ "${GITHUB_ACTIONS:-}" == true && "${RUNNER_OS:-}" == macOS ]]
: "${RUNNER_TEMP:?}"
out=builds/ios/qa
work="$RUNNER_TEMP/pf-simulator"
mkdir -p "$out" "$work"
app=io.github.brokenbulb0.politifighter
ditto -x -k builds/ios/Politifighter-simulator.zip "$work"
xcrun simctl list devices available --json > "$work/devices.json"
udid=$(python3 - "$work/devices.json" <<'PY'
import json,sys
devices = json.load(open(sys.argv[1]))["devices"]
options = []
for runtime,entries in devices.items():
    if ".iOS-" not in runtime:
        continue
    version = tuple(map(int,runtime.split(".iOS-")[-1].split("-")))
    for e in entries:
        if e.get("isAvailable") and e["name"].startswith("iPhone"):
            options.append((version, "Pro" in e["name"] and "Max" not in e["name"],e["name"],e["udid"]))
if not options:
    raise SystemExit("No iPhone runtime available for the selected Xcode")
selection=max(options)
print(selection[:3], file=sys.stderr)
print(selection[-1])
PY
)
cleanup() {
    if [[ "$?" != 0 ]]; then
        xcrun simctl io "$udid" screenshot "$out/last.png" || true
    fi
    xcrun simctl shutdown "$udid" >/dev/null 2>&1 || true
}
trap cleanup EXIT
xcrun simctl bootstatus "$udid" -b
xcrun simctl install "$udid" "$work/Politifighter.app"
data=$(xcrun simctl get_app_container "$udid" "$app" data)
# A cold simulator can start the app before the WebKit process is available.
# Only a stall before JS starts is retryable. Never skip a failed assertion.
for attempt in 1 2; do
    state=loading
    if (( attempt == 2 )); then
        xcrun simctl io "$udid" screenshot "$out/cold-boot.png" || true
        xcrun simctl terminate "$udid" "$app" || true
        rm -f "$data/Documents/smoke.txt"
    fi
    xcrun simctl launch "$udid" "$app" --pf-smoke
    started=$SECONDS
    limit=$((started+300))
    while (( SECONDS < limit )); do
        if [[ -s "$data/Documents/smoke.txt" ]]; then
            current=$(cat "$data/Documents/smoke.txt")
            if [[ "$state" != "$current" ]]; then
                printf 'PF_SIMULATOR %d %ds %s\n' "$attempt" "$((SECONDS-started))" "$current"
            fi
            state=$current
            if [[ "$state" == ok || "$state" == error* ]]; then break; fi
        fi
        if [[ "$state" == loading || "$state" == launch ]] && (( SECONDS-started >= 120 )); then break; fi
        sleep 1
    done
    if [[ "$state" != loading && "$state" != launch ]]; then break; fi
done
echo "$state" | tee "$out/result.txt"
for name in home fight pause; do
    if [[ -f "$data/Documents/$name.png" ]]; then
        cp "$data/Documents/$name.png" "$out/ios-$name.png"
    fi
done
if [[ "$state" != ok ]]; then
    echo "The simulator did not confirm all snapshots and the resumed fight" >&2
    exit 1
fi
python3 - <<'PY'
from pathlib import Path
import struct
for name in ("home","fight","pause"):
    png=Path("builds/ios/qa")/f"ios-{name}.png"
    with png.open("rb") as f:
        signature=f.read(24)
    w,h=struct.unpack(">II",signature[16:24])
    if signature[:8]!=b"\x89PNG\r\n\x1a\n" or w<=h or png.stat().st_size<20000:
        raise ValueError(f"Invalid capture {png}")
    print(name,w,h,png.stat().st_size)
PY
echo "iOS Simulator WebKit · menu, training, scripted contacts, pause and resume OK"
