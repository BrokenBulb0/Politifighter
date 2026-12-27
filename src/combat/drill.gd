extends RefCounted
# Short, reproducible situations use the exact same commands, costs and collision
# checks as a normal bout. Keep any suspended match outside the drill state.
const B = preload("res://src/combat/bout.gd")
const C = preload("res://src/input/commands.gd")
const RIVAL_START = 75
const CYCLE = 132
# Last clean intercept against the adjacent opponent's neutral jump. The
# executable sweep in tests/application.cjs checks both edges at every tick.
const LAST_AIR = [27,27,24,24]
const KEEP = ["screen","mode","s","pick","stage","motion","pan","shake","film","caster","fx","boxes","focus",
	"resume","cpu","back_to","lab","tape","notice","notice_text","guide","guide_tab"]

static func enter(g, slot):
	var old = {}
	for k in KEEP:
		old[k] = g[k]
	g.drill = {"slot":slot,"old":old,"elapsed":0,"demo":true,"success":0,"input":0,"cycle":0,"reply":false}
	g.mode = "drill"
	g.stage = 1 if g.guide == 1 else 0
	g.pick = [g.guide,(g.guide+1)%4]
	g.fx = []
	g.boxes = false
	g.resume = 0
	g.back_to = "guide"

static func leave(g):
	var old = g.drill.old
	for k in KEEP:
		g[k] = old[k]
	g.drill = {}
	g.generation += 1
	g.hot.clear()

static func reset(g, slot, demo):
	var d = g.drill
	d.slot = slot
	d.demo = demo
	d.success = 0
	d.input = 0
	d.elapsed = 0
	d.cycle = 0
	var m = g.db[g.guide].book[B.KEYS[slot]]
	d.reply = m.tag in ["reprise","shield","reflect"]
	d.first = 0
	d.last = 0
	if d.reply:
		var jab = g.db[g.pick[1]].book.lp
		d.last = RIVAL_START+jab.start-m.start
		d.first = d.last-m.active+1
	elif slot == 3:
		d.first = RIVAL_START-m.start
		d.last = RIVAL_START+LAST_AIR[g.guide]
	var gap = 60
	if m.tag in ["wave","mind","orb","pull"]:
		gap = 146
	elif m.tag == "platform":
		gap = 112
	elif m.tag in ["rush","slide","dance","turbo","storm"]:
		gap = 89
	g.s = B.create(g.pick[0],g.pick[1],true,false)
	g.s.fighters[0].x = B.CENTER-gap*2
	g.s.fighters[1].x = B.CENTER+gap*2
	g.pan = 0
	g.film = 0
	g.shake = 0
	g.motion = 0
	g.resume = 0
	g.fx.clear()

static func command(slot, face):
	return [C.S,C.S|(C.R if face == 1 else C.L),C.S|(C.L if face == 1 else C.R),C.S|C.D,C.X][slot]

static func inputs(g, player):
	var d = g.drill
	var s = g.s
	d.elapsed += 1
	d.cycle = d.elapsed%CYCLE
	var timing = 36 if d.demo else RIVAL_START
	var rival = 0
	if d.cycle == timing and d.success == 0:
		if d.reply:
			rival = C.P
		elif d.slot == 3:
			rival = C.U
	if d.demo:
		d.input = command(d.slot,s.fighters[0].face) if d.elapsed >= timing and d.elapsed < timing+16 else 0
		player = d.input
	return [player,rival]

static func observe(g):
	var d = g.drill
	var s = g.s
	if d.success > 0:
		d.success -= 1
		if d.success == 0:
			return "play" if d.demo else "complete"
		return ""
	var m = g.db[g.guide].book[B.KEYS[d.slot]]
	for e in s.events:
		if e.side != 0 or e.detail != m.tag:
			continue
		if d.slot == 3 and s.fighters[1].y == 0:
			continue
		if (e.kind == "parry" if d.reply else e.kind == "hit"):
			d.success = 67 if d.slot == 4 else 48
			return "contact"
	if d.demo and d.elapsed >= 160:
		return "play"
	if not d.demo and d.last > 0 and d.cycle == 0:
		return "reset"
	if not d.demo and (d.elapsed >= 480 or absi(s.fighters[0].x-s.fighters[1].x) > 940):
		return "reset"
	return ""
