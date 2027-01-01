"""Compile the portable target, a relative PWA and an offline, self-contained HTML."""
from pathlib import Path
import base64
import hashlib
import json
import os
import shutil
import subprocess
import wave
from portable import ROOT, compile_game
import portraits

FIGHTERS = json.loads((ROOT / "data/league.json").read_text(encoding="utf8"))["kits"]
ART = {kit["id"]: f"assets/fighters/{kit['roster_id']}/portrait.png" for kit in FIGHTERS[:4]}
PORTRAITS = json.loads((ROOT / "data/atlas.json").read_text(encoding="utf8"))
for kit in FIGHTERS[4:]:
    sheet = PORTRAITS[kit["id"]]["sheet"]
    ART[sheet] = "assets/fighters/sur/" + sheet + ".png"
    body = PORTRAITS[kit["id"]]["stance"]
    ART[body] = "assets/fighters/sur/" + body + ".png"
ART.update({f"ultimas{i}": f"assets/fx/ultimas{i}.png" for i in range(7)})
ART.update({"actor-"+kit["id"]: f"assets/fighters/{kit['roster_id']}/combate.png" for kit in FIGHTERS})
ART["gritos"] = "assets/fx/gritos.png"
ART["editions"] = "assets/ui/editions.png"
ART["grapples"] = "assets/fx/grapples.png"
ART["strokes"] = "assets/fx/strokes.png"
ART["impact"] = "assets/fx/impact.png"
ART["techniques"] = "assets/fx/techniques.png"
ART.update({"duel-"+kit["id"]: f"assets/fighters/{kit['roster_id']}/duel.png" for kit in FIGHTERS[:4]})
ART["broadcast"] = "assets/stages/broadcast.png"
ART["finales"] = "assets/fx/finales.png"
ART["sparks"] = "assets/fx/sparks.png"
ART["plaza-life"] = "assets/stages/plaza-life.png"
ART["guayaquil"] = "assets/stages/ecu/guayaquil.png"
ART["obelisco"] = "assets/stages/arg/obelisco.png"
ART["lima"] = "assets/stages/per/lima.png"
ART["brasilia"] = "assets/stages/bra/brasilia.png"
for stage in ["santiago","valparaiso","montevideo","colonia","lapaz","sucre","rio","cusco","bogota","cartagena","caracas","maracaibo","asuncion","encarnacion","georgetown","newamsterdam","paramaribo","nickerie"]:
    ART[stage] = f"assets/stages/sur/{stage}.png"
ART.update(quito="assets/stages/ecu/quito.png", mayo="assets/stages/arg/mayo.png",
           logo="assets/ui/logo.png", ribbons="assets/ui/ribbons.png")
FONT = "assets/ui/Cabildo.ttf"
ICONS = [f"assets/ui/install/icon-{size}.png" for size in (180,192,512)]
BUILD = ROOT / "builds"
DEST = BUILD / "web"


def distribution_art():
    if os.environ.get("PF_WEBP") != "1":
        return ART
    subprocess.run(["node", str(ROOT/"tools/pack_art.cjs")],
                   input=json.dumps(list(ART.values())), text=True, check=True)
    return {name: str(Path(file).with_suffix(".webp")) for name, file in ART.items()}


def source(path):
    return (BUILD/"packed" if path.endswith(".webp") else ROOT) / path


def embed(path):
    mime = {"webp":"image/webp","png":"image/png","mp3":"audio/mpeg","wav":"audio/wav","ttf":"font/ttf"}[path.split(".")[-1]]
    return "data:"+mime+";base64,"+base64.b64encode(source(path).read_bytes()).decode()


def feedback():
    cues = {}
    for sound in sorted((ROOT / "assets/audio/sfx").glob("*.wav")):
        with wave.open(str(sound)) as f:
            assert f.getnchannels() == 1 and f.getsampwidth() in (1,2) and f.getframerate() == 22050
            data = f.readframes(f.getnframes())
            if f.getsampwidth() == 1:
                # Shift unsigned PCM8 to signed PCM16 little endian.
                converted = bytearray(2*len(data))
                converted[1::2] = bytes(b ^ 128 for b in data)
                data = bytes(converted)
            cues[sound.stem] = base64.b64encode(data).decode()
    recorded = json.loads((ROOT / "references/voice.json").read_text())
    assert len(cues) == 33 + sum(len(k["specials"]) for k in FIGHTERS) + len(recorded)
    for speaker, clip in recorded.items():
        kit = next(k for k in FIGHTERS if k["id"] == speaker)
        assert kit["voice"] == clip["sample"] and kit["voice"] in cues
        assert kit["phrase"] == clip["phrase"]
    return cues


def bundle(script, tracks, art, offline=False):
    def asset(path):
        return embed(path) if offline else path
    package = {"typeface": asset(FONT), "images": {k:asset(p) for k,p in art.items()},
               "tracks": {k:asset(p) for k,p in tracks.items()}, "effects": feedback()}
    for name in ("league","atlas"):
        package[name] = json.loads((ROOT / f"data/{name}.json").read_text(encoding="utf8"))
    package["atlas"]["recordings"] = json.loads((ROOT / "data/recordings.json").read_text(encoding="utf8"))
    package["atlas"]["motions"] = json.loads((ROOT / "data/motions.json").read_text(encoding="utf8"))
    package["atlas"]["actors"] = json.loads((ROOT / "data/actors.json").read_text(encoding="utf8"))
    # A room is only meaningful if the rules and move book agree exactly.
    rules = script.encode() + (ROOT/"data/league.json").read_bytes()
    # The deployed service accepts six slots. Each page is a separate match
    # configuration, negotiated before either participant can take the guest seat.
    package["roomRules"] = [hashlib.sha256(rules + bytes([page])).hexdigest()[:16] for page in range(12)]
    package["rules"] = package["roomRules"][0]
    return script + "\nglobalThis.PF_ASSETS=" + json.dumps(package,ensure_ascii=False,separators=(",",":")) + ";\n"


def publish_text(dest, text):
    # Native packaging and the offline QA reader can overlap on a worktree.
    # Never expose a truncated script or a half-written standalone document.
    temp = dest.with_name(f".{dest.name}.{os.getpid()}.tmp")
    try:
        temp.write_text(text, encoding="utf8")
        os.replace(temp, dest)
    finally:
        temp.unlink(missing_ok=True)


def build():
    script = compile_game()
    tracks = {}
    for name in ["menu","vals","title","victory","quito","andes","mayo","arrabal","guayaquil","rio","obelisco","villera","lima","selva","brasilia","samba","cueca","puerto","candombe","milonga","caporales","bailecito","ipanema","vallenato","costena","joropo","gaita","polca","guarania","calypso","chutney","kaseko","kawina","maipo","pacifico","barrio","orilla","cumbre","patio","carioca","piedra","sabana","muralla","llanos","lago","lapacho","parana","demerara","berbice","rivier","nickerie","cana","canb","usaa","usab","mexa","mexb","blza","blzb","cria","crib","slva","slvb","gtma","gtmb","hnda","hndb","nica","nicb","pana","panb","atga","atgb","bhsa","bhsb","brba","brbb","cuba","cubb","dmaa","dmab","doma","domb","grda","grdb","htia","htib","jama","jamb","knaa","knab","lcaa","lcab","vcta","vctb","ttoa","ttob"]:
        for ext in ("mp3","wav"):
            asset = "assets/audio/music/" + name + "." + ext
            if (ROOT / asset).exists():
                tracks[name] = asset
                break
    DEST.mkdir(parents=True,exist_ok=True)
    art = distribution_art()
    # Remove only the known alternate encodings from a previous local build.
    for name, png in ART.items():
        webp = str(Path(png).with_suffix(".webp"))
        (DEST / (webp if art[name] == png else png)).unlink(missing_ok=True)
    for path in list(art.values())+list(tracks.values())+ICONS+[FONT]:
        (DEST/path).parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(source(path), DEST/path)
    for path in ("index.html","app.webmanifest"):
        shutil.copyfile(ROOT/"web"/path,DEST/path)
    (DEST/"referencias").mkdir(exist_ok=True)
    publish_text(DEST/"referencias/index.html", portraits.public(art))
    runtime = "\n".join((ROOT/"web"/file).read_text(encoding="utf8") for file in ("textures.js","rooms.js","runtime.js"))
    publish_text(DEST/"runtime.js", runtime)
    publish_text(DEST/"bundle.js", bundle(script,tracks,art))
    (DEST/".nojekyll").touch()
    paths = sorted(["index.html","referencias/index.html","app.webmanifest","runtime.js","bundle.js",FONT,*ICONS,*art.values(),*tracks.values()])
    hashes = {p:hashlib.sha256((DEST/p).read_bytes()).hexdigest() for p in paths}
    encoded = json.dumps(hashes, separators=(",", ":"))
    checksum = hashlib.sha256(encoded.encode())
    service = (ROOT/"web/sw.js").read_text(encoding="utf8")
    checksum.update(service.encode())
    service = service.replace("__BUILD__",checksum.hexdigest()[:16]).replace("__FILES__",json.dumps(paths))
    service = service.replace("__HASHES__", encoded)
    publish_text(DEST/"sw.js", service)
    hashes["sw.js"] = hashlib.sha256(service.encode()).hexdigest()
    # An older installed PWA looks up root scripts ignoring the query string.
    # A fresh navigation path with inline code reaches this revision even when
    # the old service worker is serving matches. Reuse the same art URLs.
    entry = (DEST/"index.html").read_text(encoding="utf8").replace("<head>", '<head>\n  <base href="../">')
    for name in ("bundle.js","runtime.js"):
        contents = (DEST/name).read_text(encoding="utf8").replace("</script","<\\/script")
        entry = entry.replace(f'<script src="{name}"></script>',"<script>"+contents+"</script>")
    (DEST/"jugar").mkdir(exist_ok=True)
    publish_text(DEST/"jugar/index.html",entry)
    hashes["jugar/index.html"] = hashlib.sha256((DEST/"jugar/index.html").read_bytes()).hexdigest()
    release = {"commit":os.environ.get("GITHUB_SHA","local"),
               "art":Path(art["logo"]).suffix.lstrip("."),
               "files":hashes}
    publish_text(DEST/"release.json", json.dumps(release,indent=2)+"\n")
    html = (DEST/"index.html").read_text(encoding="utf8")
    html = "\n".join(line for line in html.splitlines() if "<link rel=" not in line)
    for name, text in [("bundle.js",bundle(script,tracks,art,True)),("runtime.js",(DEST/"runtime.js").read_text(encoding="utf8"))]:
        html = html.replace(f'<script src="{name}"></script>',"<script>"+text.replace("</script","<\\/script")+"</script>")
    artifact = BUILD/"Politifighter.html"
    publish_text(artifact, html)
    print("Web", checksum.hexdigest()[:16], f"{len(paths)} recursos · {len(tracks)} pistas · {artifact.stat().st_size:,} bytes HTML")


if __name__ == "__main__":
    build()
