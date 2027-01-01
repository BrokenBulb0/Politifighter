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

Cuando una definitiva incluye voz, se atenúan la carga, la descarga y los impactos asociados. Las frases conservan sus niveles y velocidades. Las cuatro definitivas sin grabación mantienen su mezcla instrumental. En Exhibición, los botones laterales dejan espacio a la cita y al nombre del ataque. Si coinciden dos definitivas, las frases se escuchan de una en una en el orden de lanzamiento. Los subtítulos respetan la misma secuencia, incluso al desactivar las voces. El sello de Historia baja mientras dura la última cita.

Las 97 piezas de [la banda sonora](../assets/audio/music) son composiciones instrumentales originales en 8 bits. La portada tiene un bucle de 15 segundos. En Música se puede elegir el tema del menú o el vals anterior. El mismo tema acompaña la sala. Una fanfarria cierra Arcade o la última pelea de una etapa ganada. Los efectos y las voces conservan sus controles independientes.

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

### Norte, Centroamérica y Caribe

Las dos sedes de cada fila comparten un tema instrumental original de dos pasajes. La primera empieza con A y cambia a B. La segunda invierte el orden. Las 46 pistas se pueden escuchar por separado en Música. La selección y la pelea usan el mismo reloj para animar el entorno. Los nombres de género describen la inspiración de cada pieza.

| País | Ritmo | Sede y pasaje A | Sede y pasaje B |
|---|---|---|---|
| Canadá | Reel quebequense | [Château Frontenac](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-quebec) · La cuesta del reloj | [Harbourfront](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-toronto) · Torre entre la nieve |
| Estados Unidos | Jump blues | [East River](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-newyork) · Jazz del elevado | [Golden Gate](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-goldengate) · Puente de cobre |
| México | Son jalisciense | [El Zócalo](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-zocalo) · Campanas del valle | [Plaza de Armas](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-guadalajara) · Serenata tapatía |
| Belice | Brukdown | [Fort George](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-belize) · Luz del muelle | [Ambergris Caye](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-sanpedro) · Bajo los cayos |
| Costa Rica | Punto guanacasteco | [Teatro Nacional](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-sanjose) · Telón de marimba | [Parque Central](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-liberia) · Brisa de Guanacaste |
| El Salvador | Xuc | [Plaza Barrios](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-sansalvador) · Volcán de fondo | [Parque Libertad](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-santaana) · Dos agujas |
| Guatemala | Son de marimba | [Santa Catalina](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-antigua) · Bajo el arco | [Lago Petén Itzá](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-flores) · Orilla de jade |
| Honduras | Punta | [Plaza Morazán](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-tegucigalpa) · Vuelta por los cerros | [Muelle histórico](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-laceiba) · Tambor del litoral |
| Nicaragua | Palo de mayo | [La Catedral](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-leon) · Pasos en la plaza | [La bahía](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-bluefields) · Viento de mayo |
| Panamá | Cumbia panameña | [Cinta Costera](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-panama) · Cristal del istmo | [Agua Clara](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-colon) · Turno de esclusas |
| Antigua y Barbuda | Benna | [Heritage Quay](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-stjohns) · Pregón en el puerto | [El astillero](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-englishharbour) · Marea de bronce |
| Bahamas | Junkanoo | [Bay Street](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-nassau) · Desfile de medianoche | [Port Lucaya](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-freeport) · Caracol de luz |
| Barbados | Spouge | [Careenage](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-bridgetown) · Reloj de coral | [Esplanade](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-speightstown) · Vuelta al malecón |
| Cuba | Son montuno | [El Capitolio](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-habana) · Son de la escalinata | [Parque Céspedes](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-santiagocuba) · Patio de oriente |
| Dominica | Bouyon | [Old Market](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-roseau) · Mañana de mercado | [Cabrits](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-portsmouth) · Eco en la colina |
| República Dominicana | Merengue | [Alcázar de Colón](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-santodomingo) · Patio de piedra | [El Monumento](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-santiagord) · Subida al Cibao |
| Granada | Soca | [Carenage](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-stgeorges) · Vuelta del puerto | [El embarcadero](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-gouyave) · Viernes junto al mar |
| Haití | Konpa | [Place Notre-Dame](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-caphaitien) · Dos torres al sol | [Paseo marítimo](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-jacmel) · Balcones de colores |
| Jamaica | Ska | [Waterfront](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-kingston) · Bajo en la bahía | [Turtle Beach](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-ochorios) · Arena y contratiempo |
| San Cristóbal y Nieves | String band | [The Circus](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-basseterre) · El reloj de la plaza | [Muelle de Nevis](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-charlestown) · Falda del volcán |
| Santa Lucía | Kwadril | [Derek Walcott Sq.](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-castries) · Cuadrilla del parque | [Los Pitons](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-soufriere) · Doble cumbre |
| San Vicente y las Granadinas | Ragga soca | [Bay Street](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-kingstown) · Ritmo de las arcadas | [Admiralty Bay](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-bequia) · Velas al viento |
| Trinidad y Tobago | Calipso y soca | [Queen’s Park](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-portspain) · Vuelta a la sabana | [Fort King George](https://brokenbulb0.github.io/Politifighter/jugar/?vs=bucaram-milei-scarborough) · Última llamada |

Las plazas reinterpretan rasgos urbanos y del paisaje en pixel art. Algunas referencias de arquitectura son [Château Frontenac](https://www.pc.gc.ca/apps/dfhd/page_nhs_eng.aspx?i=88184&id=676), el [centro de Ciudad de México](https://whc.unesco.org/en/list/412/), [Antigua Guatemala](https://whc.unesco.org/en/list/65/), la [Catedral de León](https://whc.unesco.org/en/list/1236/) y [Bridgetown](https://whc.unesco.org/en/list/1376/). Se dibujan durante la partida. La vista del escenario se desplaza en capas con el combate. El tránsito, las olas, las embarcaciones, el viento y el público usan el reloj de presentación. Reducir efectos detiene el movimiento ambiental.

Sound generó 41 piezas de la ampliación sudamericana y los 23 temas de esta gira. Los bucles se ajustaron por similitud de energía y espectro, con fundido corto en el empalme y cuantización antes de la compresión MP3 a 48 kHz. El volumen de la música baja al entrar una voz o un K.O. y en pausa. La ganancia de cada voz se compensa durante la reproducción. Cada corte conserva su velocidad original. El navegador necesita un primer gesto. Perder el foco suspende el sonido.

- [x] Comprobar la asignación de música y los cambios de ronda en las 70 sedes.
- [x] Revisar las pistas sudamericanas y escuchar muestras de los 46 empalmes nuevos. Se recortaron tres pausas al final de los segundos pasajes de México, Barbados y Trinidad y Tobago.
- [ ] Comparar altavoces y auriculares en dos teléfonos físicos, con voz, sin voz, a poca vida, durante el K.O. y al volver de compartir.
- [ ] Revisar con músicos de cada localidad los acentos y la instrumentación de las nuevas sedes.

## Próximas audiciones

La [selección de audios](PODERES.md) identifica las técnicas, las frases de archivo que ya suenan y los cortes pendientes de cada luchador. Revisar el [inventario de cortes](../references/VOICES.md) antes de una prueba de voces. La mezcla de menú usa la apertura o el vals según la última elección. Falta registrar la escucha en dispositivos físicos.
