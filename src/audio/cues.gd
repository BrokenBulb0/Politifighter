extends RefCounted
## Each cue stores sample, rate, gain and optional stereo position in percent.
## Only the presentation layer receives it. Combat and replays store no audio.
const SAMPLES = ["menu","ok","pause","start","fight","jump","dash","hit","block","parry","tech","power","super","round_end","win",
	"dance","slide","reprise","lift","saw","rush","vault","rake","orb","pull","reflect","megaphone","turbo","spin","shield","hydro","wave","storm","mind","platform",
	"discharge","shutter","wings","scooter","crowd","quito_air","mayo_air",
	"hook","smash","heel","low","braced","clamp","ground","step","swing","arc","gust","ahora","libertad","sistema","olvidar"]
const TONE = [100,114,132,81]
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
	"platform":[72,"platform",100,99]
}

static func queue(g, name, tone=0):
	g.sounds.append([name,TONE[tone],100])

static func event(g, e, actor, weight):
	var pos = 0
	if e.x > 0:
		var delta = e.x/4.0-384-g.pan
		pos = 25*clampi(roundi(delta/97.0),-2,2)
	var start = g.sounds.size()
	signal_event(g,e,actor,weight)
	for i in range(start,g.sounds.size()):
		g.sounds[i].append(pos)

static func signal_event(g, e, actor, weight):
	var pitch = TONE[actor]
	var spoken = g.db[actor].kit.get("voice","")
	var call = spoken != "" and g.cfg.voice > 0
	if e.kind == "start" or e.kind == "active":
		if e.detail == "throw":
			if e.kind == "start":
				g.sounds.append([["jump","tech","power","dash"][actor],[119,137,128,68][actor],51])
			else:
				g.sounds.append(["clamp",[103,118,111,85][actor],81])
		elif TECHNIQUES.has(e.detail):
			var recipe = TECHNIQUES[e.detail]
			if e.kind == "active":
				var gain = recipe[3]
				if e.detail in ["wave","storm","mind","platform"]:
					gain = 44 if call else 96
				g.sounds.append([recipe[1],recipe[2],gain])
			elif not (e.detail in ["wave","storm","mind","platform"]):
				g.sounds.append(["power",recipe[0],74])
		elif e.kind == "active":
			if e.detail == "taunt":
				g.sounds.append([["ok","power","parry","tech"][actor],pitch,53])
			elif e.detail in ["piston","spin_low"]:
				g.sounds.append(["tech",74,49])
			else:
				var whoosh = "arc" if e.detail in ["toe","kick","axe","sweep","air"] else "swing"
				g.sounds.append([whoosh,pitch+23-weight*10,32+4*weight])
	elif e.kind == "super":
		g.sounds.append(["super",TECHNIQUES[["wave","storm","mind","platform"][actor]][0],34 if call else 94])
		if call:
			g.sounds.append([spoken,100,g.cfg.voice])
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
		g.sounds.append([cue,91+int(pitch/6.0)-4*mini(5,weight),44 if call and e.detail in ["wave","storm","mind","platform"] else 100])
		if weight >= 3:
			g.sounds.append([["fight","block","parry","tech"][actor],[128,87,144,65][actor],16 if call and e.detail in ["wave","storm","mind","platform"] else 41])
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
			atmosphere(g,"crowd",103 if g.stage == 0 else 93,60,0)
	if g.s.freeze > 0 or g.s.phase not in ["fight","intro"]:
		return
	var t = g.motion
	var side = 1 if g.stage == 0 else -1
	if t%521 == 8:
		atmosphere(g,"quito_air" if g.stage == 0 else "mayo_air",97 if t%1042 == 8 else 105,31,0)
	if g.cfg.calm:
		return
	if g.cfg.quality >= 2:
		if (t+g.stage*83)%259 == 150:
			atmosphere(g,"shutter",103,32,-50*side)
		if (t*2+319*g.stage)%1460 in [408,409]:
			atmosphere(g,"scooter",97+g.stage*7,23,-25*side)
	if g.cfg.quality >= 1 and (t+140*g.stage)%623 == 480:
		atmosphere(g,"wings",114-g.stage*11,37,-25)
