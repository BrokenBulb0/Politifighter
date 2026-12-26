"""Compile the portable target, a relative PWA and an offline, self-contained HTML."""
from pathlib import Path
import base64
import hashlib
import json
import os
import shutil
import wave
from portable import ROOT, compile_game

FIGHTERS = json.loads((ROOT / "data/league.json").read_text(encoding="utf8"))["kits"]
ART = {kit["id"]: f"assets/fighters/{kit['roster_id']}/portrait.png" for kit in FIGHTERS}
ART["relics"] = "assets/fx/relics.png"
ART["broadcast"] = "assets/stages/broadcast.png"
ART["finales"] = "assets/fx/finales.png"
ART["sparks"] = "assets/fx/sparks.png"
ART["plaza-life"] = "assets/stages/plaza-life.png"
ART.update(quito="assets/stages/ecu/quito.png", mayo="assets/stages/arg/mayo.png",
           logo="assets/ui/logo.png")
FONT = "assets/ui/Cabildo.ttf"
ICONS = [f"assets/ui/install/icon-{size}.png" for size in (180,192,512)]
BUILD = ROOT / "builds"
DEST = BUILD / "web"


def embed(path):
    mime = {"png":"image/png","mp3":"audio/mpeg","wav":"audio/wav","ttf":"font/ttf"}[path.split(".")[-1]]
    return "data:"+mime+";base64,"+base64.b64encode((ROOT / path).read_bytes()).decode()


def feedback():
    cues = {}
    for sound in sorted((ROOT / "assets/audio/sfx").glob("*.wav")):
        with wave.open(str(sound)) as f:
            assert f.getnchannels() == f.getsampwidth() == 1 and f.getframerate() == 22050
            cues[sound.stem] = base64.b64encode(f.readframes(f.getnframes())).decode()
    assert len(cues) >= 15
    return cues


def bundle(script, tracks, offline=False):
    def asset(path):
        return embed(path) if offline else path
    package = {"typeface": asset(FONT), "images": {k:asset(p) for k,p in ART.items()},
               "tracks": {k:asset(p) for k,p in tracks.items()}, "effects": feedback()}
    for name in ("league","atlas"):
        package[name] = json.loads((ROOT / f"data/{name}.json").read_text(encoding="utf8"))
    return script + "\nglobalThis.PF_ASSETS=" + json.dumps(package,ensure_ascii=False,separators=(",",":")) + ";\n"


def build():
    script = compile_game()
    tracks = {}
    for num, name in enumerate(("quito","mayo")):
        for ext in ("mp3","wav"):
            asset = "assets/audio/music/" + name + "." + ext
            if (ROOT / asset).exists():
                tracks[num] = asset
                break
    DEST.mkdir(parents=True,exist_ok=True)
    for path in list(ART.values())+list(tracks.values())+ICONS+[FONT]:
        (DEST/path).parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(ROOT/path, DEST/path)
    for path in ("index.html","runtime.js","app.webmanifest"):
        shutil.copyfile(ROOT/"web"/path,DEST/path)
    (DEST/"bundle.js").write_text(bundle(script,tracks),encoding="utf8")
    (DEST/".nojekyll").touch()
    paths = sorted(["index.html","app.webmanifest","runtime.js","bundle.js",FONT,*ICONS,*ART.values(),*tracks.values()])
    checksum = hashlib.sha256()
    for path in paths:
        checksum.update((DEST/path).read_bytes())
    service = (ROOT/"web/sw.js").read_text(encoding="utf8")
    checksum.update(service.encode())
    service = service.replace("__BUILD__",checksum.hexdigest()[:16]).replace("__FILES__",json.dumps(paths))
    (DEST/"sw.js").write_text(service,encoding="utf8")
    release = {"commit":os.environ.get("GITHUB_SHA","local"),
               "files":{p:hashlib.sha256((DEST/p).read_bytes()).hexdigest() for p in paths+["sw.js"]}}
    (DEST/"release.json").write_text(json.dumps(release,indent=2)+"\n",encoding="utf8")
    html = (DEST/"index.html").read_text(encoding="utf8")
    html = "\n".join(line for line in html.splitlines() if "<link rel=" not in line)
    for name, text in [("bundle.js",bundle(script,tracks,True)),("runtime.js",(DEST/"runtime.js").read_text(encoding="utf8"))]:
        html = html.replace(f'<script src="{name}"></script>',"<script>"+text.replace("</script","<\\/script")+"</script>")
    artifact = BUILD/"Politifighter.html"
    artifact.write_text(html,encoding="utf8")
    print("Web", checksum.hexdigest()[:16], f"{len(paths)} recursos · {len(tracks)} pistas · {artifact.stat().st_size:,} bytes HTML")


if __name__ == "__main__":
    build()
