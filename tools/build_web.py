"""Compile the portable target, a relative PWA and an offline, self-contained HTML."""
from pathlib import Path
import base64
import hashlib
import json
import shutil
import wave
from portable import ROOT, compile_game

ART = {key: "assets/automata/" + key + ".png" for key in ("fanfarria", "filo", "quorum", "bastion")}
ART.update({k+"-plus":"assets/automata/"+k+"-plus.png" for k in list(ART)})
ART["sparks"] = "assets/fx/sparks.png"
ART["plaza-life"] = "assets/stages/plaza-life.png"
ART.update(quito="assets/stages/ecu/quito.png", mayo="assets/stages/arg/mayo.png",
           logo="assets/ui/logo.png", icon="assets/ui/icon.png")
BUILD = ROOT / "builds"
DEST = BUILD / "web"


def embed(path):
    mime = {"png":"image/png","mp3":"audio/mpeg","wav":"audio/wav"}[path.split(".")[-1]]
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
    package = {"images": {k:asset(p) for k,p in ART.items()},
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
    for path in list(ART.values())+list(tracks.values()):
        (DEST/path).parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(ROOT/path, DEST/path)
    for path in ("index.html","runtime.js","app.webmanifest"):
        shutil.copyfile(ROOT/"web"/path,DEST/path)
    (DEST/"bundle.js").write_text(bundle(script,tracks),encoding="utf8")
    (DEST/".nojekyll").touch()
    paths = sorted(["index.html","app.webmanifest","runtime.js","bundle.js",*ART.values(),*tracks.values()])
    checksum = hashlib.sha256()
    for path in paths:
        checksum.update((DEST/path).read_bytes())
    service = (ROOT/"web/sw.js").read_text(encoding="utf8")
    checksum.update(service.encode())
    service = service.replace("__BUILD__",checksum.hexdigest()[:16]).replace("__FILES__",json.dumps(paths))
    (DEST/"sw.js").write_text(service,encoding="utf8")
    html = (DEST/"index.html").read_text(encoding="utf8")
    html = "\n".join(line for line in html.splitlines() if "<link rel=" not in line)
    for name, text in [("bundle.js",bundle(script,tracks,True)),("runtime.js",(DEST/"runtime.js").read_text(encoding="utf8"))]:
        html = html.replace(f'<script src="{name}"></script>',"<script>"+text.replace("</script","<\\/script")+"</script>")
    artifact = BUILD/"Politifighter.html"
    artifact.write_text(html,encoding="utf8")
    print("Web", checksum.hexdigest()[:16], f"{len(paths)} recursos · {len(tracks)} pistas · {artifact.stat().st_size:,} bytes HTML")


if __name__ == "__main__":
    build()
