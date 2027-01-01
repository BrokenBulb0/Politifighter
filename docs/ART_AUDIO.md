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

Las 51 piezas de [la banda sonora](../assets/audio/music) son composiciones instrumentales originales en 8 bits. La portada tiene un bucle de 15 segundos. En Música se puede elegir el tema del menú o el vals anterior. El mismo tema acompaña la sala. Una fanfarria cierra Arcade o la última pelea de una etapa ganada. Los efectos y las voces conservan sus controles independientes.

[Registro de producción de imágenes](../references/ART.md) · [Fuentes de investigación](SOURCES.md) · [Licencias](../LICENSE_NOTES.md)

## Estelas

La hoja de [estelas](../assets/fx/strokes.png) aporta cuatro trazos por participante, para el puño, la patada, la guardia y el desplazamiento rápido. Se conserva la proporción de cada recorte. La longitud de los ataques sigue el alcance de las cajas, incluido el bono de plataforma. El arco se atenúa al pasar por los ojos de una figura durante el salto.

Los diez ataques normales de cada luchador tienen una altura de contacto medida en el dibujo activo. La estela pasa por detrás de ambos cuerpos. Al conectar, el destello se fija a la altura del puño o del calzado y se mantiene en el punto de choque mientras el rival retrocede. En defensa se limita al borde de la guardia. Los primeros planos y las partículas se dibujan por separado.

[Impacto](qa/impact.png) · [Bloqueo](qa/guard.png) · [Defensa precisa](qa/perfect.png) · [Puño medio en Plaza de Mayo](qa/mayo-real-golpe.png)

## Ronda y resultado

Los [cuatro marcos de anuncio](../assets/ui/ribbons.png) tienen el fondo vacío para componer el texto con Cabildo. Los laureles presentan el número de ronda y los rayos señalan la salida. El sello rojo acompaña el K. O., tiempo agotado o empate. Si la ronda tiene ganador, la cinta de estrellas anuncia el lado ganador durante los últimos 65 pasos. [Muestra de salida](qa/signal.png).


## Música por escenario

La sede y la ronda determinan el arreglo. El mismo criterio sirve en campaña, práctica, versus, sala, repetición y **Ver K.O.**. Los nombres de género indican la inspiración rítmica de estas composiciones originales de consola.

| Sede | Estilo | Primera ronda | Desde la segunda |
|---|---|---|---|
| Plaza Grande, Quito, Ecuador | Sanjuanito | [Plaza Grande](../assets/audio/music/quito.mp3) | [El pregón](../assets/audio/music/andes.mp3) |
| Plaza de Mayo, Buenos Aires, Argentina | Tango | [Casa Rosada](../assets/audio/music/mayo.mp3) | [Último corte](../assets/audio/music/arrabal.mp3) |
| Malecón, Guayaquil, Ecuador | Pasillo | [El Malecón](../assets/audio/music/guayaquil.mp3) | [Río Guayas](../assets/audio/music/rio.mp3) |
| Obelisco, Buenos Aires, Argentina | Cumbia villera | [Noche en el Obelisco](../assets/audio/music/obelisco.mp3) | [La tribuna](../assets/audio/music/villera.mp3) |
| Plaza Mayor, Lima, Perú | Chicha | [Plaza Mayor](../assets/audio/music/lima.mp3) | [Luces del Cusco](../assets/audio/music/selva.mp3) |
| Congreso Nacional, Brasilia, Brasil | Bossa nova / Samba | [Las curvas de Brasilia](../assets/audio/music/brasilia.mp3) | [Segunda vuelta](../assets/audio/music/samba.mp3) |
| La Moneda, Santiago, Chile | Cueca | [Vuelta en La Moneda](../assets/audio/music/cueca.mp3) | [Vuelta por el Maipo](../assets/audio/music/maipo.mp3) |
| Cerro Alegre, Valparaíso, Chile | Cueca porteña | [Subida al cerro](../assets/audio/music/puerto.mp3) | [Escaleras del puerto](../assets/audio/music/pacifico.mp3) |
| Plaza Independencia, Montevideo, Uruguay | Candombe | [Llamadas del Sur](../assets/audio/music/candombe.mp3) | [Barrio Sur](../assets/audio/music/barrio.mp3) |
| El Faro, Colonia, Uruguay | Milonga | [A la luz del faro](../assets/audio/music/milonga.mp3) | [La orilla del Plata](../assets/audio/music/orilla.mp3) |
| El Mirador, La Paz, Bolivia | Caporales | [Altura](../assets/audio/music/caporales.mp3) | [Sobre las nubes](../assets/audio/music/cumbre.mp3) |
| Plaza 25 de Mayo, Sucre, Bolivia | Bailecito | [Pasos de Sucre](../assets/audio/music/bailecito.mp3) | [Danza en el patio](../assets/audio/music/patio.mp3) |
| Copacabana, Río de Janeiro, Brasil | Bossa nova | [Olas de Río](../assets/audio/music/ipanema.mp3) | [Brisa de Copacabana](../assets/audio/music/carioca.mp3) |
| Plaza de Armas, Cusco, Perú | Chicha | [Luces del Cusco](../assets/audio/music/selva.mp3) | [Calles de piedra](../assets/audio/music/piedra.mp3) |
| Plaza de Bolívar, Bogotá, Colombia | Vallenato | [Desde el balcón](../assets/audio/music/vallenato.mp3) | [La sabana](../assets/audio/music/sabana.mp3) |
| Torre del Reloj, Cartagena, Colombia | Cumbia costeña | [Ronda en la muralla](../assets/audio/music/costena.mp3) | [Noche en la muralla](../assets/audio/music/muralla.mp3) |
| El Silencio, Caracas, Venezuela | Joropo | [Contrapunteo](../assets/audio/music/joropo.mp3) | [Al pie del Ávila](../assets/audio/music/llanos.mp3) |
| La Chinita, Maracaibo, Venezuela | Gaita zuliana | [Relámpago del lago](../assets/audio/music/gaita.mp3) | [El puente del lago](../assets/audio/music/lago.mp3) |
| Palacio de López, Asunción, Paraguay | Polca paraguaya | [Bajo los lapachos](../assets/audio/music/polca.mp3) | [Flor de lapacho](../assets/audio/music/lapacho.mp3) |
| Costanera, Encarnación, Paraguay | Guarania | [Orillas del Paraná](../assets/audio/music/guarania.mp3) | [Rumbo al Paraná](../assets/audio/music/parana.mp3) |
| St. George, Georgetown, Guyana | Calipso | [La hora de la plaza](../assets/audio/music/calypso.mp3) | [Demerara](../assets/audio/music/demerara.mp3) |
| Ayuntamiento, New Amsterdam, Guyana | Chutney soca | [Mercado del Berbice](../assets/audio/music/chutney.mp3) | [Sobre el Berbice](../assets/audio/music/berbice.mp3) |
| Palacio Presidencial, Paramaribo, Surinam | Kaseko | [La ribera](../assets/audio/music/kaseko.mp3) | [Aan de rivier](../assets/audio/music/rivier.mp3) |
| El Muelle, Nieuw Nickerie, Surinam | Kawina | [Tambores del muelle](../assets/audio/music/kawina.mp3) | [Noche en Nickerie](../assets/audio/music/nickerie.mp3) |

La edición incorpora 41 piezas instrumentales originales generadas con Sound. Los bucles se ajustaron por similitud de energía y espectro, con fundido corto en el empalme y cuantización antes de la compresión MP3 a 48 kHz. El volumen de la música baja al entrar una voz o un K.O. y en pausa. La ganancia de cada voz se compensa durante la reproducción. Cada corte conserva su velocidad original. El navegador necesita un primer gesto. Perder el foco suspende el sonido.

- [x] Comprobar la asignación de música de las 24 sedes y los cambios de ronda en todas las sedes.
- [x] Escuchar en conjunto las 41 piezas nuevas y sus empalmes.
- [ ] Comparar altavoces y auriculares en dos teléfonos físicos, con voz, sin voz, a poca vida, durante el K.O. y al volver de compartir.
- [ ] Revisar con músicos de cada localidad los acentos y la instrumentación de las nuevas sedes.

## Próximas audiciones

La [selección de audios](PODERES.md) identifica las técnicas, las frases de archivo que ya suenan y los cortes pendientes de cada luchador. Revisar el [inventario de cortes](../references/VOICES.md) antes de una prueba de voces. La mezcla de menú usa la apertura o el vals según la última elección. Falta registrar la escucha en dispositivos físicos.
