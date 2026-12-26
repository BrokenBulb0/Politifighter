"""Publish the CI screenshots separately. These paths stay outside the game precache."""
from pathlib import Path
import hashlib
import html
import json
import os
import shutil
import struct

WEB = Path("builds/web")
SHOTS = WEB / "capturas"
SOURCE = Path("builds/frames")
LABELS = {
    "godot-fight": "Bucaram y Milei en Quito",
    "godot-mind": "Correa y Moreno en Buenos Aires",
    "godot-select": "Selección",
    "godot-lab": "Datos de entrenamiento",
    "godot-home": "Portada",
    "godot-gallery": "Galería",
    "godot-wave": "¡Y ahora!",
    "godot-storm": "Tormenta de motosierra energética",
    "godot-discharge": "Influjo psíquico · descarga",
    "godot-platform": "Protocolo Presidencial X",
}
for engine in ("chromium", "webkit"):
    for w in (844, 667, 1280):
        LABELS[f"{engine}-{w}"] = ("WebKit" if engine == "webkit" else "Chromium") + " · Entrenamiento"

HEADER = """<!doctype html>
<html lang="es">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>POLITIFIGHTER · Capturas de juego</title>
<style>
*{box-sizing:border-box}body{margin:0 auto;padding:clamp(16px,4vw,60px);background:#0d1028;color:#fff9e4;max-width:1540px;font:600 1rem/1.45 system-ui,sans-serif}
a{color:#74f7ed;text-underline-offset:.22em}h1,h2{font-weight:1000;font-style:italic;letter-spacing:-.035em;line-height:1}
h1{color:#ffda44;font-size:clamp(2rem,6vw,5rem);margin:.4em 0}
header{border-bottom:4px solid #ff4933;padding-bottom:1rem}
header p,small{color:#c8cee5}section{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,460px),1fr));gap:22px}
video{max-width:100%;width:960px;background:#111736;border-radius:.4rem}
figcaption,summary{font-weight:750}summary{cursor:pointer;padding:14px 0;color:#74f7ed}
table{border-collapse:collapse;font-variant-numeric:tabular-nums;font-size:clamp(.7rem,2vw,1rem)}
td,th{padding:4px clamp(3px,1vw,15px);text-align:right;border-bottom:1px solid #38416d}
td:first-child,th:first-child{text-align:left}
figure{margin:0}img{display:block;width:100%;border:1px solid #38416d}figcaption{margin-top:.5rem;display:flex;gap:1em;justify-content:space-between}
</style>
<header><a href="../">‹ Volver al juego</a><h1>POLITIFIGHTER</h1>
<p>Capturas de la versión publicada. Abre una imagen para verla en su resolución original.
Los navegadores se probaron en ventanas de distintos tamaños. Falta validar el juego en teléfonos físicos.</p>
"""

def main():
    revision = os.environ["GITHUB_SHA"]
    release = json.loads((WEB / "release.json").read_text())
    if release["commit"] != revision:
        raise ValueError("Captures and runtime must match")
    SHOTS.mkdir(exist_ok=True)
    lines = [HEADER, f'<a href="https://github.com/BrokenBulb0/Politifighter/commit/{revision}">Versión {revision[:7]}</a></header>']
    video = Path("docs/media/duelos.mp4")
    if video.stat().st_size < 1000000:
        raise ValueError("Missing showcase")
    shutil.copyfile(video,SHOTS/"duelos.mp4")
    lines.append("""<h2>Dos plazas · 30 segundos</h2>
<video controls preload="none" playsinline poster="godot-fight.png" aria-label="Partidas de muestra de POLITIFIGHTER">
<source src="duelos.mp4" type="video/mp4"></video>
<p>Bucaram y Milei en Quito. A los 15 segundos, Correa y Moreno en Buenos Aires.
<a href="duelos.mp4" download>Descargar el vídeo</a></p>
<p><small>Grabación de muestra con entradas de CPU. El render compartido se ejecutó con JavaScriptCore y CoreGraphics a 30 fotogramas por segundo. Se oyen los efectos del juego.</small></p>""")
    records = json.loads((SOURCE/"timing.json").read_text())
    expected = {(engine,w) for engine in ("chromium","webkit") for w in (844,667,1280)}
    if {(r["engine"],r["width"]) for r in records}!=expected:
        raise ValueError("Incomplete timing results")
    lines.append("""<details><summary>Ritmo de dibujo en el servidor de pruebas</summary>
<p>Se midieron 45 intervalos entre llamadas de dibujo en cada ventana durante el entrenamiento.
La última columna muestra el intervalo por debajo del cual quedó el 95 % de las muestras.
El rendimiento en teléfonos puede variar.</p>
<table><thead><tr><th>Motor</th><th>Ventana</th><th>Tiempo</th><th>Pasos</th><th>Mediana</th><th>P95</th></tr></thead><tbody>""")
    for row in records:
        if row["samples"]!=45 or min(row[k] for k in ("ms","steps","medianMs","p95Ms"))<=0:
            raise ValueError("Invalid timing data")
        name = "WebKit" if row["engine"]=="webkit" else "Chromium"
        lines.append(f'<tr><td>{name}</td><td>{int(row["width"])}×{int(row["height"])}</td>'
                     f'<td>{int(row["ms"])} ms</td><td>{int(row["steps"])}</td>'
                     f'<td>{float(row["medianMs"]):g} ms</td><td>{float(row["p95Ms"]):g} ms</td></tr>')
    lines.append("</tbody></table></details>")
    for native, title in [(True, "Godot 4.4.1 · Linux"), (False, "Navegadores")]:
        lines.append(f"<h2>{title}</h2><section>")
        for key, caption in LABELS.items():
            if key.startswith("godot-") != native:
                continue
            name = key+".png"
            path = SOURCE / name
            with path.open("rb") as source:
                header = source.read(24)
            if header[:8] != b"\x89PNG\r\n\x1a\n" or path.stat().st_size < 10000:
                raise ValueError(f"Missing image {name}")
            w,h = struct.unpack(">II",header[16:24])
            if native and (w,h) != (1280,720) or not native and w != int(key.split("-")[1]):
                raise ValueError(f"Unexpected resolution of {name}")
            shutil.copyfile(path, SHOTS / name)
            cap = html.escape(caption)
            lines.append(f'<figure><a href="{name}"><img src="{name}" alt="{cap}" width="{w}" height="{h}" style="height:auto" loading="lazy"></a><figcaption>{cap}<small>{w}×{h}</small></figcaption></figure>')
        lines.append("</section>")
    (SHOTS/"index.html").write_text("\n".join(lines)+"\n</html>\n",encoding="utf8")
    # Validate the page and two representative captures during promotion.
    for name in ("index.html","godot-fight.png","webkit-844.png","duelos.mp4"):
        release["files"]["capturas/"+name] = hashlib.sha256((SHOTS / name).read_bytes()).hexdigest()
    (WEB / "release.json").write_text(json.dumps(release,indent=2)+"\n",encoding="utf8")
    print(f"{len(LABELS)} screenshots for {revision[:7]}")

if __name__ == "__main__":
    main()
