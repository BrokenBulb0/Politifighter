# Salas privadas por enlace

[Invitar a un amigo](https://brokenbulb0.github.io/Politifighter/jugar/?sala) · [Cómo jugar](../README.md#sala-privada-en-el-navegador)

J1 abre **Invitar a un amigo**, elige personaje y sede, pulsa **Crear invitación** y comparte un enlace privado. J2 lo abre y elige personaje. Solo **Unirme** ocupa la plaza. Se puede entrar en vertical y girar antes de la confirmación. Cuando los dos pulsan **Estoy listo**, empieza la pelea. Cada jugador usa los controles táctiles de su propio celular. Los dos pueden elegir al mismo luchador.

Si la aplicación de mensajería abre una vista limitada, abre el enlace original en el navegador del teléfono. Conserva la pestaña durante la partida. Tras una actualización, crea otra invitación. El enlace anterior de respuesta manual pertenece a otra versión.

## Privacidad y duración

La [interfaz](../web/rooms.js) retira el identificador aleatorio del fragmento al abrir la sala. El enlace permite que una sola persona reclame J2. Cada dispositivo crea su propia clave de puesto y la conserva en memoria. Compártelo solo en privado. La invitación vence a los 15 minutos y la partida a la hora de entrar J2. El botón **Salir** pide borrar la fila. El servicio rechaza las filas vencidas y las limpia al crear nuevas salas.

El [servicio de salas](../service/rooms.mjs) recibe la versión de reglas, los puestos, la selección, la asistencia, la sede y las últimas 32 órdenes de cada lado. El [esquema](../service/0000_salas.sql) también admite los datos de negociación de un único canal WebRTC. Puede consultarse STUN de Google y el rival podría conocer tu IP. El juego no usa cámara, audio de micrófono ni cuentas. La sala requiere Internet. El resto de modos funciona también con la copia instalada sin conexión.

## Sedes y recuperación

J1 elige entre 70 plazas. El cliente conserva los seis puestos de escenario del servicio. Agrupa el catálogo en doce páginas de hasta seis sedes y asigna a cada página su propia versión de reglas. El enlace incluye la página cuando hace falta. Ambos clientes reconstruyen el mismo escenario antes de iniciar el combate. Una página incorrecta se rechaza antes de reservar el puesto.

Después de dos fallos seguidos de la ruta HTTPS sin un canal directo activo, la partida se pausa. El cliente sigue intentando la conexión durante hasta un minuto desde el primer fallo. Ambos jugadores deben confirmar para seguir. El regreso de la red adelanta la siguiente consulta. Mantén la pestaña abierta.

## Sincronización

La respuesta a J1 se tramita automáticamente. Al entrar, el servidor vincula la primera clave de J2. Repetir la misma solicitud recupera el puesto si se perdió la respuesta. El servidor solo acepta el origen de la web oficial y comprueba los permisos de cada puesto. Nunca incluir enlaces de invitación, claves ni descripciones de conexión en capturas o registros públicos.

El juego puede intercambiar órdenes por HTTPS desde el primer momento. Intenta establecer [una conexión directa de datos](https://webrtc.org/getting-started/peer-connections) en segundo plano. Ambas rutas llevan la misma secuencia. Las respuestas atrasadas y los mensajes duplicados se descartan. [La sesión](../src/net/session.gd) compara estados cada 120 pasos. [La predicción](../src/net/rollback.gd) permite hasta 16 entradas sin confirmar en la sala. Los cambios de ronda, el registro y el K.O. usan los estados confirmados.

Si un jugador interrumpe la partida, ambos deben aceptar para continuar. El juego descarta una desconexión antes del acuerdo de resultados. No recupera una pelea si se cierra o se recarga la pestaña. El servidor transmite órdenes y no arbitra el marcador. Una pérdida de conexión durante el último acuse puede dejar un resultado confirmado en un solo dispositivo.

## Pruebas

Con Node 22.13 o posterior, compilar con `python3 tools/build_web.py` y ejecutar `node --test tests/rollback.test.cjs tests/invites.test.cjs`. Las pruebas usan la misma implementación del servicio con SQLite en memoria. `node tests/browser.cjs` usa dos contextos independientes. Chromium prueba el servicio publicado con el origen de Pages y WebKit prueba el servicio local con WebRTC desactivado. Para el ensayo sin contactar al servicio publicado, usar `PF_LOCAL_ROOMS=1`. La validación física queda en [el plan de pruebas](ROADMAP.md).
