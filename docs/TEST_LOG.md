# Registro de pruebas

## 26 de diciembre de 2026 · núcleo inicial

- `python3 tools/check_roster.py` comprobó 35 códigos, 71 IDs y tres fichas de Ecuador. La comprobación es estructural.
- Primera ejecución de `node --test tests/combat.cjs` sobre los dos autómatas iniciales. Nueve de once pruebas correctas. En el salto, la separación volvía a 208 cuartos de píxel sin cambiar de lado. En la esquina, el retroceso de un bloqueo preciso empujaba hasta 2922, fuera del límite de 2920.
- Se ajustaron el desplazamiento aéreo y el límite tras el bloqueo. Las once pruebas pasaron en la segunda ejecución, incluidos doce duelos entre CPU. Ejecución portátil en Node, sin certificar todavía el motor nativo.

## Interfaz y empaquetado local

- `python3 tools/feedback.py` creó 15 señales PCM mono de 22.050 Hz. Las dos pistas pedidas a Sound no se han podido transferir al proyecto.
- `python3 tools/build_web.py` generó el HTML autocontenido y el directorio relativo con manifiesto y caché. `node --test tests/application.cjs` pasó seis pruebas, incluidas las siete lecciones con los cuatro estilos y tres perfiles.
- `tools/render.swift` ejecutó la presentación portátil en JavaScriptCore y dibujó sus operaciones en CoreGraphics. Se corrigieron la superposición de la marca con los luchadores, la unión del fondo en formato ancho y el encabezado del súper. Estas imágenes no acreditan el navegador ni la exportación de Godot.
- `bash tools/macos.sh` produjo un binario x86_64 y arm64. La comprobación en el Mac Intel ejecutó 2747 pasos y registró 1–2. Pasaron `codesign --verify --deep --strict` y `unzip -t`. Firma ad hoc, sin notarización. Pendiente prueba con ventana.
