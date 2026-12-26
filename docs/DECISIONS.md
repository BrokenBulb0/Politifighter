# Decisiones técnicas

## 01 · Motor y verificación

Se mantiene Godot 4.4.1 con GDScript y el renderizador de compatibilidad. Alternativas consideradas fueron un motor web exclusivo y dos implementaciones independientes de las reglas. El primer enfoque sacrificaría la exportación nativa, el segundo duplicaría el balance y las pruebas. Se eligió publicar también un destino web ligero que traduce durante la compilación un subconjunto deliberadamente limitado de los mismos módulos GDScript. El adaptador web sin dependencias permite pruebas locales con Node y distribución sin WebAssembly. Esta decisión es reversible. El proyecto Godot funciona a partir de los archivos fuente, sin ejecutar Python para cada partida.

## 02 · Alcance del laboratorio

El kit no incluye material visual aportado de los políticos. Los personajes jugables son autómatas originales e independientes. Se preservan las 71 fichas editoriales. El arte del laboratorio no cuenta para la aprobación de ningún líder. La validación visual de figuras públicas requiere material que aporte el propietario y pruebas independientes.
