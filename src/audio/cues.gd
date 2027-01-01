extends RefCounted
## Each cue stores sample, rate, gain and optional stereo position in percent.
## Only the presentation layer receives it. Combat and replays store no audio.
const VOICE_GAIN = {"ahora":86,"libertad":119,"olvidar":115,"sistema":138,"honras":72,"humanidad":112,"mudanca":77,"honra":97,"negarlo":110,"protect":233,"revivida":128,"diferencia":154,"trust":151,"condition":152,"resplandezca":78,"errores":129,"momentum":120,"vecina":100,"imprescindible":107,"piedra":78,"venga":189}
const SAMPLES = ["menu","ok","pause","start","fight","jump","dash","hit","block","parry","tech","power","super","round_end","win",
	"dance","slide","reprise","lift","saw","rush","vault","rake","orb","pull","reflect","megaphone","turbo","spin","shield","hydro","wave","storm","mind","platform",
	"discharge","shutter","wings","scooter","crowd","quito_air","mayo_air",
	"hook","smash","heel","low","braced","clamp","ground","step","swing","arc","gust",
	"vecina","resplandezca","humanidad","condition","ahora","libertad","olvidar","sistema","honras","mudanca","honra","negarlo","protect","revivida","diferencia","trust","errores","momentum","imprescindible","piedra","venga",
	"toque","gala","tacon","ala","marcha",
	"raiz","surco","corteza","brote","vendaval",
	"hoja","pagina","pliegue","margen","decretos",
	"martillo","torno","yunque","chispa","fundicion",
	"sonar","rasante","retirada","batir","saludo",
	"resaca","rompeolas","quilla","aleta","oleaje",
	"cuarzo","ronda","cupula","espina","consenso",
	"cable","debate","frente","rayo","balcon",
	"trote","valla","riendas","coz","cabalgata",
	"pinza","carro","tapa","vapor","banquete",
	"muro","cimiento","puerta","torre","muralla",
	"llamada","queda","contracanto","mediodia","campanada",
	"ficha","pase","saldo","canto","fichas",
	"recta","diagonal","cota","eje","diagramas",
	"mando","atril","bronce","octava","verbo",
	"masa","radio","tangente","cenit","geometria",
	"hilo","prismas","sensor","faro","red",
	"bombilla","mate","cebada","silbido","escudomate",
	"latido","visita","reinicio","impulso","diagnostico",
	"linea","cadena","cortar","antena","alo",
	"parada","express","freno","paso","autobus"]
const TONE = [100,114,132,81,107,84,124,76,116,121,91,105,88,97,69,89,129,126,79,108,119,94,112,85,74]
# [attack charge rate, release transient, rate, level]. Timings come from
# start and active ticks, including the variable startup of each technique.
const TECHNIQUES = {
	"dance":[110,"dance",101,80],
	"slide":[89,"slide",97,84],
	"reprise":[126,"reprise",102,63],
	"lift":[133,"lift",99,79],
	"saw":[154,"saw",101,85],
	"rush":[121,"rush",105,78],
	"vault":[95,"vault",102,83],
	"rake":[143,"rake",108,82],
	"orb":[120,"orb",98,71],
	"pull":[81,"pull",100,87],
	"reflect":[151,"reflect",100,65],
	"megaphone":[108,"megaphone",104,84],
	"turbo":[74,"turbo",102,89],
	"spin":[91,"spin",102,91],
	"shield":[62,"shield",99,80],
	"hydro":[72,"hydro",98,87],
	"wave":[96,"wave",100,44],
	"storm":[114,"storm",100,93],
	"mind":[130,"mind",100,88],
	"platform":[72,"platform",100,99],
	"toque":[111,"toque",100,80],"gala":[128,"gala",100,87],"tacon":[95,"tacon",100,74],"ala":[137,"ala",100,89],"marcha":[107,"marcha",100,96],
	"raiz":[88,"raiz",100,80],"surco":[105,"surco",100,87],"corteza":[72,"corteza",100,74],"brote":[114,"brote",100,89],"vendaval":[85,"vendaval",100,96],
	"hoja":[128,"hoja",100,80],"pagina":[145,"pagina",100,87],"pliegue":[112,"pliegue",100,74],"margen":[154,"margen",100,89],"decretos":[126,"decretos",100,96],
	"martillo":[80,"martillo",100,80],"torno":[97,"torno",100,87],"yunque":[64,"yunque",100,74],"chispa":[106,"chispa",100,89],"fundicion":[79,"fundicion",100,96],
	"sonar":[120,"sonar",100,80],"rasante":[137,"rasante",100,87],"retirada":[104,"retirada",100,74],"batir":[146,"batir",100,89],"saludo":[120,"saludo",100,96],
	"resaca":[125,"resaca",100,80],"rompeolas":[142,"rompeolas",100,87],"quilla":[109,"quilla",100,74],"aleta":[151,"aleta",100,89],"oleaje":[121,"oleaje",100,96],
	"cuarzo":[95,"cuarzo",100,80],"ronda":[112,"ronda",100,87],"cupula":[79,"cupula",100,74],"espina":[121,"espina",100,89],"consenso":[92,"consenso",100,96],
	"cable":[109,"cable",100,80],"debate":[126,"debate",100,87],"frente":[93,"frente",100,74],"rayo":[135,"rayo",100,89],"balcon":[107,"balcon",100,96],
	"trote":[92,"trote",100,80],"valla":[109,"valla",100,87],"riendas":[76,"riendas",100,74],"coz":[118,"coz",100,89],"cabalgata":[91,"cabalgata",100,96],
	"pinza":[101,"pinza",100,80],"carro":[118,"carro",100,87],"tapa":[85,"tapa",100,74],"vapor":[127,"vapor",100,89],"banquete":[101,"banquete",100,96],
	"muro":[73,"muro",100,80],"cimiento":[90,"cimiento",100,87],"puerta":[57,"puerta",100,74],"torre":[99,"torre",100,89],"muralla":[69,"muralla",100,96],
	"llamada":[93,"llamada",100,80],"queda":[110,"queda",100,87],"contracanto":[77,"contracanto",100,74],"mediodia":[119,"mediodia",100,89],"campanada":[90,"campanada",100,96],
	"ficha":[133,"ficha",100,80],"pase":[150,"pase",100,87],"saldo":[117,"saldo",100,74],"canto":[159,"canto",100,89],"fichas":[131,"fichas",100,96],
	"recta":[130,"recta",100,80],"diagonal":[147,"diagonal",100,87],"cota":[114,"cota",100,74],"eje":[156,"eje",100,89],"diagramas":[129,"diagramas",100,96],
	"mando":[83,"mando",100,80],"atril":[100,"atril",100,87],"bronce":[67,"bronce",100,74],"octava":[109,"octava",100,89],"verbo":[83,"verbo",100,96],
	"masa":[112,"masa",100,80],"radio":[129,"radio",100,87],"tangente":[96,"tangente",100,74],"cenit":[138,"cenit",100,89],"geometria":[108,"geometria",100,96],
	"hilo":[123,"hilo",100,80],"prismas":[140,"prismas",100,87],"sensor":[107,"sensor",100,74],"faro":[149,"faro",100,89],"red":[120,"red",100,96],
	"bombilla":[98,"bombilla",100,80],"mate":[115,"mate",100,87],"cebada":[82,"cebada",100,74],"silbido":[124,"silbido",100,89],"escudomate":[96,"escudomate",100,96],
	"latido":[116,"latido",100,80],"visita":[133,"visita",100,87],"reinicio":[100,"reinicio",100,74],"impulso":[142,"impulso",100,89],"diagnostico":[115,"diagnostico",100,96],
	"linea":[89,"linea",100,80],"cadena":[106,"cadena",100,87],"cortar":[73,"cortar",100,74],"antena":[115,"antena",100,89],"alo":[89,"alo",100,96],
	"parada":[78,"parada",100,80],"express":[95,"express",100,87],"freno":[62,"freno",100,74],"paso":[104,"paso",100,89],"autobus":[74,"autobus",100,96]
}

# Voice and crowd levels are already part of their cue. Give both
# adapters the same reference mix, independent of the effects slider.
const AMBIENT = ["crowd","quito_air","mayo_air","shutter","scooter","wings"]
static func output_gain(sample,level,effects):
	var trim = VOICE_GAIN.get(sample,100)
	var bus = 72 if VOICE_GAIN.has(sample) or sample in AMBIENT else effects
	return 0.36*bus*level*trim/1000000.0

static func queue(g, name, tone=0):
	g.sounds.append([name,TONE[tone%TONE.size()],100])

static func event(g, e, actor, weight):
	var pos = 0
	if e.x > 0:
		var delta = e.x/4.0-384-g.pan
		pos = 25*clampi(roundi(delta/97.0),-2,2)
	var start = g.sounds.size()
	signal_event(g,e,actor,weight)
	for i in range(start,g.sounds.size()):
		g.sounds[i].append(pos)
	if e.kind == "super" and g.db[actor].kit.has("phrase"):
		queue_quote(g,actor,e.side,pos)

# Quotes share one channel. Keep both FX releases on the impact frame,
# including when two ultimates start together. A negative age means waiting.
static func queue_quote(g,actor,side,pos):
	var delay = 0
	for other in g.fx:
		if other.kind == "quote":
			delay = maxi(delay,other.life-other.age+3)
	# JSON rewind snapshots canonicalize JavaScript's negative zero.
	var line = {"kind":"quote","actor":actor,"side":side,"age":0-delay,
		"life":g.db[actor].kit.phrase_frames,"pan":0 if pos == 0 else pos}
	g.fx.append(line)
	if delay == 0:
		speak(g,line)

static func speak(g,line):
	if g.cfg.voice > 0:
		g.duck = maxi(g.duck,line.life)
		g.sounds.append([g.db[line.actor].kit.voice,100,g.cfg.voice,line.pan])

static func advance_quotes(g):
	for i in range(g.fx.size()-1,-1,-1):
		var line = g.fx[i]
		if line.kind == "quote":
			line.age += 1
			if line.age == 0:
				speak(g,line)
			if line.age >= line.life:
				g.fx.remove_at(i)

static func signal_event(g, e, actor, weight):
	var pitch = TONE[actor]
	var material = actor%4
	var signature = g.db[actor].book["super"].tag
	var ultimate = e.detail == signature
	var spoken = g.db[actor].kit.get("voice","")
	var call = spoken != "" and g.cfg.voice > 0
	if e.kind == "start" or e.kind == "active":
		if e.detail == "throw":
			if e.kind == "start":
				g.sounds.append([["jump","tech","power","dash"][material],[119,137,128,68][material],51])
			else:
				g.sounds.append(["clamp",[103,118,111,85][material],81])
		elif TECHNIQUES.has(e.detail):
			var recipe = TECHNIQUES[e.detail]
			if e.kind == "active":
				var gain = recipe[3]
				if ultimate:
					gain = 29 if call else 96
				g.sounds.append([recipe[1],recipe[2],gain])
			elif not ultimate:
				g.sounds.append(["power",recipe[0],74])
		elif e.kind == "active":
			if e.detail == "taunt":
				g.sounds.append([["ok","power","parry","tech"][material],pitch,53])
			elif e.detail in ["piston","spin_low"]:
				g.sounds.append(["tech",74,49])
			else:
				var whoosh = "arc" if e.detail in ["toe","kick","axe","sweep","air"] else "swing"
				g.sounds.append([whoosh,pitch+23-weight*10,32+4*weight])
	elif e.kind == "super":
		g.sounds.append(["super",TECHNIQUES[signature][0],24 if call else 94])
	elif e.kind == "beat":
		g.sounds.append(["arc",pitch+11,14 if call and ultimate else 40])
	elif e.kind == "discharge":
		g.sounds.append(["hit",72,100])
		g.sounds.append(["discharge",100,96])
	elif e.kind == "land":
		var heavy = g.s.fighters[e.side].tumble or g.s.fighters[e.side].mode in ["ko","knockdown"]
		g.sounds.append(["ground" if heavy else "step",86+int(pitch/8.0),82 if heavy else 36])
	elif e.kind == "block":
		g.sounds.append(["braced",87+int(pitch/6.0),84])
	elif e.kind == "dash":
		g.sounds.append(["gust",81+int(pitch/5.0),56])
	elif e.kind == "hit":
		var cue = "smash" if weight >= 3 else "hook"
		if e.detail in ["toe","sweep","slide","spin_low","lowjab"]:
			cue = "low"
		elif e.detail in ["kick","axe","piston","air","vault"]:
			cue = "heel"
		g.sounds.append([cue,91+int(pitch/6.0)-4*mini(5,weight),25 if call and ultimate else 100])
		if weight >= 3:
			g.sounds.append([["fight","block","parry","tech"][material],[128,87,144,65][material],10 if call and ultimate else 41])
	elif e.kind in ["jump","parry","tech","fight","round_end"]:
		queue(g,e.kind,actor)

static func atmosphere(g,sample,rate,gain,position):
	var amount = roundi(gain*g.cfg.ambience/100.0)
	if amount > 0:
		g.sounds.append([sample,rate,amount,position])

# Only the confirmed presentation clock drives scenery. Never play a shutter
# once per video frame, during hitstop, or on speculative rollback passes.
static func scene(g):
	if g.cfg.ambience == 0 or g.mode in ["tutorial","drill"]:
		return
	for e in g.s.events:
		if e.kind == "round_end":
			atmosphere(g,"crowd",[103,93,108,96,100,105][g.stage%6],60,0)
	if g.s.freeze > 0 or g.s.phase not in ["fight","intro"]:
		return
	var t = g.motion
	var side = 1 if g.stage%2 == 0 else -1
	if t%521 == 8:
		atmosphere(g,"quito_air" if g.stage in [0,2,4] else "mayo_air",97 if t%1042 == 8 else 105,31,0)
	if g.cfg.calm:
		return
	if g.cfg.quality >= 2:
		if (t+g.stage*83)%259 == 150:
			atmosphere(g,"shutter",103,32,-50*side)
		if (t*2+319*g.stage)%1460 in [408,409]:
			atmosphere(g,"scooter",97+(g.stage%3)*7,23,-25*side)
	if g.cfg.quality >= 1 and (t+140*g.stage)%623 == 480:
		atmosphere(g,"wings",114-(g.stage%3)*11,37,-25)
