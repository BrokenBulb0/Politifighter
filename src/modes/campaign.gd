extends RefCounted
## Each of the four books has two routes. The cover, opponents and seals
## belong to the presentation. The rules and recorded commands stay intact.
const B = preload("res://src/combat/bout.gd")
const J = preload("res://src/playback/journal.gd")
const NAMES = ["De Guayaquil a Quito","Del Congreso a la Rosada","La Constituyente","El relevo presidencial"]
const PERIODS = ["ECUADOR   /   1984-1997","ARGENTINA   /   2021-2023","ECUADOR   /   2006-2017","ECUADOR   /   2007-2021"]
const LEADS = [
	"La carrera de Abdalá Bucaram pasa por la Alcaldía de Guayaquil. Su presidencia termina en una crisis política.",
	"Javier Milei llega al Congreso por Buenos Aires. Dos años después disputa la presidencia con Sergio Massa.",
	"Rafael Correa gana la presidencia y propone una Asamblea Constituyente. El electorado decide en las urnas.",
	"Lenín Moreno pasa de la Vicepresidencia a una misión en la ONU. Vuelve a Ecuador como candidato presidencial."]
const PARTS = [["La campaña","La crisis"],["Las elecciones","La posesión"],["La nueva Constitución","Las reelecciones"],["La Vicepresidencia","El mandato"]]
# Stages are regional backdrops, never claims of a meeting. Guest fighters
# represent the arcade challenge and do not enter the historical account.
const SCENES = [[2,2,2],[0,0,0],[3,3,3],[3,1,1],[2,0,0],[0,2,0],[0,0,2],[0,0,0]]
const RIVALS = [[14,18,17],[17,19,18],[24,9,11],[7,11,9],[23,5,7],[3,21,10],[2,22,21],[2,5,24]]
const SLOTS = [[0,3,4],[1,2,4]]
const ROUTES = [
	[
		["1984  /  El puerto","Abdalá Bucaram asume la Alcaldía de Guayaquil, la ciudad donde nació y donde crece la base electoral de su partido."],
		["1996  /  Primera vuelta","Jaime Nebot queda primero. Bucaram, candidato del Partido Roldosista Ecuatoriano, pasa con él a la segunda vuelta."],
		["7 JUL 1996  /  La remontada","El orden se invierte en la segunda vuelta. Bucaram derrota a Nebot y gana la presidencia de Ecuador."],
		["El rumbo a Carondelet","La victoria lleva a Bucaram de la política municipal a la presidencia. Rosalía Arteaga es elegida vicepresidenta."],
		["Dato","Las siglas PRE correspondían al Partido Roldosista Ecuatoriano."]],
	[
		["10 AGO 1996  /  Quito","Bucaram asume la presidencia de Ecuador. El nuevo gobierno inicia su mandato en la capital."],
		["5 FEB 1997  /  El paro","Una jornada de paro nacional lleva a las calles a quienes piden la salida de Bucaram."],
		["6 FEB 1997  /  El Congreso","El Congreso Nacional declara el cese de Bucaram. La decisión abre una disputa sobre la sucesión presidencial."],
		["Una presidencia breve","Entre la posesión de agosto y la decisión de febrero transcurren menos de seis meses."],
		["Dato","La crisis política se extendió más allá de la salida de Bucaram."]],
	[
		["2021  /  Buenos Aires","Javier Milei es elegido diputado nacional por la Ciudad de Buenos Aires. La Libertad Avanza entra al Congreso."],
		["13 AGO 2023  /  Las PASO","En las primarias presidenciales, La Libertad Avanza se convierte en la fuerza más votada del país."],
		["22 OCT 2023  /  Primera vuelta","Sergio Massa queda primero y Milei segundo. Ninguno alcanza los votos necesarios para ganar en primera vuelta."],
		["Dos candidatos","La elección presidencial sigue abierta. Massa y Milei volverán a competir el 19 de noviembre."],
		["Dato","PASO significa primarias abiertas, simultáneas y obligatorias."]],
	[
		["19 NOV 2023  /  Balotaje","Milei vence a Sergio Massa en la segunda vuelta. Victoria Villarruel integra la fórmula ganadora."],
		["10 DIC 2023  /  El juramento","En el Congreso de la Nación, Milei jura como presidente de Argentina. Sucede a Alberto Fernández."],
		["10 DIC 2023  /  Las escalinatas","Tras prestar juramento, Milei sale del recinto y se dirige al público desde las escalinatas del Congreso."],
		["El balcón de la Rosada","Ese mismo día, Milei vuelve a hablar ante la multitud, esta vez desde el balcón de la Casa Rosada."],
		["Dato","La Casa Rosada está frente a la Plaza de Mayo, en Buenos Aires."]],
	[
		["26 NOV 2006  /  Las urnas","Rafael Correa supera a Álvaro Noboa en la segunda vuelta de las elecciones presidenciales de Ecuador."],
		["15 ENE 2007  /  La posesión","Correa asume la presidencia con Lenín Moreno como vicepresidente. La propuesta constituyente llega al gobierno."],
		["15 ABR 2007  /  La consulta","Los ecuatorianos votan a favor de convocar una Asamblea Constituyente para redactar una nueva Constitución."],
		["Montecristi","La Asamblea Constituyente se reúne en Montecristi, Manabí. Su proyecto debe someterse al voto popular."],
		["Dato","La consulta de 2007 autorizó convocar la Asamblea."]],
	[
		["28 SEP 2008  /  Referéndum","El electorado aprueba la nueva Constitución elaborada en Montecristi. Se abre un nuevo ciclo electoral."],
		["2009  /  Nuevas elecciones","En la primera elección presidencial bajo la nueva Constitución, Correa y Moreno ganan en primera vuelta."],
		["2013  /  Otra fórmula","Correa gana de nuevo la presidencia. Esta vez lo acompaña Jorge Glas como candidato a vicepresidente."],
		["24 MAY 2017  /  El relevo","Después de una década en la presidencia, Correa entrega el mando a Lenín Moreno, su primer vicepresidente."],
		["Dato","La Constitución de 2008 sustituyó a la de 1998."]],
	[
		["15 ENE 2007  /  El binomio","Lenín Moreno asume la Vicepresidencia de Ecuador junto a Rafael Correa, ganador de las elecciones de 2006."],
		["2009  /  La reelección","Correa y Moreno vuelven a presentarse juntos tras la aprobación de la nueva Constitución. Ganan en primera vuelta."],
		["MAY 2013  /  El relevo","Moreno concluye su segundo período como vicepresidente. Jorge Glas lo sucede en el cargo."],
		["DIC 2013  /  Naciones Unidas","El secretario general de la ONU designa a Moreno enviado especial sobre discapacidad y accesibilidad."],
		["Dato","El nombramiento en la ONU se anunció el 19 de diciembre de 2013."]],
	[
		["2 ABR 2017  /  Segunda vuelta","Moreno gana la elección presidencial frente a Guillermo Lasso. Han pasado cuatro años desde su vicepresidencia."],
		["24 MAY 2017  /  Carondelet","En Quito, Moreno asume la presidencia de Ecuador. Recibe el mando de Rafael Correa."],
		["4 FEB 2018  /  La consulta","El electorado aprueba las siete preguntas del referéndum y la consulta, entre ellas el límite a la reelección."],
		["24 MAY 2021  /  Fin del período","Moreno completa su mandato. Guillermo Lasso, su contendiente en 2017, asume la presidencia de Ecuador."],
		["Dato","En 2018 hubo cinco preguntas de referéndum y dos de consulta."]]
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
		var fighter = g.hero if g.hero >= 0 else book
		var rival = RIVALS[issue][page]
		g.pick = [fighter,rival if fighter != rival else book]
		g.stage = SCENES[issue][page]
		g.chapter.slot = SLOTS[route][page]
	return true

static func observe(g):
	if g.chapter.seal:
		return
	for e in g.s.events:
		if e.side == 0 and e.kind == "active" and e.detail == g.db[g.pick[0]].book[B.KEYS[g.chapter.slot]].tag:
			g.chapter.seal = true

static func finish(g):
	if g.s.winner == 0:
		var row = g.cfg.books[g.chapter.issue]
		row[0] = maxi(row[0],g.series+1)
		if g.chapter.seal:
			row[1] |= 1<<g.series
		g.dirty = true
