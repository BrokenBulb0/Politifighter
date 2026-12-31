"""Publish the CI screenshots separately. These paths stay outside the game precache."""
from pathlib import Path
import hashlib
import html
import json
import os
import shutil
import struct
import zipfile

WEB = Path("builds/web")
SHOTS = WEB / "capturas"
SOURCE = Path("builds/frames")
LABELS = {
    "godot-home": "Menú principal",
    "godot-arenas": "Los seis escenarios",
    "godot-ko": "K.O. en cámara lenta",
    "godot-guayaquil": "Malecón de Guayaquil",
    "godot-obelisco": "Obelisco de Buenos Aires",
    "godot-lima": "Plaza Mayor de Lima",
    "godot-mayo": "Abdalá Bucaram contra Javier Milei · Plaza de Mayo",
    "godot-impact": "Puño medio de Bucaram · contacto",
    "godot-correa": "Rafael Correa contra Lenín Moreno · Influjo psíquico",
    "godot-brasil": "Lula da Silva contra Jair Bolsonaro en Brasilia",
    "chromium-region": "Selección de presidentes · pantalla táctil",
    "chromium-archivo": "Archivo visual · fuentes por país",
    "godot-sur": "Sudamérica · 25 presidentes de los doce países",
    "godot-mujica": "Uruguay · poderes de Mujica y Vázquez",
    "godot-bachelet": "Michelle Bachelet · técnicas",
    "godot-profiles": "Reconocimiento sin nombre ni país",
    "godot-caracas": "Entrenamiento · poderes de Maduro y Chávez",
    "godot-fight": "Bucaram y Milei en Quito",
    "godot-mind": "Poderes de Correa y Moreno en Buenos Aires",
    "godot-ready": "Milei frente a Bucaram · previa del combate",
    "godot-coach": "Ayuda de alcance y encadenamiento",
    "godot-select": "Selección",
    "godot-grip0": "Bucaram · Lazo de tarima",
    "godot-grip1": "Milei · Cadena de valor",
    "godot-grip2": "Correa · Órbita mental",
    "godot-grip3": "Moreno · Pinza hidráulica",
    "godot-books": "Historia · las 25 biografías",
    "godot-chapter": "Historia · primera página de la ruta de Correa",
    "godot-quest": "Historia · reto opcional de poder",
    "godot-lab": "Datos de entrenamiento",
    "godot-powers": "Poderes",
    "godot-voices": "Archivo sonoro · voz de Correa",
    "godot-wave": "¡Y ahora!",
    "godot-storm": "Tormenta de motosierra energética",
    "godot-discharge": "Influjo psíquico · descarga",
    "godot-platform": "Protocolo Presidencial X",
}
LABELS.update({
    "chromium-lobby": "Sala privada · Selección en el navegador",
    "chromium-room": "Sala privada · poderes de Correa y Moreno en dos navegadores",
    "android-home": "Android · Inicio",
    "ios-home": "iOS · Inicio",
    "android-fight": "Android · Entrenamiento en Godot",
    "ios-fight": "iOS · Entrenamiento en WebKit",
    "android-pause": "Android · Pausa",
    "ios-pause": "iOS · Pausa",
    "android-restored": "Android · Regreso desde la pantalla de inicio",
})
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
header p,small{color:#c8cee5}nav{display:flex;flex-wrap:wrap;gap:10px;margin:1em 0}
nav a{display:inline-block;color:#0d1028;background:#74f7ed;padding:.65em 1em;text-decoration:none;border-radius:.2em}
nav a:first-child{background:#ffda44}nav a:hover,nav a:focus-visible{background:#fff9e4}
code{overflow-wrap:anywhere;font-size:.92em}
section{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,460px),1fr));gap:22px}
video{max-width:100%;width:960px;background:#111736;border-radius:.4rem}
figcaption,summary{font-weight:750}summary{cursor:pointer;padding:14px 0;color:#74f7ed}
table{border-collapse:collapse;font-variant-numeric:tabular-nums;font-size:clamp(.7rem,2vw,1rem)}
td,th{padding:4px clamp(3px,1vw,15px);text-align:right;border-bottom:1px solid #38416d}
td:first-child,th:first-child{text-align:left}
figure{margin:0}img{display:block;width:100%;border:1px solid #38416d}figcaption{margin-top:.5rem;display:flex;gap:1em;justify-content:space-between}
</style>
<header><a href="../">‹ Volver al juego</a><h1>POLITIFIGHTER</h1>
<p>Capturas de la versión publicada. Abre una imagen para verla en su resolución original.
Los controles se probaron en el emulador de Android 14 y en Chromium y WebKit a tres tamaños. Falta validar el juego en teléfonos físicos.</p>
"""

def main():
    revision = os.environ["GITHUB_SHA"]
    release = json.loads((WEB / "release.json").read_text())
    if release["commit"] != revision:
        raise ValueError("Captures and runtime must match")
    SHOTS.mkdir(exist_ok=True)
    # Only include complete simulator captures from this very run. The Apple
    # validation remains mandatory for its packages and reports independently.
    ios_status = SOURCE / "ios" / "result.txt"
    ios_ok = ios_status.is_file() and ios_status.read_text().strip() == "ok"
    labels = {key:value for key,value in LABELS.items() if ios_ok or not key.startswith("ios-")}
    release["ios_captures"] = ios_ok
    lines = [HEADER, f'<a href="https://github.com/BrokenBulb0/Politifighter/commit/{revision}">Versión {revision[:7]}</a></header>']
    if not ios_ok:
        run = int(os.environ.get("GITHUB_RUN_ID", "0"))
        lines.append(f'<p>Las pruebas de iPhone se publican por separado en <a href="https://github.com/BrokenBulb0/Politifighter/actions/runs/{run}">GitHub Actions · control-iOS</a>.</p>')
    # Never publish the instrumentation, ADB traces or app containers.
    public = WEB / "descargas"
    public.mkdir(exist_ok=True)
    src = Path("builds/Politifighter.html")
    if src.stat().st_size < 10_000_000:
        raise ValueError("Expected the complete self-contained game")
    standalone = public / "Politifighter-offline.zip"
    with zipfile.ZipFile(standalone, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as archive:
        archive.write(src, src.name)
    with zipfile.ZipFile(standalone) as archive:
        if archive.namelist() != [src.name] or archive.read(src.name) != src.read_bytes():
            raise ValueError("Bad standalone build")
    digest = hashlib.sha256(standalone.read_bytes()).hexdigest()
    release["files"]["descargas/"+standalone.name] = digest
    lines.append(f"""<nav aria-label="Jugar">
<a href="../descargas/{standalone.name}" download>Descargar para jugar sin conexión · {standalone.stat().st_size / 1e6:.1f} MB</a>
<a href="../jugar/?combate=bucaram-mayo">Bucaram contra Milei</a><a href="../jugar/?presidentes">25 luchadores</a><a href="../referencias/">Archivo visual</a>
<a href="../jugar/?vs=correa-moreno-quito">Correa contra Moreno</a><a href="../jugar/?combate=mayo">Combatir en Buenos Aires</a>
<a href="../?sala">Crear sala privada</a><a href="../?controles">Probar controles</a>
<a href="../jugar/?duelo=quito">Entrenar en Quito</a><a href="../jugar/?duelo=bucaram-mayo">Entrenar en Buenos Aires</a>
<a href="../?voces">Archivo sonoro</a><a href="../jugar/?historia">Historia</a><a href="../jugar/?prueba=combate">Reconocer luchadores</a><a href="../?prueba=duelo">Reconocer perfiles</a><a href="../?prueba=rostros">Reconocer retratos</a></nav>
<nav aria-label="Agarres">
<a href="../?ensayo=bucaram-6">Aprender el agarre</a><a href="../?ensayo=milei-7">Cambiar de lado</a>
<a href="../?ensayo=moreno-8">Practicar el escape</a></nav>
<details><summary>Cómo abrir el ZIP en tu ordenador</summary>
<p>Descomprime el ZIP y abre Politifighter.html con el navegador. Las imágenes, las reglas y los efectos están incluidos.
En móvil puedes abrir el juego en línea una vez y añadirlo a tu pantalla de inicio.</p>
<p>SHA-256 del ZIP<br><code>{digest}</code></p></details>
<h2>Ensayar un ataque definitivo</h2><nav aria-label="Ensayos">
<a href="../?ensayo=bucaram-5">Bucaram</a><a href="../?ensayo=milei-5">Milei</a>
<a href="../?ensayo=correa-5">Correa</a><a href="../?ensayo=moreno-5">Moreno</a></nav>""")
    video = Path("docs/media/duelos.mp4")
    if video.stat().st_size < 1000000:
        raise ValueError("Missing showcase")
    shutil.copyfile(video,SHOTS/"duelos.mp4")
    lines.append("""<h2>Dos plazas · 30 segundos</h2>
<video controls preload="none" playsinline poster="godot-fight.png" aria-label="Partidas de muestra de POLITIFIGHTER">
<source src="duelos.mp4" type="video/mp4"></video>
<p>Bucaram y Milei en Quito. A los 15 segundos, intercambian lados en Buenos Aires.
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
    for engines, title in [(("android", "ios"), "Android 14 e iPhone · entornos virtuales" if ios_ok else "Android 14 · emulador"),
                           (("godot",), "Godot 4.4.1 · Linux"), (("chromium","webkit"), "Navegadores")]:
        lines.append(f"<h2>{title}</h2><section>")
        for key, caption in labels.items():
            engine, suffix = key.split("-",1)
            if engine not in engines:
                continue
            name = key+".png"
            path = SOURCE / engine / name if engine in ("android","ios") else SOURCE / name
            with path.open("rb") as source:
                header = source.read(24)
            if header[:8] != b"\x89PNG\r\n\x1a\n" or path.stat().st_size < 10000:
                raise ValueError(f"Missing image {name}")
            w,h = struct.unpack(">II",header[16:24])
            if engine in ("android", "ios"):
                valid = w > h and h >= 360
            elif engine == "godot":
                valid = (w,h) == (1280,720)
            elif suffix in ("region","archivo"):
                valid = (w,h) == ((667,375) if suffix == "region" else (1280,720))
            elif suffix in ("lobby","room"):
                valid = (w,h) == ((844,390) if suffix == "lobby" else (667,375))
            else:
                valid = int(suffix) == w and {667:375,844:390,1280:720}[w] == h
            if not valid:
                raise ValueError(f"Unexpected resolution of {name}")
            shutil.copyfile(path, SHOTS / name)
            cap = html.escape(caption)
            lines.append(f'<figure><a href="{name}"><img src="{name}" alt="{cap}" width="{w}" height="{h}" style="height:auto" loading="lazy"></a><figcaption>{cap}<small>{w}×{h}</small></figcaption></figure>')
        lines.append("</section>")
    (SHOTS/"index.html").write_text("\n".join(lines)+"\n</html>\n",encoding="utf8")
    # Verify every published frame against the artifact from this run.
    for name in ("index.html", "duelos.mp4", *(key+".png" for key in labels)):
        release["files"]["capturas/"+name] = hashlib.sha256((SHOTS / name).read_bytes()).hexdigest()
    (WEB / "release.json").write_text(json.dumps(release,indent=2)+"\n",encoding="utf8")
    print(f"{len(labels)} screenshots for {revision[:7]}")

if __name__ == "__main__":
    main()
