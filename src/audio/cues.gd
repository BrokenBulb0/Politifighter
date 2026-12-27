extends RefCounted
## All percentages are integral. A cue is [sample, playback rate, gain].
## Only the presentation layer receives it. Combat and replays store no audio.
const SAMPLES = ["menu","ok","pause","start","fight","jump","dash","hit","block","parry","tech","power","super","round_end","win"]
const TONE = [100,114,132,81]
# [attack charge rate, release transient, rate, level]. Timings come from
# start and active ticks, including the variable startup of each technique.
const TECHNIQUES = {
	"dance":[110,"jump",125,65], "slide":[89,"dash",76,85],
	"reprise":[126,"parry",89,55], "lift":[133,"tech",108,63],
	"saw":[154,"block",76,84], "rush":[121,"dash",130,86],
	"vault":[95,"jump",85,80], "rake":[143,"tech",141,79],
	"orb":[120,"parry",136,48], "pull":[81,"jump",62,86],
	"reflect":[151,"parry",110,62], "megaphone":[108,"fight",148,66],
	"turbo":[74,"dash",64,92], "spin":[91,"tech",71,77],
	"shield":[62,"block",69,86], "hydro":[72,"fight",115,84],
	"wave":[96,"fight",88,100], "storm":[114,"tech",134,100],
	"mind":[130,"parry",75,82], "platform":[72,"block",57,100]
}

static func queue(g, name, tone=0):
	g.sounds.append([name,TONE[tone],100])

static func event(g, e, actor, weight):
	var pitch = TONE[actor]
	if e.kind == "start" or e.kind == "active":
		if e.detail == "throw":
			if e.kind == "start":
				g.sounds.append([["jump","tech","power","dash"][actor],[119,137,128,68][actor],51])
			else:
				g.sounds.append([["fight","block","parry","tech"][actor],[141,83,125,67][actor],64])
		elif TECHNIQUES.has(e.detail):
			var recipe = TECHNIQUES[e.detail]
			if e.kind == "active":
				g.sounds.append([recipe[1],recipe[2],recipe[3]])
			elif not (e.detail in ["wave","storm","mind","platform"]):
				g.sounds.append(["power",recipe[0],74])
		elif e.kind == "active":
			if e.detail == "taunt":
				g.sounds.append([["ok","power","parry","tech"][actor],pitch,53])
			elif e.detail in ["piston","spin_low"]:
				g.sounds.append(["tech",74,49])
			else:
				g.sounds.append(["dash",pitch+35-weight*9,24+4*weight])
	elif e.kind == "super":
		g.sounds.append(["super",TECHNIQUES[["wave","storm","mind","platform"][actor]][0],94])
	elif e.kind == "discharge":
		g.sounds.append(["hit",72,100])
		g.sounds.append(["parry",132,72])
	elif e.kind == "land":
		g.sounds.append(["dash",pitch-22,32])
	elif e.kind == "hit":
		g.sounds.append(["hit",pitch+14-7*mini(5,weight),100])
		if weight >= 3:
			g.sounds.append([["fight","block","parry","tech"][actor],[128,87,144,65][actor],41])
	elif e.kind in ["jump","dash","parry","block","tech","fight","round_end"]:
		queue(g,e.kind,actor)
