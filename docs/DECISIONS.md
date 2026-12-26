# Decisiones técnicas

## 01 · Motor y verificación

Se mantiene Godot 4.4.1 con GDScript y el renderizador de compatibilidad. Alternativas consideradas fueron un motor web exclusivo y dos implementaciones independientes de las reglas. El primer enfoque sacrificaría la exportación nativa, el segundo duplicaría el balance y las pruebas. Se eligió publicar también un destino web ligero que traduce durante la compilación un subconjunto deliberadamente limitado de los mismos módulos GDScript. El adaptador web sin dependencias permite pruebas locales con Node y distribución sin WebAssembly. Esta decisión es reversible. El proyecto Godot funciona a partir de los archivos fuente, sin ejecutar Python para cada partida.

## 02 · Personajes y efectos

La primera presentación provisional con autómatas se retiró por completo. En el juego se eligen los cuatro políticos del primer lote. Los retratos se ilustraron desde cero como pixel art estático. Las posiciones, colisiones, bloqueos y ataques se aplican a las energías ficticias de cada jugador. La obra mantiene separadas la capa de retratos y la simulación. La animación de figuras públicas requiere material visual que aporte el usuario. La prueba de reconocimiento sin los nombres sigue abierta.
