"""Collect and verify local development builds. No signing credentials or uploads."""
from pathlib import Path
import argparse
import hashlib
import html
import json
import os
import subprocess
import tarfile
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "builds"
BASE = "Politifighter"
INDEX = OUT / "packages.json"
FILES = {
    "Politifighter.html": ("Jugar sin conexión", "HTML autónomo para abrir en el navegador."),
    "Politifighter-PWA.zip": ("Web instalable", "Servir el contenido en HTTPS. Rutas relativas."),
    "Politifighter-Windows.zip": ("Windows", "Godot · x86-64. Descomprimir y abrir el EXE."),
    "Politifighter-Linux.tar.gz": ("Linux", "Godot · x86-64. El archivo conserva el permiso de ejecución."),
    "native/mac/Politifighter.zip": ("macOS · Godot", "Exportación de escritorio universal para pruebas."),
    "Politifighter-macOS.zip": ("macOS · WebKit", "Intel y Apple Silicon. Firma local, sin notarización."),
    "native/android/Politifighter.apk": ("Android · APK", "ARMv7 y ARM64. Firmado para depuración."),
    "native/android/Politifighter-debug-unsigned.aab": ("Android · AAB", "Paquete de comprobación sin firma de publicación."),
    "ios/Politifighter-simulator.zip": ("iOS · Simulador", "Aplicación para el simulador de Xcode."),
    "ios/Politifighter-device-unsigned.zip": ("iOS · Dispositivo", "ARM64 sin firma. Requiere firma y perfil del propietario."),
    "Politifighter-Godot-Web.zip": ("Web · Godot", "Exportación WebAssembly para servir por HTTP o HTTPS."),
    "Politifighter-source.zip": ("Código y recursos", "Contenido del commit, con la documentación y las pruebas."),
    "Politifighter.bundle": ("Historial de Git", "Repositorio local para clonar con git clone Politifighter.bundle Politifighter."),
}


def git(*args):
    return subprocess.run(["git", *map(str,args)], cwd=ROOT, capture_output=True,
                          text=True, check=True).stdout.strip()


def sha(path):
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for chunk in iter(lambda:source.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def archive(path,root,items):
    with zipfile.ZipFile(path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as package:
        for name in sorted(items):
            asset = root / name
            if asset.is_symlink() or not asset.is_file() or not asset.resolve().is_relative_to(root.resolve()):
                raise ValueError(f"Not a regular asset {name}")
            package.write(asset,name)


def check_archive(path):
    if path.name.endswith(".tar.gz"):
        with tarfile.open(path, "r:gz") as tar:
            names = tar.getnames()
            if names != [BASE+".x86_64"] or tar.getmembers()[0].mode & 0o111 == 0:
                raise ValueError("Invalid Linux distribution")
    if path.suffix in (".zip",".apk",".aab"):
        with zipfile.ZipFile(path) as z:
            bad = z.testzip()
            if bad or not z.namelist():
                raise ValueError(f"Invalid ZIP {path} {bad}")
            for entry in z.namelist():
                if Path(entry).is_absolute() or ".." in Path(entry).parts:
                    raise ValueError(f"Invalid path {entry}")
                if entry.lower().endswith((".keystore",".p12",".mobileprovision",".jks",".env")):
                    raise ValueError(f"Unexpected sensitive file {entry}")


def report(info):
    cards=[]
    for path,entry in info["packages"].items():
        label,hint=FILES[path]
        cards.append(f"""<article><a href="{path}">{html.escape(label)}</a>
        <span>{entry['bytes']/1e6:.1f} MB</span>
        <p>{html.escape(hint)}</p><details><summary>SHA-256</summary>
        <code>{entry['sha256']}</code></details></article>""")
    rev=info["commit"]
    return f"""<!doctype html><html lang="es"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>POLITIFIGHTER · Paquetes locales</title><style>
*{{box-sizing:border-box}}body{{margin:auto;padding:4vw;max-width:1210px;background:#0d1028;color:#fff8df;font:16px/1.48 system-ui}}
h1{{font-size:clamp(28px,6.7vw,75px);font-style:italic;letter-spacing:-.045em;color:#ffda44;line-height:.95;margin:14px 0 8px}}
nav,article{{background:#202447;padding:20px;border-top:3px solid #494d7a}}nav{{display:flex;flex-wrap:wrap;gap:12px;border-color:#ff4933;margin:25px 0}}
nav a{{color:#0d1028;background:#ffda44;padding:12px;text-decoration:none}}a{{font-weight:800;color:#72fafa}}
a:focus-visible,summary:focus-visible{{outline:3px solid #ff4933}}main{{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(290px,100%),1fr));gap:12px}}
summary{{cursor:pointer}}span{{display:block;color:#ffda44}}code{{overflow-wrap:anywhere}}small,summary,footer{{color:#c8cee5}}footer{{margin-top:24px}}
</style><header><small>SESIÓN EXTRAORDINARIA · COMPILACIONES DE DESARROLLO</small><h1>POLITIFIGHTER</h1>
<a href="https://github.com/BrokenBulb0/Politifighter/commit/{rev}">Versión {rev[:8]}</a> · <a href="packages.json">Manifiesto</a>
<nav><a href="Politifighter.html?sudamerica">Elegir poderes invitados</a>
<a href="https://brokenbulb0.github.io/Politifighter/referencias/">Archivo visual</a>
<a href="Politifighter.html?combate=quito">Jugar en Quito</a>
<a href="Politifighter.html?combate=mayo">Jugar en Buenos Aires</a>
<a href="Politifighter.html?controles">Probar controles</a>
<a href="https://brokenbulb0.github.io/Politifighter/">Abrir la web pública</a></nav>
</header><main>{''.join(cards)}</main>
<footer>Bucaram y Milei luchan en Quito y Buenos Aires. Hay 23 repertorios de poderes invitados. Los paquetes son de prueba. Quedan pendientes las firmas de distribución y la validación en dispositivos físicos.</footer></html>
"""


def validate_inputs():
    # A machine with an older set of binaries should never label those as
    # the current revision just because a new HTML was built.
    paths=git("ls-files","--","src","data","scenes","assets","project.godot","export_presets.cfg")
    latest=max((ROOT / name).stat().st_mtime_ns for name in paths.splitlines())
    for name in ("native/windows/Politifighter.exe", "native/linux/Politifighter.x86_64",
                 "native/web/index.pck","native/mac/Politifighter.zip",
                 "native/android/Politifighter.apk","native/android/Politifighter-debug-unsigned.aab"):
        if (OUT/name).stat().st_mtime_ns<latest:
            raise ValueError(f"Rebuild the native export for {name}")
    for name in ("Politifighter-macOS.zip","ios/Politifighter-simulator.zip","ios/Politifighter-device-unsigned.zip"):
        with zipfile.ZipFile(OUT/name) as z:
            runtime=[n for n in z.namelist() if n.endswith("/web/runtime.js") and not n.startswith("__MACOSX/")]
            if len(runtime)!=1 or z.read(runtime[0])!=(OUT/"web/runtime.js").read_bytes():
                raise ValueError(f"Outdated portable code in {name}")
            bundled=z.read(runtime[0].replace("runtime.js","bundle.js"))
            current=(OUT/"web/bundle.js").read_bytes()
            split=b"globalThis.PF_ASSETS="
            if split not in bundled or bundled.split(split,1)[0]!=current.split(split,1)[0]:
                raise ValueError(f"Different GDScript simulation in {name}")


def collect():
    rev=git("rev-parse", "HEAD")
    release=json.loads((OUT/"web/release.json").read_text())
    if release["commit"]!=rev or git("status","--porcelain","--untracked-files=no"):
        raise ValueError("Build the web target from a clean revision with GITHUB_SHA set to HEAD")
    validate_inputs()
    for file,checksum in release["files"].items():
        if sha(OUT/"web"/file)!=checksum:
            raise ValueError("Web output changed "+file)
    with tempfile.TemporaryDirectory(dir=OUT) as folder:
        tmp=Path(folder)
        archive(tmp/"Politifighter-PWA.zip",OUT/"web",[*release["files"],"release.json",".nojekyll"])
        archive(tmp/"Politifighter-Windows.zip",OUT/"native/windows",["Politifighter.exe"])
        wasm=OUT/"native/web"
        archive(tmp/"Politifighter-Godot-Web.zip",wasm,[p.name for p in wasm.glob("index.*")])
        with tarfile.open(tmp/"Politifighter-Linux.tar.gz","w:gz",compresslevel=6) as tar:
            tar.add(OUT/"native/linux/Politifighter.x86_64",arcname="Politifighter.x86_64")
        git("archive","--format=zip","-o",tmp/"Politifighter-source.zip",rev)
        history=tmp/"Politifighter.bundle"
        git("bundle","create",history,"HEAD","refs/heads/main")
        git("bundle","verify",history)
        info={"commit":rev,"packages":{}}
        for filename in FILES:
            staged=tmp/filename
            path=staged if staged.exists() else OUT/filename
            check_archive(path)
            if path.stat().st_size < 1_000_000:
                raise ValueError("Unexpectedly small "+filename)
            info["packages"][filename]={"bytes":path.stat().st_size,"sha256":sha(path)}
        (tmp/INDEX.name).write_text(json.dumps(info,indent=2)+"\n")
        (tmp/"index.html").write_text(report(info),encoding="utf-8")
        for asset in sorted(tmp.iterdir(),key=lambda p:p.name==INDEX.name):
            os.replace(asset,OUT/asset.name)


def verify():
    info=json.loads(INDEX.read_text())
    if set(info["packages"]) != set(FILES):
        raise ValueError("Missing local build")
    for name,item in info["packages"].items():
        file=OUT/name
        if file.stat().st_size!=item["bytes"] or sha(file)!=item["sha256"]:
            raise ValueError("Mismatch "+name)
    if (OUT/"index.html").read_text(encoding="utf-8") != report(info):
        raise ValueError("Index is stale")
    print(f'{len(FILES)} packages checked · {info["commit"][:8]} · {OUT / "index.html"}')


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check",action="store_true",help="Check an existing local set without Git")
    if not parser.parse_args().check:
        collect()
    verify()
