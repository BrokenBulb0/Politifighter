# Registro de pruebas

## 26 de diciembre de 2026 · núcleo inicial

- `python3 tools/check_roster.py` comprobó 35 códigos, 71 IDs y tres fichas de Ecuador. La comprobación es estructural.
- Primera ejecución de `node --test tests/combat.cjs` sobre los dos autómatas iniciales. Nueve de once pruebas correctas. En el salto, la separación volvía a 208 cuartos de píxel sin cambiar de lado. En la esquina, el retroceso de un bloqueo preciso empujaba hasta 2922, fuera del límite de 2920.
- Se ajustaron el desplazamiento aéreo y el límite tras el bloqueo. Las once pruebas pasaron en la segunda ejecución, incluidos doce duelos entre CPU. Ejecución portátil en Node, sin certificar todavía el motor nativo.
