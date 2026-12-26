#!/bin/bash
# Package the offline web target as a local, ad-hoc signed WebKit application.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 tools/build_web.py
tmp=$(mktemp -d "${TMPDIR:-/tmp}/pf-package.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
app="$tmp/Politifighter.app"
contents="$app/Contents"
mkdir -p "$contents/MacOS" "$contents/Resources" "$tmp/Politifighter.iconset"
cp packaging/macos/Info.plist "$contents/Info.plist"
cp -R builds/web "$contents/Resources/"
plutil -lint "$contents/Info.plist"
for n in 16 32 128 256 512; do
    for multiplier in 1 2; do
        px=$((n*multiplier))
        suffix=""
        if [[ $multiplier == 2 ]]; then suffix="@2x"; fi
        sips -z "$px" "$px" assets/ui/icon.png --out "$tmp/Politifighter.iconset/icon_${n}x${n}${suffix}.png" >/dev/null
    done
done
# Pack the already-sized PNG renditions as modern ICNS chunks.
node - "$tmp/Politifighter.iconset" "$contents/Resources/Politifighter.icns" <<'JS'
const fs=require('node:fs');
const [src,dest]=process.argv.slice(2);
function chunk(code,data){
  const buf=Buffer.alloc(8);
  buf.write(code);
  buf.writeUInt32BE(data.length+8,4);
  return Buffer.concat([buf,data]);
}
const formats={icp4:'16x16',icp5:'32x32',ic07:'128x128',ic08:'256x256',ic09:'512x512',ic10:'512x512@2x',ic11:'16x16@2x',ic12:'32x32@2x',ic13:'128x128@2x',ic14:'256x256@2x'};
const icons=Object.entries(formats).map(([type,dim])=>{
  const bytes=fs.readFileSync(src+'/icon_'+dim+'.png');
  if(bytes.readUInt32BE(16)!==parseInt(dim)*(dim.includes('@2x')?2:1))throw Error(dim);
  return chunk(type,bytes);
});
fs.writeFileSync(dest,chunk('icns',Buffer.concat(icons)));
JS
archs=(x86_64 arm64)
for cpu in "${archs[@]}"; do
    swiftc -O -module-cache-path "${PF_MODULE_CACHE:-$tmp/cache}" -target "$cpu-apple-macosx12.0" packaging/macos/main.swift -o "$tmp/$cpu"
done
lipo -create "$tmp/x86_64" "$tmp/arm64" -output "$contents/MacOS/Politifighter"
codesign --force --sign - --timestamp=none "$app"
codesign --verify --strict --verbose "$app"
"$contents/MacOS/Politifighter" --self-test
ditto -c -k --sequesterRsrc --keepParent "$app" "$tmp/Politifighter-macOS.zip"
if [[ -d builds/Politifighter.app ]]; then
    mv builds/Politifighter.app "$tmp/previous.app"
fi
mv "$app" builds/
mv "$tmp/Politifighter-macOS.zip" builds/
lipo -archs builds/Politifighter.app/Contents/MacOS/Politifighter
