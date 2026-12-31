# Dirección de arte y sonido

## Imagen de juego

La zona central mide 640×360 unidades. Las barras y los controles respetan el área segura. La plaza se extiende bajo la cámara frontal y la barra de gestos hasta 152 unidades por lado y 80 arriba y abajo. La distribución táctil se puede ampliar hasta 80 unidades por lado dentro de esa zona segura. Se conserva la proporción en pantallas estrechas o altas. La escala uniforme puede ser fraccionaria. Las texturas se dibujan sin suavizado. Se utilizan índigo para el fondo, dorado para J1, turquesa para J2 y rojo para acentos y peligro. La familia Cabildo se diseñó para los títulos, el reloj y los rótulos grandes.

Los [retratos](../references/ROSTROS.md) se recortan para el marcador. Para la selección y la guía se conservan los [diseños de cuerpo entero](../references/DUEL.md). En la plaza, [los atlas de Bucaram y Milei](../references/cels/README.md) incluyen guardias, golpeo, saltos, agarres, reacciones y gestos de fin de ronda. Las ocho expresiones de los dos remates se presentan detrás de los luchadores para conservar las siluetas. La hoja `techniques` aporta dieciséis ilustraciones distintas a los especiales de la guía y del combate. La hoja `finales` da cuatro fases a cada definitivo. En `impact` se concentran los cuatro tiempos del golpe, bloqueo, contraataque y polvo de impulso o aterrizaje. El tamaño del impacto responde a la fuerza del golpe y su orientación se guarda al contacto. El brillo, las partículas, las sombras y la iluminación se componen aparte. Se mantiene la [revisión de parecido](CHARACTER_LIKENESS.md).

| Plaza | Tratamiento |
|---|---|
| [Quito](../assets/stages/ecu/README.md) | Luz diurna, fachada clara, ladera azul y baldosas cálidas. El monumento y la vegetación enmarcan la plaza |
| [Buenos Aires](../assets/stages/arg/README.md) | Atardecer violeta, iluminación de la Casa Rosada y reflejos sobre el pavimento mojado |

Las hojas de gente, prensa, fauna y vehículos se leen por regiones. La animación ambiental y la cámara tienen su propio reloj. El perfil bajo reduce la carga de público y partículas. El ajuste de movimiento reducido limita sacudidas y destellos. Mantener visibles los indicadores durante los remates y contrastar las posiciones de controles, incluidos los modos para zurdos y clásico.

## Audio

[feedback.py](../tools/feedback.py) produce y comprueba quince señales PCM mono, 8 bits y 22.050 Hz. Cubren menús, confirmación, pausa, cuenta de ronda, desplazamientos, contactos, defensa, escape, poderes y cierre. Cada técnica combina una preparación y un acento al activarse con velocidades e intensidades particulares. Los golpes fuertes añaden una segunda muestra que distingue a los cuatro participantes. Al aterrizar suena una versión más grave y suave del desplazamiento. Los canales de efectos y música tienen niveles separados. El [archivo sonoro](../references/VOICES.md) identifica los 21 extractos de voz real. Se conservan la velocidad y el tono de las grabaciones.

Se solicitaron a Sound dos instrumentales originales para las plazas, con referencias de pasillo y tango. La transferencia al disco quedó bloqueada. Los temas no están en los paquetes ni en el vídeo. Los adaptadores admiten `assets/audio/music/quito` y `assets/audio/music/mayo` con extensión MP3 o WAV. Antes de incluirlos, registrar procedencia, comprobar el formato y reproducir un ciclo completo en cada destino. Los volúmenes deben permitir distinguir al oído una guardia, un agarre y un ataque especial.

[Registro de producción de imágenes](../references/ART.md) · [Fuentes de investigación](SOURCES.md) · [Licencias](../LICENSE_NOTES.md)

## Estelas

La hoja de [estelas](../assets/fx/strokes.png) aporta cuatro trazos por participante, para el puño, la patada, la guardia y el desplazamiento rápido. Se conserva la proporción de cada recorte. La longitud de los ataques sigue el alcance de las cajas, incluido el bono de plataforma. El arco se atenúa al pasar por los ojos de una figura durante el salto.

Los diez ataques normales de cada luchador tienen una altura de contacto medida en el dibujo activo. La estela pasa por detrás de ambos cuerpos. Al conectar, el destello se fija a la altura del puño o del calzado y se mantiene en el punto de choque mientras el rival retrocede. En defensa se limita al borde de la guardia. Los primeros planos y las partículas se dibujan por separado.

[Impacto](qa/impact.png) · [Bloqueo](qa/guard.png) · [Defensa precisa](qa/perfect.png) · [Puño medio en Plaza de Mayo](qa/mayo-real-golpe.png)

## Ronda y resultado

Los [cuatro marcos de anuncio](../assets/ui/ribbons.png) tienen el fondo vacío para componer el texto con Cabildo. Los laureles presentan el número de ronda y los rayos señalan la salida. El sello rojo acompaña el K. O., tiempo agotado o empate. Si la ronda tiene ganador, la cinta de estrellas anuncia el lado ganador durante los últimos 65 pasos. [Muestra de salida](qa/signal.png).


## Música por escenario

**Pendiente de implementación.** El escenario elegido determina el repertorio de combate. Cambiar de personaje, de rival, de jugador local o de biografía debe conservar el estilo de la sede. El vals del menú y la celebración de victoria mantienen su función.

| País de la sede | Escenarios actuales | Repertorio pendiente |
|---|---|---|
| Argentina | Plaza de Mayo y Obelisco, Buenos Aires | Cumbia villera y tango |
| Brasil | Congreso Nacional, Brasilia | Bossa nova y samba |
| Ecuador | Plaza Grande, Quito y Malecón, Guayaquil | Revisar las referencias de cada ciudad y definir los arreglos locales |
| Perú | Plaza Mayor, Lima | Revisar las referencias de la ciudad y definir los arreglos locales |

Al incorporar nuevos países, documentar los géneros, instrumentos y referencias locales de cada escenario. Componer piezas originales. La asignación de cada género a una plaza o un momento del combate queda abierta a las pruebas de escucha.

### Pruebas de aceptación

- [ ] Jugar con Correa y Moreno en Buenos Aires. Cambiar a uno de ellos por Lula. Ambos cruces deben mantener el repertorio argentino.
- [ ] Llevar la misma pareja a Brasilia. Comprobar que ahora se escucha el repertorio brasileño. Repetir con ambos puestos intercambiados.
- [ ] Cambiar de plaza entre duelos de Arcade y capítulos de Historia. Comprobar que la música sigue la nueva sede también en línea, al reproducir la pelea completa y al usar **Ver K.O.**
- [ ] Escuchar la transición, el bucle y la mezcla a poca vida y en el K.O. con las voces activadas y silenciadas. Conservar el volumen elegido y el funcionamiento sin conexión.

## Próximas audiciones

La [selección de audios](PODERES.md) identifica las técnicas, las frases de archivo que ya suenan y los cortes pendientes de cada luchador. Revisar el [inventario de cortes](../references/VOICES.md) antes de una prueba de voces. La mezcla de menú ya usa el vals tras la primera interacción. Falta registrar la escucha en dispositivos físicos.
