"""Confirm a specific Pages release, not a previous copy served by a CDN."""
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import sys
import time
from urllib.request import urlopen


def fetch(path):
    suffix = "?revision="+sha
    url = root + path + suffix
    with urlopen(url, timeout=25) as response:
        if response.status != 200 or not response.url.startswith(root):
            raise ValueError("Unexpected destination for "+path)
        return response.read()


def check(item):
    path, expected = item
    if ".." in path or ":" in path or path.startswith("/"):
        raise ValueError("Invalid path "+path)
    for attempt in range(4):
        try:
            raw = fetch(path)
            if hashlib.sha256(raw).hexdigest() == expected:
                return
            raise ValueError("Content does not match "+path)
        except (ValueError, OSError):
            if attempt == 3:
                raise
            time.sleep(3+attempt*2)


if __name__=="__main__":
    root = sys.argv[1].rstrip("/")+"/"
    sha = sys.argv[2]
    if not root.startswith("https://"):
        raise ValueError("Expected an HTTPS Pages URL")
    for attempt in range(10):
        try:
            release = json.loads(fetch("release.json"))
            if release["commit"] == sha:
                break
        except (OSError, ValueError, KeyError):
            pass
        time.sleep(5)
    else:
        raise SystemExit("Published revision unavailable")
    files = release["files"]
    art = release.get("art","png")
    if art not in ("png", "webp"):
        raise SystemExit("Unknown image type")
    required = ["index.html","referencias/index.html","app.webmanifest","sw.js","runtime.js","bundle.js",
                "capturas/android-restored.png", "jugar/index.html", "capturas/chromium-room.png", "descargas/Politifighter-offline.zip",
                *["assets/fighters/"+code+"/"+file+"."+art for code in ("arg-1","ecu-1","ecu-2","ecu-3") for file in ("portrait","duel")]]
    countries = "arg bol bra chl col ecu guy pry per sur ury ven".split()
    required.extend(f"assets/fighters/{country}-{i}/combate.{art}"
                    for country in countries for i in range(1, 4 if country == "ecu" else 3))
    required.extend(f"assets/audio/music/{track}.mp3" for track in ["menu","vals","title","victory","quito","andes","mayo","arrabal","guayaquil","rio","obelisco","villera","lima","selva","brasilia","samba","cueca","puerto","candombe","milonga","caporales","bailecito","ipanema","vallenato","costena","joropo","gaita","polca","guarania","calypso","chutney","kaseko","kawina","maipo","pacifico","barrio","orilla","cumbre","patio","carioca","piedra","sabana","muralla","llanos","lago","lapacho","parana","demerara","berbice","rivier","nickerie","cana","canb","usaa","usab","mexa","mexb","blza","blzb","cria","crib","slva","slvb","gtma","gtmb","hnda","hndb","nica","nicb","pana","panb","atga","atgb","bhsa","bhsb","brba","brbb","cuba","cubb","dmaa","dmab","doma","domb","grda","grdb","htia","htib","jama","jamb","knaa","knab","lcaa","lcab","vcta","vctb","ttoa","ttob"])
    required.extend(f"assets/stages/{scene}.{art}" for scene in ("ecu/quito","arg/mayo","ecu/guayaquil","arg/obelisco","per/lima","bra/brasilia"))
    required.extend(f"assets/stages/sur/{scene}.{art}" for scene in ["santiago", "valparaiso", "montevideo", "colonia", "lapaz", "sucre", "rio", "cusco", "bogota", "cartagena", "caracas", "maracaibo", "asuncion", "encarnacion", "georgetown", "newamsterdam", "paramaribo", "nickerie"])
    required.extend(["capturas/godot-mayo.png", "capturas/godot-impact.png", "capturas/godot-fight.png", "capturas/duelos.mp4", f"assets/fx/gritos.{art}"])
    if release.get("ios_captures"):
        required.extend("capturas/ios-"+key+".png" for key in ("home","fight","pause"))
    if any("constructs/" in path for path in files):
        raise SystemExit("Obsolete fighter art in the public build")
    if not all(s in files for s in required):
        raise SystemExit("Incomplete release")
    with ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(check, files.items()))
    print("Verified",len(files),"files from",sha,"at",root)
