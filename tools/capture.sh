#!/bin/bash
# macOS. Compile and capture live game drawing commands, no external footage.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d "${TMPDIR:-/tmp}/pf-clip.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
mkdir -p builds/media
python3 tools/build_web.py
swiftc -module-cache-path "${PF_MODULE_CACHE:-$tmp/modules}" -O tools/render.swift -o "$tmp/pf-render"
node tools/clip_audio.cjs "$tmp/cues.pcm"
"$tmp/pf-render" --capture | "${FFMPEG:-ffmpeg}" -nostdin -hide_banner -nostats -loglevel warning \
  -f rawvideo -pix_fmt rgba -s 1280x720 -r 30 -i pipe:0 \
  -f s16le -ar 44100 -ac 2 -i "$tmp/cues.pcm" \
  -c:v libx264 -preset fast -crf 21 -pix_fmt yuv420p -threads 3 \
  -c:a aac -b:a 160k -movflags +faststart -metadata title="POLITIFIGHTER · Quito y Buenos Aires" \
  -y "$tmp/duelos.mp4"
"${FFMPEG:-ffmpeg}" -nostdin -xerror -hide_banner -i "$tmp/duelos.mp4" -f null - 2>"$tmp/decode.log"
grep -Eq "frame= *900 " "$tmp/decode.log"
mv "$tmp/duelos.mp4" builds/media/duelos.mp4
mv "$tmp/decode.log" builds/media/decode.log
ls -lh builds/media/duelos.mp4
