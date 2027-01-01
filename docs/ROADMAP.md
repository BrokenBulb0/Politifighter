# Hitos y aceptación

## Pendientes de dirección artística y sonora

- [ ] **Milei**. Usar como referencia la [posesión del 10 de diciembre de 2023](https://www.revistagente.com/lifestyle/los-detalles-del-look-presidencial-de-javier-milei-en-su-asuncion/) y el [detalle del vestuario](https://www.parati.com.ar/news/el-look-regular-fit-que-eligio-javier-milei-para-su-traspaso-de-mando-presidencial/). Redibujar el traje gris grafito, la camisa celeste, la corbata gris oscuro, las solapas, el pantalón y los zapatos. Revisar la silueta de perfil, el movimiento de la chaqueta y el parecido entre retrato, selección y combate. Conservar la estética General Ancap como alternativa.
- [x] **Banda sonora en 8 bits**. 97 bucles instrumentales entre portada, menú, sala, las 70 sedes y celebración. [Arreglos y pruebas](ART_AUDIO.md#música-por-escenario).
- [x] **Sede y ronda**. Buenos Aires alterna tango y cumbia villera según la plaza. Brasilia pasa de bossa nova a samba en la segunda ronda. Quito lleva sanjuanito, Guayaquil pasillo y Lima chicha.
- [x] **Sala de un enlace**. J2 elige personaje, pulsa **Unirme** y confirma. La conexión HTTPS funciona con WebRTC desactivado en las pruebas locales.
- [x] **Definitivas simultáneas**. Las voces y sus subtítulos se turnan. Los efectos de cada golpe siguen el combate.
- [ ] **Audio de poderes**. Revisar los [125 poderes y sus cortes actuales](PODERES.md). Buscar momentos ridículos o insólitos protagonizados por el propio dirigente, con «¡Y ahora!» como referencia. Verificar la grabación íntegra, la cita, el contexto y los permisos. Mantener el efecto si falta un corte adecuado. Probar a ciegas, con repeticiones y con subtítulos antes de aprobarlos.
- [ ] **Combate**. La CPU puede confirmar el golpe antes de encadenar otro en el aire. La guardia aérea y el cambio de música por asalto están activos. Medir el balance con personas y en teléfonos físicos.
- [ ] **Rivalidades y escenarios**. Hay 12 retos y 70 sedes. Revisar referencias locales, variedad de público y motivos de cada rivalidad con músicos de la región.
- [x] **Ver K.O.** Reproducir el tramo final desde el resultado y conservar la pelea completa.

## Primera versión · Sesión extraordinaria

El primer lote se concentra en Abdalá Bucaram, Javier Milei, Rafael Correa y Lenín Moreno. Hay un [duelo en Quito y otro en Buenos Aires](media/duelos.mp4), pruebas a ciegas de perfiles y retratos, cinco modos locales, [sala web por invitación](ROOMS.md), entrenamiento con avance y retroceso fotograma a fotograma y repeticiones. Bucaram y Milei luchan en las dos plazas. [Los dibujos de combate](../references/cels/README.md) se organizan por acción y momento de contacto. Correa y Moreno entran al combate con sus propias hojas de animación.

### Selección y campaña

Los modos locales y la sala web permiten jugar con los 25 luchadores. Ya hay 25 biografías, 50 etapas, 150 capítulos y 70 plazas. Revisar cada ruta con lectores locales, contrastar sus [fuentes](SOURCES.md#historia-jugable) y ampliar la cobertura de cada época.

### Expansión de desarrollo

Las fichas de los doce países sudamericanos ya aparecen en la selección, los enfrentamientos y el entrenamiento. Los 25 participantes tienen animaciones de combate, técnicas y pruebas de reconocimiento por retrato, perfil y cuerpo. El [archivo visual](../references/FOTOS.md) cubre los 35 países. Se mantiene la revisión independiente antes de aprobar los diseños.

### Trabajo abierto durante la ampliación sudamericana

| Prioridad | Entregable | Comprobación de salida |
|---|---|---|
| Alta | Parecido de los 25 participantes | Conservar resultados de revisores independientes por persona y época. Volver a dibujar los rasgos que se confundan |
| Alta | Animación humana | Preparar más dibujos para las técnicas que comparten poses en las 23 hojas nuevas. Revisar expresiones, entrada, guardias, gestos, impactos, victoria y derrota antes de aprobar |
| Alta | Experiencia móvil | Probar con ambos pulgares en equipos Android y iOS físicos. Registrar pulsaciones accidentales, latencia, temperatura, memoria, regularidad de cuadros y visibilidad en cada perfil |
| Alta | Música y mezcla | Comprobar los 97 temas en altavoces de teléfonos físicos, auriculares, cambios de salida y al volver de compartir. |
| Media | Balance | Combinar partidas entre personas, análisis de aperturas y repeticiones con pruebas de CPU. Comprobar que la defensa y el movimiento vencen a los patrones repetitivos |
| Media | Distribución | Repetir instalación, actualización, guardado e interrupciones en equipos físicos. Completar firma y revisión de cada tienda con credenciales de su propietario |

## Expansión por lotes

Conservar los 35 países y el mínimo de dos figuras por país del [catálogo](../ROSTER.md). Cada nueva ficha necesita fuentes, una época definida, pruebas de parecido y jugabilidad diferenciada. El escenario requiere documentación local, dirección cromática, animación ambiental, revisión cultural y audio. Los lotes pasan por los controles de [QA](QA.md).

## Producto completo

- Revisar las dos etapas de cada biografía con lectores de cada país. Probar la recuperación de Supervivencia y Torneo entre duelos en teléfonos físicos. El cuadro conserva los marcadores de los duelos simulados entre CPU.
- Los menús, el tutorial, las acciones de Historia y las salas ya ofrecen cinco idiomas. Completar los textos narrativos de campaña, la guía de técnicas y los mensajes de combate. Comprobar diacríticos, longitud de títulos y ayudas de mando.
- Medir las salas de un enlace en dos celulares físicos en distintas operadoras, con Wi-Fi y datos móviles, y verificar el regreso desde la aplicación donde se comparte. Comparar latencia directa y por servidor.
- Someter cada plataforma a pruebas prolongadas, auditoría de accesibilidad y validación de los paquetes firmados antes de publicarlos en tiendas.
