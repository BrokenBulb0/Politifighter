# Hitos y aceptación

## Pendientes de dirección artística y sonora

- [ ] **Milei**. Usar como referencia la [posesión del 10 de diciembre de 2023](https://www.revistagente.com/lifestyle/los-detalles-del-look-presidencial-de-javier-milei-en-su-asuncion/) y el [detalle del vestuario](https://www.parati.com.ar/news/el-look-regular-fit-que-eligio-javier-milei-para-su-traspaso-de-mando-presidencial/). Redibujar el traje gris grafito, la camisa celeste, la corbata gris oscuro, las solapas, el pantalón y los zapatos. Revisar la silueta de perfil, el movimiento de la chaqueta y el parecido entre retrato, selección y combate. Conservar la estética General Ancap como alternativa.
- [ ] **Música de menú**. El vals se activa en Inicio con el primer gesto y al volver al menú. Queda escuchar en teléfonos reales el bucle, el cierre de sala, el volumen guardado, el silencio y el regreso de una pelea.
- [ ] **Música de combate por escenario**. Cambiar la selección de pista para que dependa del país donde se pelea, incluso cuando ambos luchadores son extranjeros. Mantener la identidad musical de la sede en Historia, Arcade, Versus contra la CPU, local y en línea, Entrenamiento, Tutorial y repeticiones.
  - [ ] **Argentina**. Preparar arreglos originales de cumbia villera y tango para los escenarios de Buenos Aires.
  - [ ] **Brasil**. Preparar arreglos originales de bossa nova y samba para los escenarios brasileños.
  - [ ] **Demás países**. Elegir ritmos e instrumentación propios de cada sede. Revisar primero Quito, Guayaquil y Lima. Registrar las decisiones y pruebas en [dirección musical](ART_AUDIO.md#música-por-escenario).
- [ ] **Audio de poderes**. Revisar los [125 poderes y sus cortes actuales](PODERES.md). Buscar momentos ridículos o insólitos protagonizados por el propio dirigente, con «¡Y ahora!» como referencia. Verificar la grabación íntegra, la cita, el contexto y los permisos. Mantener el efecto si falta un corte adecuado. Probar a ciegas, con repeticiones y con subtítulos antes de aprobarlos.
- [ ] **Combate**. Dar un plan y respuestas propias a cada CPU, probar cancelación de combos, defensa en el aire y mezcla musical según el asalto. Medir en móviles.
- [ ] **Rivalidades y escenarios**. Ampliar los cinco retos actuales, adaptar sus motivos musicales al repertorio de la sede y llegar a dos plazas animadas por país con ambientación local verificada.
- [x] **Ver K.O.** Reproducir el tramo final desde el resultado y conservar la pelea completa.

## Primera versión · Sesión extraordinaria

El primer lote se concentra en Abdalá Bucaram, Javier Milei, Rafael Correa y Lenín Moreno. Hay un [duelo en Quito y otro en Buenos Aires](media/duelos.mp4), pruebas a ciegas de perfiles y retratos, cinco modos locales, [sala web por invitación](ROOMS.md), entrenamiento con avance y retroceso fotograma a fotograma y repeticiones. Bucaram y Milei luchan en las dos plazas. [Los dibujos de combate](../references/cels/README.md) se organizan por acción y momento de contacto. Correa y Moreno entran al combate con sus propias hojas de animación.

### Selección y campaña

Los seis modos y la sala web permiten jugar con los 25 luchadores. Ya hay 25 biografías, 29 etapas, 87 capítulos y seis plazas. Revisar cada ruta con lectores locales, contrastar sus [fuentes](SOURCES.md#historia-jugable) y ampliar la cobertura de cada época.

### Expansión de desarrollo

Las fichas de los doce países sudamericanos ya aparecen en la selección, los enfrentamientos y el entrenamiento. Los 25 participantes tienen animaciones de combate, técnicas y pruebas de reconocimiento por retrato, perfil y cuerpo. El [archivo visual](../references/FOTOS.md) cubre los 35 países. Se mantiene la revisión independiente antes de aprobar los diseños.

### Trabajo abierto durante la ampliación sudamericana

| Prioridad | Entregable | Comprobación de salida |
|---|---|---|
| Alta | Parecido de los 25 participantes | Conservar resultados de revisores independientes por persona y época. Volver a dibujar los rasgos que se confundan |
| Alta | Animación humana | Preparar más dibujos para las técnicas que comparten poses en las 23 hojas nuevas. Revisar expresiones, entrada, guardias, gestos, impactos, victoria y derrota antes de aprobar |
| Alta | Experiencia móvil | Probar con ambos pulgares en equipos Android y iOS físicos. Registrar pulsaciones accidentales, latencia, temperatura, memoria, regularidad de cuadros y visibilidad en cada perfil |
| Alta | Música y mezcla | Comprobar los siete temas en altavoces de teléfonos físicos, auriculares y cambios de salida. Ampliar los arreglos por país del escenario. |
| Media | Balance | Combinar partidas entre personas, análisis de aperturas y repeticiones con pruebas de CPU. Comprobar que la defensa y el movimiento vencen a los patrones repetitivos |
| Media | Distribución | Repetir instalación, actualización, guardado e interrupciones en equipos físicos. Completar firma y revisión de cada tienda con credenciales de su propietario |

## Expansión por lotes

Conservar los 35 países y el mínimo de dos figuras por país del [catálogo](../ROSTER.md). Cada nueva ficha necesita fuentes, una época definida, pruebas de parecido y jugabilidad diferenciada. El escenario requiere documentación local, dirección cromática, animación ambiental, revisión cultural y audio. Los lotes pasan por los controles de [QA](QA.md).

## Producto completo

- Profundizar en las 21 biografías de una sola etapa. Incorporar supervivencia y cuadro de torneo con historial y recuperación tras interrupciones.
- Completar la localización en español, inglés, portugués, francés y neerlandés. Comprobar diacríticos, longitud de títulos y ayudas de mando.
- Probar las salas privadas WebRTC entre redes y dispositivos distintos, medir la predicción y evaluar un relé para las redes que impiden la conexión directa. La conexión actual usa invitación y respuesta manuales.
- Someter cada plataforma a pruebas prolongadas, auditoría de accesibilidad y validación de los paquetes firmados antes de publicarlos en tiendas.
