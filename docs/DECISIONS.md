# Decisiones técnicas

## 01 · Motor y verificación

Se mantiene Godot 4.4.1 con GDScript y el renderizador de compatibilidad. Alternativas consideradas fueron un motor web exclusivo y dos implementaciones independientes de las reglas. El primer enfoque sacrificaría la exportación nativa, el segundo duplicaría el balance y las pruebas. Se eligió publicar también un destino web ligero que traduce durante la compilación un subconjunto deliberadamente limitado de los mismos módulos GDScript. El adaptador web sin dependencias permite pruebas locales con Node y distribución sin WebAssembly. Esta decisión es reversible. El proyecto Godot funciona a partir de los archivos fuente, sin ejecutar Python para cada partida.

## 02 · Personajes y efectos

Cada político del primer lote tiene dos ilustraciones estáticas originales. Se retiraron los primeros prototipos de autómatas y después se probaron dos campos de energía. La plaza actual muestra un luchador mecánico distinto por cada político, con 16 poses corporales originales y contacto anclado al fotograma activo. La obra mantiene separadas la capa de retratos y la simulación. La animación de figuras públicas requiere material visual que aporte el usuario. La prueba de reconocimiento sin los nombres sigue abierta.

## 03 · Entrada común

El teclado, el mando y la pantalla producen las mismas órdenes en cada paso. Los perfiles cambian cómo se codifica una secuencia. El coste, el daño, las ventanas y la recuperación están en el libro de técnicas. Un toque rápido se conserva hasta la lectura siguiente. Una interrupción vacía la entrada y deja la partida en pausa hasta la confirmación del jugador.

## 04 · Repetición y práctica

El historial guarda tramos de comandos y semillas para reproducir un duelo sin grabar vídeo. Si la revisión de las reglas es incompatible, se conserva el resultado. El ensayo de una técnica aparta la partida en pausa y crea una independiente. La demostración se resuelve por colisiones reales. En las siete técnicas de respuesta o antiaéreas se barre un ciclo completo para contrastar la ayuda visual con el intervalo efectivo.

## 05 · Distribución y caché

Las imágenes originales se conservan como PNG. La PWA publicada y el HTML descargable de CI emplean WebP sin pérdida. Solo se adopta cada versión si al decodificar coinciden el tamaño, la transparencia y cada color visible. El trabajador de servicio compara los recursos con el manifiesto, reutiliza los anteriores que siguen vigentes y conserva la caché actual si falla un recurso nuevo.

## 06 · Verificación en móvil

Se usan Android 14 x86_64 sobre Mesa y la aplicación WebKit del simulador de iPhone. Las comprobaciones cubren la selección, el combate y la pausa. El emulador recibe la entrada del sistema y verifica también la vuelta tras HOME. En iOS se usan punteros sintéticos en la vista web. Para acreditar ergonomía, vibración, latencia y consumo se mantienen pruebas separadas en dispositivos reales.

## 28 de diciembre · Referencias y participantes

Se mantiene Godot 4 con el destino portátil de reglas compartidas. La ampliación regional conserva la división entre arte editorial y simulación. Un retrato visible en prensa aporta referencias de época y forma. Los archivos de investigación se separan de los recursos distribuidos. Para las figuras públicas animadas aún hace falta material visual proporcionado por el usuario. No se ha certificado ningún parecido ni se han incorporado voces simuladas.
