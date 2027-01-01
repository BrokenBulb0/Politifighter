extends RefCounted
const Arena = preload("res://src/view/arena.gd")
const Cast = preload("res://src/view/actors.gd")
const Campaign = preload("res://src/modes/campaign.gd")
const Cues = preload("res://src/audio/cues.gd")
const B = preload("res://src/combat/bout.gd")
const Pace = preload("res://src/platform/pacing.gd")
const Prefs = preload("res://src/platform/preferences.gd")
const J = preload("res://src/playback/journal.gd")
const Drill = preload("res://src/combat/drill.gd")
const Lab = preload("res://src/combat/training.gd")
const C = preload("res://src/input/commands.gd")
const T = preload("res://src/input/touch.gd")
const AI = preload("res://src/ai/cpu.gd")
const Link = preload("res://src/net/session.gd")
const TestPad = preload("res://src/input/calibration.gd")
const UI = preload("res://src/ui/screens.gd")
const BITS = [1,2,4,8,16,32,64,128,256,512,1024,2048,4096,8192,16384]
const LABELS = ["Izquierda","Derecha","Salto","Abajo","Puño ligero","Patada ligera","Especial","Guardia","Súper","Puño medio","Patada media","Puño fuerte","Patada fuerte","Gesto","Agarre"]
const DEFAULT_KEYS = [["A","D","W","S","J","K","L","I","O","U","M","H","N","T","Y"],["Left","Right","Up","Down","1","2","3","5","6","4","7","8","9","0","EnterPad"]]
const DEFAULT_PAD = [14,15,12,13,2,0,3,4,5,1,6,7,10,11,8]

static func defaults(mobile):
	var pad = T.settings()
	pad.touch = mobile
	var drills = []
	var faces = []
	for i in range(Drill.LAST_AIR.size()):
		drills.append(0)
		faces.append([0,0])
	return {"pad":pad,"keys":DEFAULT_KEYS.duplicate(true),"pads":[DEFAULT_PAD.duplicate(),DEFAULT_PAD.duplicate()],
		"calm":false,"quality":1 if mobile else 2,"sound":72,"cup":[],"cup_scores":[],"survival":[],"best":0,"crowns":0,"waltz":false,"music":64,"ambience":50,"voice":100,"subtitles":true,"level":1,
		"fps":false,"books":Campaign.empty(),"history":[],"drills":drills,"recognition":faces,"profiles":faces.duplicate(true),"bodies":faces.duplicate(true),"language":0,"played":false,"version":1}

static func create(data, atlas, mobile=false):
	return {"db":B.library(data),"atlas":atlas,"cfg":defaults(mobile),"screen":"home","mode":"cpu","back_to":"home",
		"s":B.create(0,1),"stage":0,"stage_page":0,"pick":[0,1],"players":[-1,-1],"seat":0,"focus":0,"hot":[],"time":0,"wipe":0,"motion":0,"frame_rate":60,"metrics":Pace.create(),"report":[],
		"pan":0.0,"margin":0,"border":0,"above":0,"below":0,"touch":T.state(),"control":1,"drag":-1,"before_drag":{},"drag_delta":[0,0],"mobile":mobile,"cpu":AI.init(),"trial":{},
		"listen_id":0,"listening":0,"archive_from":"home","can_link":false,"invite":false,"room":{},"live":false,"tape":J.empty(),"drill":{},"replay":{},"highlights":[],"original":{},"lab":Lab.init(),"rewind":[],"boxes":false,"dummy":0,"film":0,"caster":0,"shake":0,"fx":[],"sounds":[],"dirty":false,"haptic":0,
		"book_id":0,"hero":-1,"card_focus":0,"highlight":0,"chapter":{},"covers":true,"expanded":false,"presidents":false,"energy":false,"region_page":0,"lesson":0,"passed":0,"elapsed":0,"hits":0,"resume":0,"series":0,"goal_hits":0,"ladder":[],"bracket":[],"parallel_bout":{},"cup_scores":[],"section":0,
		"exhibit":{},"capture":-1,"device":0,"bind_page":0,"notice":0,"notice_text":"","guide":0,"guide_tab":0,"has_music":false,"duck":0,"track_id":0,"disc_from":"home","menu_music":false,"generation":0,"archive":0,
		"order":[0,1,2,3],"duel_test":false,"body_test":false,"study":{},"blind":0,"revealed":false,"answers":[0,0,0,0]}

static func restore(g,saved):
	var clean = defaults(g.mobile)
	if not Prefs.restore(clean,saved):
		return false
	g.cfg = clean
	return true

static func layout(g, extra, usable, above=0, below=0):
	g.border = clampi(extra,0,152)
	g.margin = clampi(usable,0,80)
	g.above = clampi(above,0,80)
	g.below = clampi(below,0,80)

# Both renderers put the 640 x 360 arena in the safe area. The sky,
# facade and pavement continue past the controls to fill a phone display.
static func fit(g, width, height, left, top, right, bottom):
	var safe_w = maxf(1.0,width-left-right)
	var safe_h = maxf(1.0,height-top-bottom)
	var scale = maxf(0.001,minf(safe_w/640.0,safe_h/360.0))
	var x = left+(safe_w-640*scale)*0.5
	var y = top+(safe_h-360*scale)*0.5
	var usable = maxi(0,floori((x-left)/scale+0.0001))
	var edge = int(ceilf(maxf(x,width-x-scale*640)/scale-0.0001))
	var above = int(ceilf(y/scale-0.0001))
	var below = int(ceilf((height-y-scale*360)/scale-0.0001))
	layout(g,edge,usable,above,below)
	return [x,y,scale]

static func sound(g, id, tone=0):
	Cues.queue(g,id,tone)

static func note(g, message):
	g.notice_text = message
	g.notice = 105

static func clear_input(g):
	Pace.disconnect_clock(g.metrics)
	if not g.live:
		g.tape.reset = true
	Lab.reset_sample(g.lab)
	T.reset(g.touch)
	cancel_drag(g)
	g.generation += 1
	if g.live:
		return
	for f in g.s.fighters:
		f.pad = C.fresh()
		f.pad.assisted = g.cfg.pad.profile == 0 or (g.cfg.pad.profile == 2 and g.cfg.pad.assist)

static func go(g, screen, focus=0):
	if g.screen in ["calibrate","pad_report"] and screen not in ["calibrate","pad_report"]:
		g.trial = {}
	if screen == "blind" and g.body_test:
		g.study = {"s":B.create(g.order[g.blind],g.order[1-g.blind],true,false),"paused":g.cfg.calm}
	elif not g.study.is_empty():
		g.study = {}
	if screen == "home" and g.live:
		g.live = false
		g.tape = J.empty()
		g.room = {}
		g.mode = "cpu"
	if screen == "home":
		if g.mode == "exhibition":
			g.mode = "cpu"
			g.exhibit = {}
		g.menu_music = true
		g.hero = -1
		g.players = [-1,-1]
		g.presidents = false
		g.energy = false
		g.region_page = 0
	if screen == "stage":
		g.stage_page = int(g.stage/6.0)
	if screen == "select":
		g.highlight = focus
		g.expanded = true
		g.region_page = int(focus/25.0)
		focus = focus%25
	if screen != g.screen and screen not in ["pause","replay","blind","recognition"] and g.screen != "pause":
		g.wipe = 0 if g.cfg.calm or g.live else 15
	g.screen = screen
	g.listening = 0
	if screen == "pause" and g.cfg.fps:
		g.report = [Pace.summary(g.metrics.frames),Pace.summary(g.metrics.arrivals)]
	if screen in ["home","select"]:
		g.rewind.clear()
		g.highlights.clear()
	g.hot.clear()
	g.focus = focus
	g.capture = -1
	g.notice = 0
	clear_input(g)

static func pause(g):
	if g.live:
		if g.screen == "fight":
			Link.request_pause(g.room)
		elif g.screen == "pause":
			Link.decide(g.room,true)
		link_state(g)
		return
	if g.screen == "fight":
		go(g,"pause")
		sound(g,"pause")
	elif g.screen == "pause":
		go(g,"fight")
		g.resume = 0 if g.mode == "training" and g.lab.rate == 3 else 35
		sound(g,"menu")

static func interrupt(g):
	g.listening = 0
	if g.screen == "calibrate":
		g.trial.rest = false
		g.trial.interruptions += 1
	if g.screen == "replay":
		g.replay.paused = true
		g.replay.step = false
		g.generation += 1
		T.reset(g.touch)
		return
	if g.live and g.screen == "pause":
		Link.decide(g.room,false)
	clear_input(g)
	if g.screen == "fight":
		pause(g)

# Direct links enter a ready screen so the CPU cannot play before the
# player has seen the matchup and unlocked the browser audio context.
static func matchup(g, leader, training=false, plaza=-1, rival=-1):
	if leader < 0 or leader >= g.db.size():
		return
	g.mode = "training" if training else "cpu"
	g.players = [-1,-1]
	var kit = g.db[leader].kit
	g.pick = [leader,rival if J.bounded(rival,0,g.db.size()-1) else kit.get("foe",leader^1)]
	g.presidents = maxi(g.pick[0],g.pick[1]) >= Cast.STARS.size()
	g.energy = false
	g.stage = plaza if J.bounded(plaza,0,Arena.STAGES.size()-1) else kit.get("stage",int(leader/2.0))
	g.expanded = g.presidents
	g.series = 0
	g.seat = 0
	g.lesson = 0
	if training:
		start(g)
	else:
		g.s = B.create(g.pick[0],g.pick[1])
		go(g,"ready")

static func start(g):
	g.highlights.clear()
	g.duck = 0
	g.metrics = Pace.create()
	g.report = []
	g.tape = J.empty()
	g.s = B.create(g.pick[0],g.pick[1],g.mode in ["training","tutorial"],g.mode != "tutorial")
	g.s.seed = 13+g.series*431+g.stage*11+g.pick[1]*31+g.pick[0]
	g.cpu = AI.init()
	g.fx.clear()
	g.pan = 0
	g.film = 0
	g.shake = 0
	g.resume = 0
	g.motion = 0
	g.elapsed = 0
	g.passed = 0
	g.hits = 0
	g.goal_hits = 0
	if g.mode == "campaign":
		g.chapter.seal = false
	g.lab = Lab.init()
	g.rewind.clear()
	g.boxes = false
	if g.mode != "exhibition":
		g.cfg.played = true
		g.dirty = true
	go(g,"fight")
	if g.mode == "tutorial":
		place_lesson(g)
	sound(g,"start",g.stage)

static func place_lesson(g):
	var a = g.s.fighters[0]
	var b = g.s.fighters[1]
	var near = g.lesson >= 2
	g.s.fighters[0] = B.seat(a.id,0,100,a.pad.assisted)
	g.s.fighters[1] = B.seat(b.id,1,100,true)
	g.s.fighters[0].x = 1376 if near else 1100
	g.s.fighters[1].x = 1608 if near else 1860
	g.s.freeze = 0
	g.s.shots.clear()
	g.passed = 0
	g.elapsed = 0
	g.hits = 0
	g.fx.clear()
	clear_input(g)

static func lesson_step(g):
	g.elapsed += 1
	if g.passed > 0:
		g.passed -= 1
		if g.passed == 0:
			g.lesson += 1
			if g.lesson == 7:
				go(g,"graduate")
				sound(g,"win")
			else:
				place_lesson(g)
		return
	var a = g.s.fighters[0]
	var b = g.s.fighters[1]
	var success = false
	if g.lesson == 0:
		success = absi(a.x-1100) >= 146
	elif g.lesson == 1:
		success = a.y > 225
	elif g.lesson == 4:
		success = b.combo >= 2
	for e in g.s.events:
		if e.side == 0:
			if g.lesson == 2 and e.kind == "hit" and a.move != "" and B.move_data(g.db,a).power <= 3:
				success = true
			elif g.lesson == 3 and e.kind in ["block","parry"]:
				success = true
			elif g.lesson == 5 and e.kind == "hit" and (e.detail == g.db[a.id].book.s0.tag or a.move in ["s0","s1","s2","s3"]):
				success = true
			elif g.lesson == 6 and e.kind == "hit" and a.move == "super":
				success = true
	if success:
		g.passed = 56
		sound(g,"ok")
	elif g.lesson >= 2 and (absi(a.x-b.x) > 570 or g.elapsed > 660):
		place_lesson(g)

static func update_fx(g):
	var pace = 0 if B.slow(g.s) and not B.motion_tick(g.s) else 1
	g.shake = maxi(0,g.shake-1)
	g.film = maxi(0,g.film-pace)
	for i in range(g.fx.size()-1,-1,-1):
		var fx = g.fx[i]
		if fx.kind == "quote":
			continue
		if fx.kind == "echo" and fx.age < fx.delay:
			var lead = g.s.fighters[fx.side]
			if lead.move == fx.key:
				var release = g.db[fx.actor].book[fx.key]
				fx.x = lead.x+lead.face*4*clampi(roundi(release.reach*0.6),16,120)
				fx.y = lead.y+2*(release.top+release.bottom)
		fx.age += pace
		if fx.age >= fx.life:
			g.fx.remove_at(i)
	for e in g.s.events:
		var id = g.s.fighters[maxi(e.side,0)].id
		var col = g.db[id].kit.light
		if e.kind == "super":
			g.film = 94 if id == 2 else 82
			g.caster = e.side
		if e.kind == "hit":
			g.shake = 6
		if e.kind == "discharge":
			g.shake = 9
			g.film = maxi(g.film,30)
			var target = g.s.fighters[1-e.side]
			var edge = target.face*(g.db[target.id].kit.wide+25)
			g.fx.append({"age":0,"life":21,"kind":e.kind,"x":e.x,"y":e.y,"edge":edge,"col":col})
		var f = g.s.fighters[maxi(e.side,0)]
		var weight = 2
		var key = f.move
		if B.knockout(g.s) and g.s.winner == f.seat:
			key = g.s.finisher.get("move","")
		if key != "" and e.kind in ["active","hit"]:
			var m = g.db[id].book[key]
			weight = m.power
			if e.kind == "active" and key in B.KEYS:
				var slot = {"s0":0,"s1":1,"s2":2,"s3":3,"super":4}[key]
				var span = clampi(m.reach,60,154)
				var delay = m.active+4
				var tail = 50 if slot == 4 else 28
				var offset = clampi(roundi(m.reach*0.6),16,120)
				g.fx.append({"kind":"echo","side":f.seat,"actor":id,"key":key,"slot":slot,"face":f.face,
					"age":0,"delay":delay,"life":delay+tail,"span":span,"x":e.x+f.face*offset*4,"y":e.y+2*(m.bottom+m.top)})
		if e.kind == "land" and f.tumble and not g.cfg.calm:
			g.shake = maxi(g.shake,3)
		if e.kind in ["hit","block","parry","tech","dash","land","jump"]:
			var span = 53+7*weight if e.kind == "hit" else (58 if e.kind == "block" else 68)
			var point = Cast.contact_point(g,e)
			if point.size() == 0:
				point = [e.x,e.y]
			elif e.kind == "hit":
				span = 39+6*weight
			g.fx.append({"age":0,"life":16,"kind":e.kind,"x":point[0],"y":point[1],"span":span,"face":f.face,"col":col})
		Cues.event(g,e,id,weight)
	Cues.scene(g)

# The other fixtures use independent matches. Never share RNG, inputs, camera
# or playback data with the player's fight. Pace the work across player ticks.
static func qualifiers(g):
	var ids = []
	for i in range(3):
		var score = g.cup_scores[i]
		var slot = [1,1,0][i] if score < 0 else int(score/2.0)
		ids.append(g.bracket[2+i*2+slot])
	return ids

static func cup_step(g,budget):
	var count = 3 if g.series == 0 else 4
	for i in range(budget):
		var n = g.cup_scores.size()
		if n >= count:
			return
		if not g.parallel_bout.has("state"):
			var ids = g.bracket
			var first = 2+n*2
			if n == 3:
				ids = qualifiers(g)
				first = 1
			var duel = B.create(ids[first],ids[first+1],false,false)
			duel.seed = 1009+g.cfg.cup[1]*711+g.pick[0]*37+n*1447
			g.parallel_bout = {"state":duel,"p":AI.init(),"q":AI.init()}
		var sim = g.parallel_bout
		var s = sim.state
		var level = g.cfg.cup[3]
		var left = AI.choose(sim.p,s,g.db,0,level)
		var right = AI.choose(sim.q,s,g.db,1,level)
		B.step(s,g.db,left,right)
		if s.phase == "done":
			g.cup_scores.append(s.winner*2+s.points[1-s.winner])
			g.parallel_bout = {}

# Rebuild only the bracket layout on resume. Scores already earned persist.
static func prepare_run(g,mode,row):
	g.mode = mode
	g.presidents = true
	g.players = [-1,-1]
	g.energy = row[4]
	g.series = row[2]
	g.seat = 0
	g.ladder = []
	var hero = row[0]
	var stage = row[1]
	var offset = (stage*7+hero*5)%24
	for i in range(24):
		g.ladder.append((hero+1+(offset+i*7)%24)%25)
	g.stage = (stage+g.series*5)%Arena.STAGES.size()
	var opponent = g.ladder[g.series]
	g.parallel_bout = {}
	if mode == "cup":
		g.bracket = [hero,g.ladder[0],g.ladder[3],g.ladder[1],g.ladder[4],g.ladder[5],g.ladder[2],g.ladder[6]]
		if g.series == 0:
			g.cfg.cup_scores = []
		g.cup_scores = g.cfg.cup_scores.duplicate()
		if g.series > 0:
			var ids = qualifiers(g)
			opponent = ids[0]
			if g.series == 2:
				var score = g.cup_scores[3]
				opponent = ids[2 if score < 0 else 1+int(score/2.0)]
	g.pick = [hero,opponent]
	g.cfg[mode] = row.duplicate()
	g.dirty = true
	go(g,"fixture")

static func advance_run(g):
	var won = g.s.winner == 0
	var n = g.series+1
	if won and g.mode == "survival":
		g.cfg.best = maxi(g.cfg.best,n)
	if g.mode == "cup":
		if won and n < 3:
			# Usually complete before the first KO. Finish any remainder on a quick win.
			while g.cup_scores.size() < (3 if n == 1 else 4):
				cup_step(g,64)
			g.cfg.cup_scores = g.cup_scores.duplicate()
		else:
			g.cfg.cup_scores = []
		g.parallel_bout = {}
	if won and g.mode == "cup" and n == 3:
		g.cfg.crowns = mini(999999,g.cfg.crowns+1)
	if won and n < (3 if g.mode == "cup" else 24):
		g.cfg[g.mode][2] = n
	else:
		g.cfg[g.mode] = []
	g.dirty = true

static func record(g):
	var s = g.s
	var entry = {"a":g.pick[0],"b":g.pick[1],"arena":g.stage,"mode":g.mode,"win":s.winner,"p":s.points.duplicate(),"seconds":int(s.ticks/60.0)}
	if g.presidents:
		entry["presidents"] = true
		entry["energy"] = g.energy
	elif g.players[0] >= 0 or g.players[1] >= 0:
		entry["players"] = g.players.duplicate()
	if not g.tape.full:
		g.tape.summary = J.summary(s)
		if J.valid(g.tape):
			entry["tape"] = g.tape
	g.cfg.history.append(entry)
	g.tape = J.empty()
	if g.cfg.history.size() > J.KEEP:
		g.cfg.history[g.cfg.history.size()-J.KEEP-1].erase("tape")
	if g.cfg.history.size() > 32:
		g.cfg.history.pop_front()
	g.dirty = true

# Five recent checkpoints bound both memory and seek time. Only take a
# snapshot after a real combat step or an acknowledged online input.
static func remember_finish(g):
	if g.s.phase != "fight" or g.s.practice or g.tape.full:
		return
	var saved = g.highlights
	if not saved.is_empty():
		if saved[0].s.round != g.s.round:
			saved.clear()
		elif g.s.ticks-saved[saved.size()-1].s.ticks < 45:
			return
	var snap = {"s":B.snapshot(g.s),"fx":g.fx.duplicate(true)}
	for key in Lab.VISUAL_CLOCKS:
		snap[key] = g[key]
	if saved.size() == 5:
		saved.pop_front()
	saved.append(snap)

static func restart_replay(g,row,highlight=false):
	g.replay = J.start(row)
	g.s = B.create(row.a,row.b)
	g.players = row.get("players",[-1,-1]).duplicate()
	g.presidents = row.get("presidents",false)
	g.energy = row.get("energy",g.presidents and maxi(row.a,row.b) >= Cast.STARS.size())
	g.pick = [row.a,row.b]
	g.mode = row.mode
	g.stage = row.arena
	g.motion = 0
	g.pan = 0
	g.shake = 0
	g.film = 0
	g.duck = 0
	g.fx = []
	g.boxes = false
	go(g,"replay")
	g.replay.origin = 0
	# Assign after go so clear_input cannot erase held commands in the clip.
	if highlight and not g.highlights.is_empty():
		var snap = g.highlights[0].duplicate(true)
		if J.seek(g.replay,snap.s.ticks):
			for key in snap.keys():
				g[key] = snap[key]
			g.replay.origin = g.s.ticks
			return
	sound(g,"start",g.stage)

static func review(g, index, highlight=false):
	if index < 0 or index >= g.cfg.history.size() or g.screen not in ["history","result"]:
		return
	if highlight and (g.screen != "result" or index != g.cfg.history.size()-1 or g.highlights.is_empty() or mini(g.s.fighters[0].hp,g.s.fighters[1].hp) > 0):
		return
	var entry = g.cfg.history[index]
	if not J.valid(entry.get("tape",{})):
		note(g,"Repetición incompatible")
		return
	g.original = {}
	for k in ["screen","mode","s","stage","pick","players","presidents","energy","motion","pan","shake","film","caster","duck","fx","focus","boxes"]:
		g.original[k] = g[k]
	restart_replay(g,entry,highlight)

static func end_review(g):
	g.generation += 1
	g.hot.clear()
	g.replay = {}
	for k in g.original.keys():
		g[k] = g.original[k]
	g.original = {}

static func update_view(g):
	var s = g.s
	var goal = clampf((s.fighters[0].x+s.fighters[1].x)/8.0-384.0,-60.0,60.0)
	g.pan = lerpf(g.pan,goal,0.18)
	update_fx(g)

static func review_tick(g):
	var r = g.replay
	if r.ended or (r.paused and not r.step):
		return
	var steps = 1 if r.step else [1,2,4][r.speed]
	r.step = false
	for i in range(steps):
		if r.ended:
			break
		if B.motion_tick(g.s):
			g.motion += 1
		if J.resume_round(r,g.s,g.db):
			update_view(g)
	if r.ended and r.ok:
		sound(g,"win")

static func run_drill(g, slot, demo):
	Drill.reset(g,slot,demo)
	go(g,"fight")

static func drill_tick(g, player):
	var pair = Drill.inputs(g,player)
	if B.motion_tick(g.s):
		g.motion += 1
	B.step(g.s,g.db,pair[0],pair[1])
	update_view(g)
	var result = Drill.observe(g)
	if result in ["play","reset"]:
		run_drill(g,g.drill.slot,false)
		if result == "play":
			sound(g,"fight")
	elif result == "contact" and not g.drill.demo:
		sound(g,"ok")
		g.cfg.drills[g.guide] |= 1 << g.drill.slot
		g.dirty = true
	elif result == "complete":
		go(g,"mastered")
		sound(g,"win")

# The two machines each read their first keyboard, pad or touchscreen.
# Seat assignment only changes whose commands are sent to the match.
static func join(g,seat,left,right,stage,assist_left,assist_right):
	if g.live or not J.bounded(seat,0,1) or not J.bounded(left,0,g.db.size()-1) or not J.bounded(right,0,g.db.size()-1):
		return false
	if not J.bounded(stage,0,Arena.STAGES.size()-1) or typeof(assist_left) != TYPE_BOOL or typeof(assist_right) != TYPE_BOOL:
		return false
	g.invite = false
	g.mode = "online"
	g.seat = seat
	g.series = 0
	g.lesson = 0
	g.stage = stage
	g.players = [-1,-1]
	g.pick = [left,right]
	g.presidents = maxi(left,right) >= Cast.STARS.size()
	g.energy = false
	start(g)
	g.s.fighters[0].pad.assisted = assist_left
	g.s.fighters[1].pad.assisted = assist_right
	g.room = Link.create(g.s,seat)
	g.room.net.window = Link.R.RELAY_WINDOW
	g.live = true
	return true

static func drop(g,message):
	if g.live:
		go(g,"home")
		note(g,message)

static func link_state(g):
	var room = g.room
	if room.failed:
		drop(g,"Se perdió la sincronización")
	# A transport can receive "end" and "ack" in the same batch. Keep the
	# match alive until our own acknowledgement has left the outgoing queue.
	elif room.finished and room.out.is_empty():
		g.s = B.snapshot(room.net.known)
		g.live = false
		record(g)
		go(g,"result")
		sound(g,"win")
	elif room.paused and g.screen != "pause":
		go(g,"pause")
		sound(g,"pause")
	elif not room.paused and g.screen == "pause":
		go(g,"fight")
		g.resume = 35
		sound(g,"menu")

static func receive(g,packet):
	if not g.live:
		return false
	var accepted = Link.receive(g.room,packet)
	link_state(g)
	return accepted

static func linked_tick(g,mask):
	var room = g.room
	if room.finished:
		link_state(g)
		return
	Link.step(room,g.db,mask,g.tape)
	for frame in room.net.commits:
		g.s = frame
		if B.motion_tick(frame):
			g.motion += 1
		update_view(g)
		remember_finish(g)
	g.s = room.net.view
	link_state(g)

# The venue and confirmed round also drive replays and both online seats.
static func track(g):
	if g.screen == "radio":
		return Arena.MUSIC[g.track_id]
	if g.screen == "home" and not g.menu_music and g.time < 900:
		return "title"
	if g.screen == "result" and g.s.winner == 0 and g.mode in ["cup","survival"] and g.cfg[g.mode].is_empty():
		return "victory"
	if g.screen == "result" and g.s.winner == 0 and g.series == 2 and g.mode in ["arcade","campaign"]:
		return "victory"
	if g.screen in ["fight","pause","result","replay"] or g.screen in ["settings","guide"] and g.back_to == "pause":
		if g.s.round >= 2:
			return Arena.SECOND[g.stage]
		return Arena.TRACKS[g.stage]
	return "vals" if g.cfg.waltz else "menu"

# Presentation only. Neither the tape nor the network clock follows the score.
static func score_gain(g):
	if g.screen == "radio":
		return 0.95
	if g.duck > 0 and g.screen in ["fight","replay","result"]:
		return 0.20+0.40*maxf(0,1-g.duck/12.0)
	if g.screen == "voices" and g.listening > 0:
		return 0.10
	if g.screen == "pause" or g.screen in ["settings","guide"] and g.back_to == "pause" or g.screen == "replay" and g.replay.paused:
		return 0.27
	if g.screen in ["fight","replay"] and B.knockout(g.s):
		return 0.28
	if g.screen in ["fight","replay"] and g.s.phase == "fight" and mini(g.s.fighters[0].hp,g.s.fighters[1].hp) <= 250:
		return 0.86
	return 0.73 if track(g) in ["title","menu","vals"] else 0.72

static func quiet(g):
	return g.cfg.music == 0

# The KO pose already advances one in three ticks. Stretch those frames on
# the presentation clock only. Never slow lockstep, seeking or a time-out.
static func cinema_rate(g):
	if g.live or g.cfg.calm or g.screen not in ["fight","replay"]:
		return 1.0
	if g.screen == "replay" and (g.replay.paused or g.replay.step or g.replay.speed > 0):
		return 1.0
	if B.slow(g.s):
		var phase = (B.OUTRO-g.s.pause_ticks)/float(B.SLOW_END)
		return 0.52+0.48*phase*phase*phase
	return 1.0

# A live, local one-round showcase. Both sides submit normal controller
# masks. The short opening demonstrates a signature before both CPUs take over.
static func exhibit(g, left=0, right=1, venue=0):
	if g.live or not J.bounded(left,0,g.db.size()-1) or not J.bounded(right,0,g.db.size()-1) or not J.bounded(venue,0,Arena.STAGES.size()-1):
		return
	g.mode = "exhibition"
	g.players = [-1,-1]
	g.pick = [left,right]
	g.stage = venue
	g.presidents = true
	g.expanded = true
	g.energy = false
	g.series = 0
	g.seat = 0
	g.exhibit = {"ai":AI.init(),"elapsed":0}
	start(g)
	g.s.pause_ticks = 42
	g.s.fighters[0].x = 1190
	g.s.fighters[1].x = 1882
	g.s.fighters[0].meter = 100
	g.s.fighters[1].meter = 72

static func next_show(g):
	# 17 and 13 are coprime with the two catalogue sizes.
	exhibit(g,(g.pick[0]+17)%g.db.size(),(g.pick[1]+17)%g.db.size(),(g.stage+13)%Arena.STAGES.size())

static func show_tick(g):
	var s = g.s
	if s.phase == "done" or s.round > 1:
		next_show(g)
		return
	var a = 0
	var b = 0
	if s.phase == "fight":
		var n = g.exhibit.elapsed
		if n < 23:
			a = C.R if n < 17 else 0
			b = C.L if n < 17 else 0
		elif n == 23:
			a = C.X
		elif n > 64:
			a = AI.choose(g.exhibit.ai,s,g.db,0,2)
			b = AI.choose(g.cpu,s,g.db,1,2)
		g.exhibit.elapsed += 1
	if B.motion_tick(s):
		g.motion += 1
	B.step(s,g.db,a,b)
	update_view(g)

static func tick(g, p1, p2):
	g.time += 1
	g.wipe = maxi(0,g.wipe-1)
	g.listening = maxi(0,g.listening-1)
	g.duck = maxi(0,g.duck-1)
	g.notice = maxi(0,g.notice-1)
	if g.screen == "blind" and g.body_test and not g.study.paused:
		Cast.study_step(g)
	# Advance speech once per presentation tick, even for fast replays or
	# several network confirmations consumed on the same frame.
	if g.screen == "replay":
		if not g.replay.ended and (not g.replay.paused or g.replay.step):
			Cues.advance_quotes(g)
		review_tick(g)
		return
	if not g.screen in ["fight","pause","result"]:
		g.motion += 1
	if g.mode == "cup" and g.screen in ["fixture","fight"] and g.series < 2:
		cup_step(g,10)
	if g.screen != "fight":
		return
	if g.resume > 0:
		g.resume -= 1
		return
	if g.mode != "training":
		Cues.advance_quotes(g)
	if g.mode == "exhibition":
		if p1 != 0:
			action(g,"challenge")
		else:
			show_tick(g)
		return
	if g.live:
		linked_tick(g,p1|T.read(g.touch))
		return
	if g.mode == "drill":
		drill_tick(g,p1|T.read(g.touch))
		return
	var s = g.s
	if g.mode == "training":
		if not Lab.schedule(g.lab,p1,p2):
			return
		p1 = g.lab.pending[0]
		p2 = g.lab.pending[1]
		g.lab.pending = [0,0]
		Lab.remember(g)
		Cues.advance_quotes(g)
	if B.motion_tick(s):
		g.motion += 1
	var left = p1 | T.read(g.touch)
	var right = p2
	if g.mode == "tutorial":
		right = C.P if g.lesson == 3 and g.elapsed%80 == 30 and g.passed == 0 else 0
	elif g.mode == "training" and g.dummy < 4:
		right = [0,C.G,C.G|C.D,C.P if s.ticks%60 == 0 else 0][g.dummy]
	elif g.mode != "local":
		var skill = g.cfg.level
		if g.mode in ["cup","survival"]:
			skill = mini(2,g.cfg[g.mode][3]+(int(g.series/8.0) if g.mode == "survival" else 0))
		right = AI.choose(g.cpu,s,g.db,1,skill)
	if not s.practice:
		J.sample(g.tape,s,left,right)
	var prior_hp = s.fighters[1].hp
	B.step(s,g.db,left,right)
	if g.mode == "arcade" and g.presidents:
		Campaign.challenge(g)
	if g.mode == "campaign":
		Campaign.observe(g)
		if s.phase == "done":
			Campaign.finish(g)
	if g.mode == "training":
		Lab.log_step(g.lab,s,g.db,left,prior_hp)
	update_view(g)
	remember_finish(g)
	if g.mode == "tutorial":
		lesson_step(g)
	if s.phase == "done":
		if g.mode in ["cup","survival"]:
			advance_run(g)
		record(g)
		go(g,"result")
		sound(g,"win")

static func remap(g, code):
	var pad = g.device >= 2
	var list = g.cfg.pads[g.device%2] if pad else g.cfg.keys[g.device%2]
	if g.capture < 0 or pad and code in [9] or not pad and code in ["Escape","Enter","Space","Tab","F2","F3","F4","F6",""]:
		return
	var old = list[g.capture]
	for i in range(list.size()):
		if list[i] == code:
			list[i] = old
	if not pad:
		var other = g.cfg.keys[1-g.device]
		for i in range(other.size()):
			if other[i] == code:
				other[i] = old
				note(g,"J"+str(2-g.device)+"  /  "+LABELS[i]+"   →   "+old)
				break
	list[g.capture] = code
	g.capture = -1
	T.use_profile(g.cfg.pad,2,not T.classic(g.cfg.pad))
	g.dirty = true
	sound(g,"ok")

static func navigate(g, direction):
	var count = g.hot.size()
	if count == 0 or g.capture >= 0:
		return
	g.focus = (g.focus+direction+count)%count
	sound(g,"menu")

# Use the same cardinal codes as a standard gamepad. A held stick must
# cross the inner threshold before the next menu step, even after a scene change.
static func menu_stick(x, y, previous):
	var strength = maxf(absf(x),absf(y))
	if strength <= 0.32:
		return -1
	if previous != -1 or strength < 0.60:
		return previous
	if absf(x) > absf(y):
		return 14 if x < 0 else 15
	return 12 if y < 0 else 13

# Resolve directions against the actual touch targets. Within a row or
# column, prefer overlapping targets before moving to a diagonal neighbor.
static func steer(g, code):
	var count = g.hot.size()
	if count == 0 or g.capture >= 0 or code not in [12,13,14,15]:
		return
	g.focus = clampi(g.focus,0,count-1)
	# Keep the main column aligned when Arcade shares its row with Copas.
	if g.screen == "home" and ((code == 13 and g.focus in [2,3]) or (code == 12 and g.focus in [3,4])):
		g.focus += 1 if code == 13 else -1
		sound(g,"menu")
		return
	var origin = g.hot[g.focus]
	var forward = 1 if code < 14 else 0
	var side = 1-forward
	var direction = -1 if code in [12,14] else 1
	var best = -1
	var cost = 100000
	for i in range(count):
		var target = g.hot[i]
		var ahead = direction*(2*(target[forward]-origin[forward])+target[2+forward]-origin[2+forward])
		if ahead < 12:
			continue
		var cross = absi(2*(target[side]-origin[side])+target[2+side]-origin[2+side])
		var gap = maxi(0,cross-origin[2+side]-target[2+side])
		if gap > ahead:
			continue
		var score = ahead+cross+gap*3
		if score < cost:
			best = i
			cost = score
	if best < 0 and g.screen in ["select","books"] and count >= 25 and g.focus < 25:
		if code == 12 and g.focus < 5:
			best = g.focus+20
		elif code == 13 and g.focus >= 20:
			best = g.focus-20
	if best < 0:
		navigate(g,direction)
	else:
		g.focus = best
		sound(g,"menu")

static func hit_index(g, x, y):
	for i in range(g.hot.size()-1,-1,-1):
		var button = g.hot[i]
		if x >= button[0] and x < button[0]+button[2] and y >= button[1] and y < button[1]+button[3]:
			return i
	return -1

static func page(g, route, index):
	if Campaign.open_page(g,g.book_id,route,index):
		g.players = [-1,-1]
		g.presidents = true
		g.energy = false
		g.motion = 0
		go(g,"chapter")

static func action(g, act, arg: Variant=0):
	var cfg = g.cfg
	var pad = cfg.pad
	if act != "listen":
		sound(g,"menu")
	if act == "invite" and g.can_link:
		g.invite = true
	elif act == "events":
		go(g,"events")
	elif act == "resume_run" and arg in ["cup","survival"] and cfg[arg].size() == 5:
		prepare_run(g,arg,cfg[arg])
	elif act == "exhibit" and g.screen == "home":
		exhibit(g,0,1,g.stage)
	elif act == "show_next" and g.mode == "exhibition":
		next_show(g)
	elif act == "quick":
		var id = int(g.time/3.0)%g.db.size()
		matchup(g,id,false,int(g.time/11.0)%Arena.STAGES.size(),(id+1+int(g.time/7.0)%(g.db.size()-1))%g.db.size())
	elif act == "books":
		go(g,"books",g.book_id)
	elif act == "cover" and J.bounded(arg,0,Campaign.NAMES.size()-1):
		if g.screen == "home":
			g.hero = arg
		g.book_id = arg
		go(g,"cover")
	elif act == "read" and g.screen == "cover" and J.bounded(arg,0,Campaign.PARTS[g.book_id].size()-1):
		page(g,arg,cfg.books[Campaign.issue_id(g.book_id,arg)][0])
	elif act == "chapter" and g.screen in ["chapter","result"] and g.mode == "campaign":
		page(g,g.chapter.route,arg)
	elif act == "presidents":
		if g.screen == "home":
			g.mode = "cpu"
			g.series = 0
			g.lesson = 0
			g.seat = 0
		g.expanded = true
		g.presidents = true
		g.players = [-1,-1]
		go(g,"select",g.pick[g.seat])
	elif act == "style" and g.screen == "select" and g.presidents:
		g.energy = not g.energy
	elif act == "roster_page" and g.expanded and g.db.size() > 25:
		var first = 25 if g.region_page == 0 else 0
		var saved = g.pick[g.seat]
		go(g,"select",saved if saved >= first and saved < first+25 else first)
	elif act == "borrow":
		g.presidents = false
		g.energy = false
		g.players = [Cast.owner(g.pick[0],0,g.pick[1]),Cast.owner(g.pick[1],1,g.pick[0])]
		go(g,"select",g.pick[g.seat])
	elif act == "mode":
		g.mode = arg
		g.presidents = true
		g.energy = false
		g.players = [-1,-1]
		g.seat = 0
		g.series = 0
		g.lesson = 0
		go(g,"select",g.pick[0])
	elif act == "partner" and g.screen == "select" and g.expanded:
		var n = g.players[g.seat]
		g.players[g.seat] = 1-(n if n >= 0 else Cast.cast(g,g.seat))
	elif act == "fighter" and J.bounded(arg,0,g.db.size()-1):
		if g.presidents or arg < Cast.STARS.size():
			g.players[g.seat] = -1
		elif g.players[g.seat] < 0:
			g.players[g.seat] = Cast.owner(arg,g.seat,g.pick[1-g.seat])
		g.pick[g.seat] = arg
		if g.mode == "campaign":
			g.hero = arg
			g.book_id = arg
			go(g,"books",g.book_id)
		elif g.mode in ["survival","cup"]:
			g.pick[1] = (arg+1)%g.db.size()
			go(g,"stage",g.stage%6)
		elif g.seat == 0 and g.mode != "arcade":
			g.seat = 1
			if g.presidents:
				g.pick[1] = g.db[arg].kit.get("foe",arg^1)
			else:
				g.players[1] = 1-Cast.cast(g,0)
			go(g,"select",g.pick[1])
		else:
			if g.mode == "arcade":
				if not g.presidents:
					g.players[1] = 1-Cast.cast(g,0)
				var foe = g.db[arg].kit.get("foe",arg^1)
				if g.presidents:
					foe = Campaign.opponent(arg,foe)
				g.ladder = [foe,(arg+8)%g.db.size(),(arg+17)%g.db.size()]
				g.pick[1] = g.ladder[0]
			go(g,"stage",g.stage%6)
	elif act in ["next_plaza","prev_plaza"] and g.screen == "stage":
		var pages = int((Arena.STAGES.size()+5)/6.0)
		g.stage_page = (g.stage_page+pages+(1 if act == "next_plaza" else -1))%pages
		g.focus = 0
	elif act == "stage" and J.bounded(arg,0,Arena.STAGES.size()-1):
		g.stage = arg
		if g.mode in ["cup","survival"]:
			prepare_run(g,g.mode,[g.pick[0],g.stage,0,g.cfg.level,g.energy])
		elif g.mode == "arcade":
			go(g,"story")
		else:
			start(g)
	elif act == "start":
		start(g)
	elif act == "challenge":
		g.exhibit = {}
		g.mode = "cpu"
		start(g)
	elif act == "warmup":
		g.mode = "training"
		start(g)
	elif act == "continue":
		g.series += 1
		g.pick[1] = g.ladder[g.series]
		g.stage = (g.stage+1)%Arena.STAGES.size()
		go(g,"story")
	elif act == "retry":
		g.lesson = 0
		start(g)
	elif act == "wait_partner" and g.live:
		Link.decide(g.room,false)
	elif act == "pause":
		pause(g)
	elif act == "settings":
		g.back_to = g.screen
		g.section = 0
		go(g,"settings")
	elif act == "home":
		go(g,"home")
	elif act == "back":
		back(g)
	elif act == "language" and g.screen == "settings":
		cfg.language = (cfg.language+1)%UI.Words.NAMES.size()
		g.dirty = true
	elif act == "section":
		g.section = arg
		g.focus = arg
	elif act == "credits":
		go(g,"credits")
	elif act == "radio":
		g.disc_from = g.screen
		g.track_id = 0
		for i in range(Arena.MUSIC.size()):
			if Arena.MUSIC[i] == ("vals" if cfg.waltz else "menu"):
				g.track_id = i
		go(g,"radio")
	elif act == "tune" and g.screen == "radio":
		g.track_id = (g.track_id+arg+Arena.MUSIC.size())%Arena.MUSIC.size()
	elif act == "waltz" and g.screen == "radio":
		cfg.waltz = not cfg.waltz
		g.dirty = true
		for i in range(Arena.MUSIC.size()):
			if Arena.MUSIC[i] == ("vals" if cfg.waltz else "menu"):
				g.track_id = i
	elif act == "voices":
		g.archive_from = g.screen
		g.listen_id = g.guide if g.screen == "guide" and g.db[g.guide].kit.has("voice") else 0
		go(g,"voices")
	elif act == "record" and g.screen == "voices":
		g.listening = 0
		for i in range(g.db.size()):
			g.listen_id = (g.listen_id+g.db.size()+arg)%g.db.size()
			if g.db[g.listen_id].kit.has("voice"):
				break
	elif act == "listen" and g.screen == "voices":
		var clip = g.db[g.listen_id].kit
		if g.listening > 0:
			g.listening = 0
		elif cfg.voice == 0:
			note(g,"Sube Voces en Ajustes")
		else:
			g.listening = clip.phrase_frames
			g.sounds.append([clip.voice,100,cfg.voice,0])
	elif act == "listen_drill" and g.screen == "voices" and g.mode != "drill":
		g.guide = g.listen_id
		g.guide_tab = 0
		g.listening = 0
		Drill.enter(g,4)
		g.lab = Lab.init()
		g.tape = J.empty()
		run_drill(g,4,true)
	elif act == "test_pad":
		g.trial = TestPad.create(pad)
		go(g,"calibrate")
	elif act == "pad_report":
		go(g,"pad_report")
	elif act == "edit":
		g.control = 1
		go(g,"edit")
	elif act == "bind":
		g.device = 0
		g.bind_page = 0
		go(g,"bind")
	elif act == "capture":
		g.capture = arg
	elif act == "device":
		g.device = (g.device+1)%4
	elif act == "page":
		g.bind_page = 1-g.bind_page
	elif act in ["help","card"]:
		g.card_focus = arg if act == "card" else g.focus
		g.guide_tab = 0
		g.guide = arg if act == "card" else g.pick[0]
		g.back_to = g.screen
		go(g,"guide")
	elif act == "drill" and g.screen == "guide" and arg >= 0 and arg < Drill.TOTAL:
		Drill.enter(g,arg)
		g.lab = Lab.init()
		g.tape = J.empty()
		run_drill(g,arg,true)
	elif act == "next_style" and g.mode == "drill":
		Drill.leave(g)
		g.guide = (g.guide+1)%g.db.size()
		g.focus = 2
	elif act == "drill_back" and g.mode == "drill":
		Drill.leave(g)
	elif act == "demo" and g.mode == "drill":
		run_drill(g,g.drill.slot,true)
	elif act == "practice" and g.mode == "drill":
		run_drill(g,g.drill.slot,false)
	elif act == "next_drill" and g.mode == "drill":
		run_drill(g,(g.drill.slot+1)%Drill.TOTAL,true)
	elif act == "guide_tab":
		g.guide_tab = arg
	elif act == "book":
		g.guide = (g.guide+arg+g.db.size())%g.db.size()
	elif act == "challenge_body" and g.screen == "recognition" and g.body_test and arg in g.order:
		matchup(g,arg)
	elif act in ["test_art","test_duel","test_body"]:
		g.body_test = act == "test_body"
		g.duel_test = act == "test_duel"
		# A different order without perturbing the combat RNG.
		g.order = [0,1,2,3]
		if g.body_test:
			# Two bodies per round, anchored to the current study subject.
			g.order = [g.guide,g.db[g.guide].kit.get("foe",g.guide^1)]
		elif g.guide >= 4:
			var first = mini(g.db.size()-4,int(g.guide/4.0)*4)
			g.order = [first,first+1,first+2,first+3]
		var salt = (g.time*7+arg)%24
		for i in range(g.order.size()-1,0,-1):
			var j = salt%(i+1)
			salt = int(salt/float(i+1))
			var held = g.order[j]
			g.order[j] = g.order[i]
			g.order[i] = held
		g.blind = 0
		g.answers = []
		for i in range(g.db.size()):
			g.answers.append(0)
		g.revealed = false
		go(g,"blind")
	elif act in ["study_pause","study_frame"] and g.screen == "blind" and g.body_test:
		if act == "study_frame":
			g.study.paused = true
			Cast.study_step(g)
		else:
			g.study.paused = not g.study.paused
	elif act == "reveal" and g.screen == "blind":
		g.revealed = true
		g.focus = 0
		g.hot.clear()
	elif act == "assess" and g.screen == "blind" and g.revealed and g.blind < g.order.size() and J.bounded(arg,0,1):
		var id = g.order[g.blind]
		g.answers[id] = arg
		g.blind += 1
		g.revealed = false
		if g.blind == g.order.size():
			var stats = cfg.bodies if g.body_test else (cfg.profiles if g.duel_test else cfg.recognition)
			for i in g.order:
				if stats[i][1] < 1000000:
					stats[i][0] += g.answers[i]
					stats[i][1] += 1
			g.dirty = true
			go(g,"recognition")
		else:
			go(g,"blind")
	elif act == "history":
		g.archive = 0
		go(g,"history")
	elif act in ["watch","watch_ko"]:
		review(g,arg,act == "watch_ko")
	elif act == "playback":
		if g.replay.ended:
			restart_replay(g,g.replay.record,g.replay.origin > 0)
		else:
			g.replay.paused = not g.replay.paused
	elif act == "play_speed":
		g.replay.speed = (g.replay.speed+1)%3
	elif act == "play_step" and not g.replay.ended:
		g.replay.paused = true
		g.replay.step = true
	elif act == "older":
		g.archive = 0 if g.archive+6 >= cfg.history.size() else g.archive+6
	elif act == "boxes":
		g.boxes = not g.boxes
	elif act == "lab" and g.mode == "training":
		g.lab.open = not g.lab.open
		if not g.lab.open:
			g.rewind.clear()
			g.lab.rate = 0
			Lab.reset_sample(g.lab)
	elif act == "speed" and g.mode == "training":
		g.lab.open = true
		g.lab.rate = (g.lab.rate+1)%4
		g.lab.wait = 0
		g.lab.step = 0
	elif act == "frame" and g.mode == "training":
		g.lab.open = true
		g.lab.rate = 3
		g.lab.step = mini(g.lab.step+1,8)
		g.resume = 0
	elif act == "rewind" and g.mode == "training" and g.screen == "fight":
		if Lab.rewind(g,arg):
			# Discard live contacts but keep the restored command buffer.
			T.reset(g.touch)
			g.generation += 1
			g.haptic = 0
			g.notice = 0
			g.sounds.clear()
			sound(g,"menu")
		else:
			note(g,"Sin cuadros anteriores")
	elif act == "position" and g.mode == "training":
		g.rewind.clear()
		var rate = g.lab.rate
		var show = g.lab.open
		g.lab = Lab.init()
		g.lab.open = show
		g.lab.rate = rate
		g.s = B.create(g.pick[0],g.pick[1],true,false)
		g.s.fighters[0].x = 1416
		g.s.fighters[1].x = 1656
		g.cpu = AI.init()
		g.pan = 0
		g.film = 0
		g.shake = 0
		g.fx.clear()
		g.resume = 0
		clear_input(g)
	elif act == "dummy":
		g.rewind.clear()
		g.dummy = (g.dummy+1)%5
	elif act == "cycle":
		g.control = (g.control+1)%T.layout(pad).size()
	elif act == "adjust":
		var prior_size = pad.size.duplicate()
		var prior_space = pad.space
		var what = arg[0]
		var dir = arg[1]
		var id = T.IDS[T.slot(pad,g.control)] if what in ["size","alpha"] else ""
		if what == "size":
			pad.size[id] = clampi(pad.size.get(id,100)+5*dir,75,140)
		elif what == "alpha":
			pad.alpha[id] = clampi(pad.alpha.get(id,pad.opacity)+5*dir,20,100)
		elif what in ["sound","music","ambience","voice"]:
			cfg[what] = clampi(cfg[what]+10*dir,0,100)
		elif what == "quality":
			cfg.quality = (cfg.quality+dir+4)%4
			g.metrics = Pace.create()
		elif what == "level":
			cfg.level = (cfg.level+dir+3)%3
		elif what == "profile":
			g.rewind.clear()
			T.use_profile(pad,(pad.profile+dir+3)%3,pad.assist)
		elif what in ["dead","sense","opacity","vibration","space"]:
			var minimum = {"dead":5,"sense":50,"opacity":20,"vibration":0,"space":85}
			var maximum = {"dead":50,"sense":180,"opacity":100,"vibration":100,"space":120}
			pad[what] = clampi(pad[what]+5*dir,minimum[what],maximum[what])
		if what in ["size","space"]:
			var issue = placement_issue(pad)
			if issue != "":
				pad.size = prior_size
				pad.space = prior_space
				note(g,issue)
				return
		g.dirty = true
	elif act == "toggle":
		if arg in ["calm","fps","subtitles"]:
			cfg[arg] = not cfg[arg]
			if arg in ["fps","calm"]:
				g.metrics = Pace.create()
		elif arg == "extras":
			pad.extras = not pad.extras
			var issue = placement_issue(pad)
			if issue != "":
				pad.extras = not pad.extras
				note(g,issue)
				return
		elif arg == "assist":
			g.rewind.clear()
			T.use_profile(pad,2,T.classic(pad))
		else:
			pad[arg] = not pad[arg]
		g.dirty = true
	elif act == "preset":
		pad.coords = {}
		pad.size = {}
		pad.alpha = {}
		pad.space = 100
		g.dirty = true
	elif act == "reset_keys":
		cfg.keys = DEFAULT_KEYS.duplicate(true)
		cfg.pads = [DEFAULT_PAD.duplicate(),DEFAULT_PAD.duplicate()]
		g.dirty = true
		note(g,"Controles restaurados")
	elif act == "save_layout":
		if crowded(pad):
			note(g,placement_issue(pad))
		else:
			pad.touch = true
			g.dirty = true
			go(g,"settings")

static func cancel_drag(g):
	if g.drag >= 0:
		g.cfg.pad.coords = g.before_drag
		g.drag = -1

static func placement_issue(pad):
	return T.placement_issue(pad)

static func crowded(pad):
	return placement_issue(pad) != ""

static func back(g):
	if g.capture >= 0:
		g.capture = -1
	elif g.screen == "replay":
		end_review(g)
	elif g.screen == "mastered":
		Drill.leave(g)
	elif g.screen in ["fight","pause"]:
		pause(g)
	elif g.screen == "guide" and g.back_to == "select":
		go(g,"select",g.card_focus)
	elif g.screen in ["settings","guide"]:
		go(g,g.back_to)
	elif g.screen == "edit":
		action(g,"save_layout")
	elif g.screen == "radio":
		go(g,g.disc_from)
	elif g.screen == "voices":
		go(g,g.archive_from)
	elif g.screen in ["blind","recognition"]:
		go(g,"home")
	elif g.screen in ["bind","credits","pad_report","calibrate"]:
		go(g,"settings",g.section)
	elif g.screen == "chapter" or (g.mode == "campaign" and g.screen == "result"):
		go(g,"cover",g.chapter.route)
	elif g.screen == "cover":
		go(g,"books",g.book_id)
	elif g.screen == "books":
		g.mode = "campaign"
		g.seat = 0
		g.presidents = true
		g.energy = false
		go(g,"select",maxi(0,g.hero))
	elif g.screen == "fixture" or g.screen == "select" and g.mode in ["cup","survival"]:
		go(g,"events")
	elif g.screen == "select" and g.mode == "campaign":
		go(g,"home",2)
	elif g.screen == "select" and g.mode == "arcade":
		go(g,"home",3)
	elif g.screen == "select" and g.seat == 1:
		g.seat = 0
		go(g,"select",g.pick[0])
	elif g.screen == "stage":
		go(g,"select",g.pick[g.seat])
	elif g.screen == "select":
		go(g,"home",{"cpu":0,"local":1,"training":4,"tutorial":6}.get(g.mode,0))
	else:
		go(g,"home")

static func activate(g, idx=-1):
	if idx < 0:
		idx = g.focus
	if idx < g.hot.size() and idx >= 0:
		var it = g.hot[idx]
		action(g,it[4],it[5])

static func pointer(g, phase, finger, x, y, is_touch):
	if g.screen == "calibrate":
		if phase == 1 and y < 41:
			var idx = hit_index(g,x,y)
			if idx >= 0:
				activate(g,idx)
				return
		var pad = g.cfg.pad
		var chosen = T.pointer(g.touch,pad,T.layout(pad,g.margin),phase,finger,x,y)
		if chosen == 6:
			go(g,"pad_report")
			sound(g,"ok")
		elif TestPad.sample(g.trial,g.touch,phase,chosen,pad):
			g.haptic = pad.vibration
			sound(g,"ok")
		elif chosen > 0:
			g.haptic = pad.vibration
		return
	if g.screen == "fight":
		if g.mode == "exhibition":
			if phase == 1:
				var choice = hit_index(g,x,y)
				if choice >= 0:
					activate(g,choice)
				elif y < 70:
					pause(g)
			return
		if phase == 1 and g.mode == "training" and g.lab.open:
			var panel_button = hit_index(g,x,y)
			if panel_button >= 0 and (not g.cfg.pad.touch or T.nearest(T.layout(g.cfg.pad,g.margin),x,y) == -1):
				activate(g,panel_button)
				return
		if phase == 1 and is_touch and not g.cfg.pad.touch:
			g.cfg.pad.touch = true
			g.dirty = true
		var points = T.layout(g.cfg.pad,g.margin)
		if not g.cfg.pad.touch and T.nearest(points,x,y) != 6:
			return
		var chosen = T.pointer(g.touch,g.cfg.pad,points,phase,finger,x,y)
		if chosen == 6:
			pause(g)
		elif chosen > 0:
			g.haptic = g.cfg.pad.vibration
		return
	if g.screen == "edit" and g.drag >= 0:
		if finger != g.drag or phase == 1:
			return
		if phase == 2:
			T.set_pos(g.cfg.pad,g.control,x+g.drag_delta[0],y+g.drag_delta[1],g.margin)
		else:
			var error = placement_issue(g.cfg.pad)
			if phase == 3 or error != "":
				cancel_drag(g)
				if phase != 3:
					note(g,error)
			else:
				g.drag = -1
				g.dirty = true
		return
	if phase != 1:
		return
	var idx = hit_index(g,x,y)
	if idx >= 0:
		g.focus = idx
		activate(g,idx)
	elif g.screen == "edit" and g.drag < 0:
		var near = T.nearest(T.layout(g.cfg.pad,g.margin),x,y)
		if near >= 0:
			var origin = T.layout(g.cfg.pad,g.margin)[near]
			g.control = near
			g.before_drag = g.cfg.pad.coords.duplicate(true)
			g.drag_delta = [origin[0]-x,origin[1]-y]
			g.drag = finger

static func draw(v, g):
	g.hot.clear()
	UI.draw(v,g)
	UI.transition(v,g)
	if g.notice > 0:
		v.box(140,139,360,42,"#11112e",0.96)
		v.label(UI.word(g,g.notice_text),320,160,14,"#ffe580",0,350,1)
	if g.cfg.fps:
		v.box(1,340,55,18,"#11112e",0.87)
		v.label(str(g.frame_rate)+" FPS",28,349,10,"#fff2c8")
