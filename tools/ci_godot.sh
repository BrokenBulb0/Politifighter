#!/bin/bash
# Installs the official Linux editor and the matching export templates on an ephemeral runner.
set -euo pipefail
ver=4.4.1
tag="$ver-stable"
dir="${RUNNER_TEMP:?}/godot-$tag"
templates="$HOME/.local/share/godot/export_templates/$ver.stable"
mkdir -p "$dir" "$templates"
cd "$dir"
base="https://github.com/godotengine/godot-builds/releases/download/$tag"
editor="Godot_v${tag}_linux.x86_64"
package="Godot_v${tag}_export_templates.tpz"
for asset in SHA512-SUMS.txt "$editor.zip" "$package"; do
    curl -fLsS --retry 3 "$base/$asset" -o "$asset"
done
for asset in "$editor.zip" "$package"; do
    awk -v file="$asset" '$2==file || $2=="*"file {print $1"  "file}' SHA512-SUMS.txt | sha512sum --check -
done
unzip -qo "$editor.zip"
chmod +x "$editor"
unzip -qo "$package" 'templates/*'
cp -R templates/. "$templates/"
test -s "$templates/version.txt"
"$dir/$editor" --headless --version
echo "GODOT=$dir/$editor" >> "$GITHUB_ENV"
