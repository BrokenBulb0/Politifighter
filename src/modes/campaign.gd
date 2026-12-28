extends RefCounted
## Each of the four books has two routes. The cover, opponents and seals
## belong to the presentation. The rules and recorded commands stay intact.
const B = preload("res://src/combat/bout.gd")
const J = preload("res://src/playback/journal.gd")
const NAMES = ["El voto a dúo","Un segundo de más","Cadena de preguntas","El cielo en sesión"]
const LEADS = [
	"La urna se presenta al concurso de canto. Lleva la letra de la Constitución y exige un dúo.",
	"Alguien ha recortado el último segundo del día. A medianoche las dos capitales quedarán abiertas para siempre.",
	"Una urna sintoniza todos los sábados a la vez. Las preguntas del público llegan antes de que alguien las piense.",
	"El pleno acaba de derogar la gravedad. La urna se lleva los escaños de paseo por encima de las nubes."]
const ORDERS = [[1,2,3],[3,1,2]]
const SLOTS = [[0,3,4],[1,2,4]]
const CITIES = ["Quito","Buenos Aires"]
const ROUTES = [
	[
		["La ronda de aplausos","Una papeleta pide otra canción. El jurado teme que, si se concede el bis, haya que votar cada estrofa."],
		["Dos voces por urna","El eco de la Plaza de Mayo también se apunta. Tiene los mismos agudos y un voto más que el original."],
		["El último compás","El campanario se queda con la nota final. La urna solo volverá al suelo si consigue cantarla a dos voces."],
		["Mayoría de coros","La plaza canta el reglamento a dúo. Tardan cuatro días. Al llegar a la última página descubren que también hay anexos."],
		["Edición extra","La urna y el micrófono se van de gira. Las entradas se agotan antes del recuento."]],
	[
		["El voto del balcón","El balcón de la Casa Rosada reclama un solo de ópera. Se presenta a la audición con toda la fachada."],
		["La letra pequeña","La urna encuentra una partitura en el reverso del acta. Hay un silencio de tres minutos. Nadie sabe interpretarlo."],
		["Duelo de tenores","Los altavoces han formado su propio jurado. La única forma de cerrar el festival es conseguir que se escuchen entre sí."],
		["Silencio por aclamación","La urna gana con tres minutos de silencio. El público se pone en pie para pedir que los repita."],
		["Edición extra","Se publica el disco del silencio. La edición doble trae también el ensayo general."]],
	[
		["Hora de cierre","El reloj de Quito marca las once y sesenta. Entre sus engranajes se esconde una papeleta con un segundo de sobra."],
		["Cambio de hora","Un corredor ofrece dos medias noches por una entera. La urna quiere cobrar el cambio en monedas de un minuto."],
		["El último diente","La sierra encuentra su diente perdido en el minutero. Si vuelve a encajar, también regresará el lunes."],
		["Un día más corto","La plaza recupera su segundo. El reloj lo descuenta de la pausa del café. Las tazas presentan un recurso."],
		["Edición extra","El segundero subasta su primera vuelta. Gana la taza que llegó tarde."]],
	[
		["El recorte perfecto","La sierra ha dejado el presupuesto del día en una sola hoja. Falta el renglón que paga la puesta de sol."],
		["Luz a crédito","Los faroles de Quito adelantan un poco de noche. A cambio quieren que el amanecer llegue por escrito."],
		["La hora punta","La urna imprime mil copias de la última hora. Para que el día termine hay que devolverlas todas antes de que empiece."],
		["Saldo a favor","El sol acepta una fotocopia del atardecer. En Buenos Aires se hace de noche por los dos lados del papel."],
		["Edición extra","La imprenta dobla el papel. Acaba de inventar un fin de semana de cuatro días."]],
	[
		["Derecho a preguntar","El primer micrófono formula una pregunta incómoda. Quiere saber quién le ha concedido la palabra al segundo."],
		["La señal pirata","Una antena retransmite el sábado del año que viene. El público ya sabe el final y se empeña en cambiarlo."],
		["Fuera del aire","Las respuestas flotan sobre Carondelet. La urna exige que cada una encuentre su pregunta antes de bajar."],
		["Señal en diferido","La última pregunta se responde a sí misma. En el estudio aplauden. El aplauso se emite el viernes anterior."],
		["Edición extra","Llega una queja del viernes. Nadie le había avisado de que iba a salir en televisión."]],
	[
		["Pregunta al revés","La pantalla muestra una respuesta sin pregunta. La urna manda buscar la primera palabra en la plaza de enfrente."],
		["Turno de la antena","La antena recoge mil pensamientos. Solo uno pide la palabra. Los demás quieren saber si ya terminó la emisión."],
		["Un sábado infinito","La señal ha vuelto al principio. Hay que convencer al micrófono de que suelte el punto final que tiene entre los dientes."],
		["Punto y seguido","El punto cae en la urna. Era el de un signo de interrogación. Empieza la rueda de prensa."],
		["Edición extra","Se nombra a la coma moderadora del debate. Por fin todos hacen una pausa."]],
	[
		["La sesión despega","El primer escaño cruza el tejado de Carondelet. La plataforma calcula que el resto alcanzará la órbita en tres discursos."],
		["Pista de aterrizaje","La Plaza de Mayo pide sitio para bajar una mesa redonda. El problema es que su sombra ya está ocupando el lugar."],
		["Un voto de peso","La urna guarda la última papeleta de gravedad. Hay que recuperarla antes de que el pleno se reúna en la estratósfera."],
		["Todos en su sitio","La plataforma devuelve cada silla a su mesa. Solo queda en el aire la moción para que nadie se levante."],
		["Edición extra","El acta se entrega en un avión de papel. Es el primer documento que aterriza a tiempo."]],
	[
		["El pleno en órbita","Los escaños de Buenos Aires vuelan en formación hacia el norte. La urna los guía con un plano que está al revés."],
		["Tráfico de nubes","Una nube aparca frente a la plaza de Quito. La plataforma intenta apartarla y descubre que lleva dentro el salón de actos."],
		["Salida de emergencia","La urna no encuentra el botón de descenso. Los concejales proponen votar a mano alzada. Cada mano los eleva un poco más."],
		["El pleno aterriza","La plataforma consigue que todos bajen las manos. Vuelven al suelo justo a tiempo para suspender la sesión."],
		["Edición extra","La nube se queda a cargo del techo. Los días de lluvia, el pleno se reúne con paraguas."]]
]

static func empty():
	return [[0,0],[0,0],[0,0],[0,0],[0,0],[0,0],[0,0],[0,0]]

static func restore(rows):
	var clean = empty()
	if typeof(rows) == TYPE_ARRAY and rows.size() == 8:
		for i in range(8):
			var row = rows[i]
			if typeof(row) == TYPE_ARRAY and row.size() == 2 and J.bounded(row[0],0,3) and J.bounded(row[1],0,(1<<row[0])-1):
				clean[i] = row.duplicate()
	return clean

static func count(mask):
	return (mask&1)+((mask>>1)&1)+((mask>>2)&1)

static func open_page(g,book,route,page):
	if not J.bounded(book,0,3) or not J.bounded(route,0,1):
		return false
	var issue = book*2+route
	if not J.bounded(page,0,g.cfg.books[issue][0]):
		return false
	g.mode = "campaign"
	g.seat = 0
	g.series = page
	g.chapter = {"book":book,"route":route,"issue":issue,"seal":false,"slot":0}
	if page != 3:
		g.pick = [book,(book+ORDERS[route][page])%4]
		g.stage = (page+route)%2
		g.chapter.slot = SLOTS[route][page]
	return true

static func observe(g):
	if g.chapter.seal:
		return
	for e in g.s.events:
		if e.side == 0 and e.kind == "active" and e.detail == g.db[g.chapter.book].book[B.KEYS[g.chapter.slot]].tag:
			g.chapter.seal = true

static func finish(g):
	if g.s.winner == 0:
		var row = g.cfg.books[g.chapter.issue]
		row[0] = maxi(row[0],g.series+1)
		if g.chapter.seal:
			row[1] |= 1<<g.series
		g.dirty = true
