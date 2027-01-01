extends RefCounted
## Pose selection is a pure read of the simulation. No separate tween clock
## to drift when paused, stepping practice, seeking a replay or rolling back.
const B = preload("res://src/combat/bout.gd")
const C = preload("res://src/input/commands.gd")
const GROUND = 282
const STARS = ["bucaram","milei"]
# Each drawing is registered by its own baseline, scale and pelvis anchor.
# Pages of nine: footwork, fists, kicks, jumps, reactions, finish, throw,
# signature moves, idle and synchronized throws. The two finish and signature pages differ.
const REST = [[72,73,74,75,76,77,78,79,80,72,72,72],[72,73,74,75,76,77,78,79,80,72]]
const ENTRY = [[71,64,45,46,63,2,0],[71,47,45,46,1,2,0]]
const WIN = [[0,1,63,45,46,46,71,64,46],[0,47,45,46,46,46,45,71,71]]
const WALK = [3,4,5,4]
const IMPACT = {"lp":10,"mp":11,"hp":13,"lk":19,"mk":20,"hk":22,"cp":16,"ck":25,"ap":33,"ak":34}
const NORMALS = {
	"lp":[[0,9],[9,0]],"mp":[[2,9,10],[10,9,0]],"hp":[[9,12,12,10],[13,14,2,9,0]],
	"lk":[[0,18],[18,0]],"mk":[[2,18,21],[23,18,0]],"hk":[[12,18,21,21],[20,23,18,2,0]],
	"cp":[[8,15],[15,8]],"ck":[[8,24,24],[25,24,26,8]],"ap":[[30,35],[35,31]],"ak":[[29,30,35],[35,30,31]]
}
# Startup / active / recovery. Attack contact is locked to the first
# simulation tick after startup for both simplified and classic inputs.
const LEADS = [{
	"s0":[[63,64],[65,65,64],[64,63,9,0]],
	"s1":[[2,15,24],[66],[66,24,26,8,2]],
	"s2":[[2,67],[67,61],[61,60,2,9]],
	"s3":[[15,68],[69,70],[70,29,31,32,2]],
	"super":[[45,46,47,48,49,50],[51,52,52,52],[52,53,51,49,2,0]],
	"show":[[64,45],[67,67,46],[64,71,2]]
},{
	"s0":[[47,48,53],[52,51,53],[53,48,47,2]],
	"s1":[[66,67,63,64],[65],[65,62,63,2,9]],
	"s2":[[2,63,21],[34,22],[34,30,31,32,2]],
	"s3":[[2,68],[69,70],[70,29,31,32,2]],
	"super":[[45,47,48,49,50],[51,52,52,53,52,51],[51,53,48,47,45,2,0]],
	"show":[[47,45],[46,46,45],[71,71,2]]
}]
const SUPPORT = {2:6,5:61,6:13,7:17,8:18,9:20,10:25,11:34,12:8,13:60}
const POWERS = {"orb":61,"pull":56,"reflect":60,"megaphone":17,"turbo":6,"spin":34,"shield":61,"hydro":17,"mind":57,"platform":57}

# The optional guest catalogue lends a move set. A guest never replaces
# either player's physical appearance, nameplate or victory portrait.
static func owner(id, seat, other):
	if id < STARS.size():
		return id
	if other < STARS.size():
		return 1 if other == 0 else 0
	return seat

static func duel(g):
	return g.presidents and g.energy

static func chosen(g,id,seat,other):
	if g.presidents:
		return id
	if id >= STARS.size() and g.players[seat] >= 0:
		return g.players[seat]
	return owner(id,seat,other)

static func index(g, f):
	return chosen(g,f.id,f.seat,g.s.fighters[1-f.seat].id)

static func cast(g, seat):
	return chosen(g,g.pick[seat],seat,g.pick[1-seat])

static func fighter(g, seat):
	return g.db[cast(g,seat)].kit

static func at(clip, tick, length):
	return clip[clampi(int(tick*clip.size()/float(maxi(1,length))),0,clip.size()-1)]

static func idle(a, tick, calm):
	if calm:
		return 0
	var loop = REST[a]
	return loop[int(tick/6.0)%loop.size()]

static func interval(f,m,clip):
	var n = f.age-m.start
	if n <= 0:
		return at(clip[0],f.age-1,m.start)
	if n <= m.active:
		return at(clip[1],n-1,m.active)
	return at(clip[2],n-m.active-1,m.recover)

static func attack(g, f, a):
	var m = B.move_data(g.db,f)
	var n = f.age-m.start
	var key = f.move
	if NORMALS.has(key):
		var phases = NORMALS[key]
		if n <= 0:
			return at(phases[0],f.age-1,m.start)
		if n <= m.active:
			return IMPACT[key]
		return at(phases[1],n-1-m.active,m.recover)
	if key == "throw":
		if not f.landed:
			return interval(f,m,[[9,54,81],[81],[81,54,2,0]])
		if n <= 3:
			return 81
		if n <= 6:
			return 55
		if n <= 9:
			return 82
		if f.reverse:
			return at([57,83,83,59,58,2,9],n-10,15)
		return at([57,56,58,58,2,9],n-10,15)
	if key == "show" or f.id == a:
		return interval(f,m,LEADS[a][key])
	# Guest moves retain their own timing, hit sequence and effects.
	var release = POWERS.get(m.tag,61)
	var kit = g.db[f.id].kit
	if kit.has("poses"):
		var step = {"s0":0,"s1":1,"s2":2,"s3":3,"super":4}[key]
		release = SUPPORT.get(kit.poses[step],61)
	if n <= 0:
		return at([2,15,56,57] if key == "super" else [9,2,12],f.age-1,m.start)
	if n <= m.active:
		if m.has("beats") and f.beat%2 == 1:
			return 11 if release != 11 else 13
		return release
	if f.y > 0:
		return 30 if f.vy > -9 else 31
	return at([release,2,9,0],n-1-m.active,m.recover)

# One clock drives both halves of a successful throw. Hitstop, replay,
# single-frame training and rollback cannot drift the two poses apart.
static func thrown(g,f):
	if not f.tumble:
		return -1
	var other = g.s.fighters[1-f.seat]
	if other.move == "throw" and other.landed:
		return other.age-B.move_data(g.db,other).start-1
	if f.mode == "ko" and g.s.finisher.get("move","") == "throw":
		return g.s.finisher.elapsed
	return -1

static func throw_height(g,f):
	if g.cfg.calm or duel(g):
		return 0
	var n = thrown(g,f)
	if n <= 0 or n >= 16 or f.y == 0:
		return 0
	# The grabbed fighter is invulnerable in this interval. Register the
	# lifted pelvis over the hands and meet the simulated floor on landing.
	return [0,1,4,10,21,34,46,53,58,59,56,50,37,24,13,5][n]

# Full-body South American sheets. Cell 0 stands 224 source pixels tall.
# Each pose has its own extremity, but all share the same ground pivot.
const CELL = [416,336,178,296]
const STRIKES = {
	"lp":[[1],[5],[1,0]],"mp":[[1,4],[6],[5,1,0]],"hp":[[1,4,4,5],[6],[5,1,0]],
	"lk":[[8],[9],[8,0]],"mk":[[1,8],[9],[8,1,0]],"hk":[[4,1,8,8],[9],[8,1,0]],
	"cp":[[1,12],[12],[12,1]],"ck":[[12,1],[10],[12,1,0]],
	"ap":[[11],[6],[5,11]],"ak":[[11,8],[9],[8,11]],
	"show":[[0,1],[19],[1,0]],"super":[[1,4,16,16,16],[17],[17,16,1,0]]
}

static func region(frame):
	return [(frame%4)*CELL[0],int(frame/4.0)*CELL[1],CELL[0],CELL[1]]

# Three authored phrases per super: gather, discharge and follow-through.
# The first discharge cel remains the measured contact. Each subsequent hit
# returns to that drawing on its real beat instead of running a second clock.
const SIGNATURE = {
	"mind":[[0,1,4,16,16],[17,17,6],[17,16,13,4,1,0]],
	"platform":[[0,4,12,16,16],[17,17,18],[17,4,13,1,0]],
	"marcha":[[2,3,4,16],[17,5,6],[6,5,4,3,2,0]],
	"vendaval":[[12,1,8,4,16],[17,7,4],[7,4,12,1,0]],
	"decretos":[[13,0,1,4,16,16],[17,5,16],[6,5,13,1,0]],
	"fundicion":[[1,12,4,4,16],[17,17,6],[6,5,4,13,1,0]],
	"saludo":[[0,13,4,7,16],[17,5,4],[5,4,13,0]],
	"oleaje":[[1,3,4,16],[17,6,4],[6,18,3,2,1,0]],
	"consenso":[[1,12,13,13,16],[17,13,13],[13,12,1,0]],
	"balcon":[[1,4,7,19,16],[17,7,16],[7,19,7,4,0]],
	"cabalgata":[[2,8,3,4],[17,18,3],[18,3,2,1,0]],
	"banquete":[[1,12,4,16],[17,8,4],[7,4,12,13,0]],
	"muralla":[[0,1,12,4,13,16],[17,13,13],[13,4,12,1,0]],
	"campanada":[[4,7,19,7,16],[17,7,16],[7,16,13,1,0]],
	"fichas":[[13,1,4,16,13],[17,13,4],[13,1,16,1,0]],
	"diagramas":[[2,1,4,16],[17,5,4],[5,6,4,1,0]],
	"verbo":[[1,4,7,5,16],[17,5,6],[5,7,4,13,0]],
	"geometria":[[12,13,4,8,16],[17,4,16],[4,8,13,1,0]],
	"red":[[1,4,13,16],[17,6,16],[6,16,13,0]],
	"escudomate":[[0,1,13,16],[17,17,13],[13,16,1,0]],
	"diagnostico":[[12,4,5,16],[17,5,4],[5,13,4,1,0]],
	"alo":[[1,7,4,16],[17,5,7],[7,4,5,1,0]],
	"autobus":[[1,12,3,18,16],[17,18,18],[18,3,12,1,0]]
}
const RHYTHMS = [[0,0,1,1,0,4,0],[1,1,0,0,1,13,1,0],[0,0,0,1,4,1],[0,1,1,0,13,0,0,1],[1,0,0,4,0,0,1],[0,1,0,0,1,1,0]]
const VICTORIES = [[1,4,7,19,19,7,19],[13,0,1,16,17,0,19],[12,1,0,4,7,19,19],[4,1,0,13,1,7,19]]
const OPENS = [[19,7,4,1,0,13,0],[3,2,3,2,0,1,0],[12,1,4,7,19,1,0],[13,1,0,5,4,1,0],[1,4,16,17,4,1,0]]

static func body_rest(a,tick,calm):
	if calm:
		return 0
	var clip = RHYTHMS[a%RHYTHMS.size()]
	return clip[int(tick/float(6+a%4))%clip.size()]

static func signature(f,m):
	var clip = SIGNATURE[m.tag]
	var elapsed = f.age-m.start
	if elapsed < 1 or elapsed > m.active or not m.has("beats"):
		return interval(f,m,clip)
	var last = 1
	var following = m.active+1
	for beat in m.beats:
		if beat <= elapsed:
			last = beat
		elif beat < following:
			following = beat
	# A compressed return in a rapid flurry still gets a full contact cel.
	return at(clip[1],elapsed-last,following-last)

static func body_attack(g,f):
	var m = B.move_data(g.db,f)
	if f.move == "super" and SIGNATURE.has(m.tag):
		return signature(f,m)
	if STRIKES.has(f.move):
		return interval(f,m,STRIKES[f.move])
	if f.move == "throw":
		if not f.landed:
			return interval(f,m,[[1,4],[5],[1,0]])
		var hold = f.age-m.start
		if hold <= 3:
			return 5
		if hold <= 7:
			return 16
		if hold <= 12:
			return 7
		return at([10,12,1,0] if f.reverse else [6,5,1,0],hold-13,12)
	var sheet = g.atlas.motions[g.db[f.id].kit.id]
	var frame = sheet.poses[{"s0":0,"s1":1,"s2":2,"s3":3}[f.move]]
	if frame == 18:
		return interval(f,m,[[1,12,2,3],[18,18,3],[3,2,1,0]])
	if frame == 17:
		return interval(f,m,[[1,4,16],[17,17,6],[17,5,1,0]])
	if frame in [7,9,10,11]:
		return interval(f,m,[[1,12,8 if frame == 9 else 4],[frame],[8 if frame == 9 else 12,1,0]])
	if frame == 13:
		return interval(f,m,[[0,1,4],[13],[13,1,0]])
	return interval(f,m,[[1,4,5 if frame == 6 else 1],[frame],[5 if frame == 6 else 4,1,0]])

static func body_pose(g,f,n):
	if n >= 0:
		if n < 4:
			return 14
		if f.y > 0:
			return 11 if n < 10 else 15
		return 15 if f.stun > 6 or f.mode == "ko" else 12
	if f.mode == "ko":
		return 14 if g.s.freeze > 0 or f.vy > 0 else 15
	if f.mode == "win":
		if g.s.finisher.has("move") and g.s.finisher.elapsed <= 18:
			var fin = g.s.finisher.duplicate()
			fin.age += fin.elapsed
			return body_attack(g,fin)
		if f.y > 0:
			return 11
		return at(VICTORIES[f.id%VICTORIES.size()],B.OUTRO-g.s.pause_ticks,69)
	if f.hold > 0:
		return 14
	if f.mode in ["hitstun","knockdown"]:
		if f.tumble:
			if f.y > 0 or f.vy > 0:
				return 14 if f.vy > 3 else 15
			return 15 if f.stun > 11 else (12 if f.stun > 5 else 1)
		return 14 if f.stun > 5 or f.spark > 0 else 1
	if f.mode in ["guard","blockstun"]:
		return 12 if (f.pad.held & C.D) != 0 else 13
	if f.move != "":
		return body_attack(g,f)
	if f.mode == "crouch":
		return 12
	if f.mode == "dash":
		return at([1,18,18,18,3] if f.dash_x == f.face else [1,4,3,2,1],9-f.dash,10)
	if f.mode == "jump" or f.y > 0:
		if f.vy > 30:
			return 8
		if f.y <= 48:
			return 12
		return 11 if f.vy > -19 else 8
	if f.mode == "walk":
		var step = int(g.motion/5.0)%4
		return [2,3,2,1][step if C.axis(f.pad.held)*f.face > 0 else 3-step]
	if f.mode == "recovery":
		return 1
	if g.s.phase == "intro":
		return at(OPENS[f.id%OPENS.size()],90-g.s.pause_ticks,77)
	return body_rest(f.id,g.motion+f.seat*19,g.cfg.calm)

static func body_box(x,y,height,flip,advance):
	var scale = height/224.0
	var w = roundi(CELL[0]*scale)
	var h = roundi(CELL[1]*scale)
	var anchor = roundi(CELL[2]*scale)-advance
	return [x-(w-anchor if flip else anchor),y-roundi(CELL[3]*scale),w,h]

static func body_position(g,f,frame,x,y):
	var kit = g.db[f.id].kit
	var height = kit.height+16
	var advance = 0
	var source = f
	if f.mode == "win" and g.s.finisher.has("move"):
		source = g.s.finisher
	if (f.mode == "active" or f.mode == "win") and IMPACT.has(source.move) and STRIKES[source.move][1][0] == frame:
		var tip = g.atlas.motions[kit.id].tips[frame]
		advance = B.reach(source,B.move_data(g.db,source))-roundi(height*tip[0]/224.0)
	return body_box(x,y,height,f.face < 0,advance)

static func pose(g,f):
	var a = index(g,f)
	var mode = f.mode
	var n = thrown(g,f)
	if a >= STARS.size():
		return body_pose(g,f,n)
	if n >= 0:
		if n < 4:
			return 84
		if f.y > 0:
			if n <= 7:
				return 85
			if n <= 12:
				return 86
			return 87 if f.y > 35 else 40
		if n < 17 or f.stun >= 7 and mode != "ko":
			return 88
		return 42 if mode == "ko" else 89
	if mode == "ko":
		if g.s.freeze > 0:
			return 38
		if f.y > 0:
			return 39 if f.vy > 0 else 40
		return 42 if g.s.pause_ticks <= 92 else (41 if g.s.pause_ticks <= 103 else 38)
	if mode == "win":
		if g.s.finisher.has("move"):
			var fin = g.s.finisher.duplicate()
			if fin.elapsed <= 18:
				fin.age += fin.elapsed
				return attack(g,fin,a)
		if f.y > 0:
			return 31
		if B.knockout(g.s):
			return at(WIN[a],B.OUTRO-g.s.pause_ticks-B.SLOW_END,60)
		return at(WIN[a],B.OUTRO-g.s.pause_ticks,100)
	if f.hold > 0:
		return 39 if f.hold > 12 else 40
	if mode in ["hitstun","knockdown"]:
		if f.tumble:
			if f.y > 0 or f.vy > 0:
				return 39 if f.vy > 3 else 40
			if f.spark > 0:
				return 38
			if f.captured and f.stun > 3:
				return 89 if f.stun < 8 else 88
			return 42 if f.stun > 11 else (43 if f.stun > 5 else 44)
		if f.spark > 0:
			return 36 if f.stun < 22 else 38
		return 37 if f.stun > 6 else 2
	if mode == "guard" or mode == "blockstun":
		if (f.pad.held & C.D) != 0:
			return 8
		return 60 if mode == "blockstun" else 7
	if f.move != "":
		return attack(g,f,a)
	if mode == "crouch":
		return 8
	if mode == "dash":
		if f.dash_x != f.face:
			return at([2,1,56,1,2],9-f.dash,10)
		return at([27,6,6,62,2] if a == 0 else [63,64,6,64,65],9-f.dash,10)
	if mode == "jump" or f.y > 0:
		if f.vy > 37:
			return 28
		if f.vy > 13:
			return 29
		if f.vy > -15:
			return 30
		return 31 if f.y > 32 else 32
	if mode == "walk":
		var beat = int(g.motion/5.0)%4
		return WALK[beat if C.axis(f.pad.held)*f.face > 0 else 3-beat]
	if mode == "recovery":
		return 32
	if g.s.phase == "intro":
		return at(ENTRY[a],90-g.s.pause_ticks,85)
	return idle(a,g.motion+f.seat*19,g.cfg.calm)

static func position(g,f,pan,frame):
	var x = roundi(f.x/4.0)-64-pan
	var y = GROUND-roundi(f.y/4.0)-throw_height(g,f)
	if index(g,f) >= STARS.size():
		return body_position(g,f,frame,x,y)
	var drawing = g.atlas.actors[STARS[index(g,f)]][frame]
	var rect = drawing[0]
	var h = drawing[1]
	var w = roundi(h*rect[2]/float(rect[3]))
	var anchor = roundi(w*drawing[2]/100.0)
	if f.mode == "active" and IMPACT.has(f.move):
		# Advance the planted pose until its leading knuckle or heel meets
		# the authored strike. Never stretch the torso or grow a limb.
		anchor = w-B.reach(f,B.move_data(g.db,f))
	elif f.mode == "win" and g.s.finisher.has("move"):
		var fin = g.s.finisher
		if IMPACT.has(fin.move) and IMPACT[fin.move] == frame:
			anchor = w-B.reach(fin,B.move_data(g.db,fin))
	return [x-(anchor if f.face > 0 else w-anchor),y-h,w,h]

# Only the rendering layer uses these offsets. The simulation, replay
# journal and rollback snapshots never depend on pixels in the atlas.
static func contact_height(g,f):
	if index(g,f) >= STARS.size():
		var kit = g.db[f.id].kit
		var frame = STRIKES[f.move][1][0]
		return roundi((kit.height+16)*g.atlas.motions[kit.id].tips[frame][1]/224.0)
	return g.atlas.actors[STARS[index(g,f)]][IMPACT[f.move]][3]

static func contact_point(g,event):
	if duel(g):
		return []
	if event.kind not in ["hit","block","parry"] or event.detail == "armor":
		return []
	var seat = event.side if event.kind == "hit" else 1-event.side
	var a = g.s.fighters[seat]
	if a.mode != "active" or not IMPACT.has(a.move):
		return []
	var m = B.move_data(g.db,a)
	if m.tag != event.detail:
		return []
	var b = g.s.fighters[1-seat]
	# At point blank the limb crosses the target. Keep sparks on the
	# target, and in front of a guard. Never extend past the artwork.
	var edge = 0 if event.kind == "hit" else g.db[b.id].kit.wide*4
	var distance = clampi((b.x-a.x)*a.face-edge,0,(B.reach(a,m)-3)*4)
	var y = clampi(a.y+4*contact_height(g,a),b.y+16,B.hurt(g.db,b)[0][3])
	return [a.x+a.face*distance,y]

static func shadow(v,g,f,pan):
	var x = roundi(f.x/4.0)-64-pan
	var span = 58 if f.tumble or f.mode == "ko" else 51
	var k = clampf(1-f.y/900.0,0.51,1.0)
	v.oval(x,GROUND,(span+11)*k,7*k,"#161332",0.31*k)
	v.oval(x,GROUND,span*k,4*k,"#0d0c22",0.5*k)
	v.oval(x,GROUND,28*k,1.5,"#ffda44" if f.seat == 0 else "#66f4f4",0.82)

static func draw(v,g,f,pan):
	var actor = index(g,f)
	var id = g.db[actor].kit.id
	var frame = pose(g,f)
	var rect = region(frame) if actor >= STARS.size() else g.atlas.actors[id][frame][0]
	var p = position(g,f,pan,frame)
	v.image("actor-"+id,rect,p[0],p[1],p[2],p[3],f.face < 0,1.0)

# The podium's feet stay at the emitter, but attacks, guard, landing, hurt
# and victory are evaluated from the same confirmed pose as a regular duel.
static func display_cel(v,g,actor,frame,center,ground,height,flip):
	var id = g.db[actor].kit.id
	if actor >= STARS.size():
		var p = body_box(center,ground,height,flip,0)
		v.image("actor-"+id,region(frame),p[0],p[1],p[2],p[3],flip,1.0)
		return
	var row = g.atlas.actors[id][frame]
	var rect = row[0]
	var h = roundi(height*row[1]/float(g.atlas.actors[id][0][1]))
	var w = roundi(h*rect[2]/float(rect[3]))
	var pivot = roundi(w*row[2]/100.0)
	v.image("actor-"+id,rect,center-(w-pivot if flip else pivot),ground-h,w,h,flip,1.0)

static func preview(v,g,actor,center,ground,height,flip):
	var t = g.motion+actor*19
	var frame = idle(actor,t,g.cfg.calm) if actor < 2 else body_rest(actor,t,g.cfg.calm)
	display_cel(v,g,actor,frame,center,ground,height,flip)

# Play one whole, timed move between guard cycles. The same move data is
# used in training. No synthetic input, sound, simulation or save mutation.
static func showcase(v,g,actor,center,ground,height,flip):
	var tick = g.time%192
	var key = "super" if tick < 114 else "s0"
	var age = tick-29 if tick < 114 else tick-113
	demonstrate(v,g,actor,key,age,center,ground,height,flip)

static func demonstrate(v,g,actor,key,age,center,ground,height,flip):
	var m = g.db[actor].book[key]
	if g.cfg.calm or age < 1 or age > m.start+m.active+m.recover:
		preview(v,g,actor,center,ground,height,flip)
		return
	var source = {"id":actor,"age":age,"move":key,"beat":0,"y":0}
	var frame = attack(g,source,actor) if actor < 2 else body_attack(g,source)
	display_cel(v,g,actor,frame,center,ground,height,flip)

static func socket(g,f,pan,foot=false):
	var x = roundi(f.x/4.0)-64-pan
	var y = GROUND-roundi(f.y/4.0)
	if foot:
		return [x+f.face*29,y-12]
	if duel(g):
		var bounds = B.hurt(g.db,f)[0]
		return [x+f.face*12,y-roundi((bounds[3]-f.y)/8.0)]
	if index(g,f) >= STARS.size():
		var cell = pose(g,f)
		var kit = g.db[f.id].kit
		var scale = (kit.height+16)/224.0
		var tip = g.atlas.motions[kit.id].tips[cell]
		if cell == 16:
			return [x+f.face*roundi(33*scale),y-roundi(95*scale)]
		if cell in [5,6,7,9,10,12,13,17,18]:
			var box_at = position(g,f,pan,cell)
			var lead = roundi((CELL[2]+tip[0])*scale)
			return [box_at[0]+(lead if f.face > 0 else box_at[2]-lead),y-roundi(tip[1]*scale)]
	if f.move == "super" and f.id < 2:
		var frame = pose(g,f)
		var box = position(g,f,pan,frame)
		# Local hand coordinates measured on the finish pages. Keep the
		# beam at the palms as Bucaram extends both arms and reverses facing.
		var anchors = [[42,34],[47,20],[84,36],[76,45],[46,64],[76,41],[96,24],[95,32],[94,29]]
		if f.id == 1:
			anchors = [[80,50],[77,19],[81,55],[59,61],[62,59],[51,16],[62,65],[72,43],[68,52]]
		var at_hand = anchors[clampi(frame-45,0,8)]
		return [box[0]+roundi(box[2]*(at_hand[0] if f.face > 0 else 100-at_hand[0])/100.0),box[1]+roundi(box[3]*at_hand[1]/100.0)]
	var low = f.mode == "crouch" or (f.mode == "blockstun" and (f.pad.held & C.D) != 0)
	return [x+f.face*36,y-(49 if low else 82)]

# An isolated bout makes the same fighter pose decisions as a match. The
# invisible opponent stays out of range. No sound, captions, RNG or user tape.
const STUDY_LENGTH = 240

static func study_step(g):
	var s = g.study.s
	if s.ticks >= STUDY_LENGTH:
		g.study.s = B.create(s.fighters[0].id,s.fighters[1].id,true,false)
		s = g.study.s
	var t = s.ticks
	var input = 0
	if t >= 44 and t < 67:
		input = C.G
	elif t == 76:
		input = C.MP
	elif t == 114:
		input = C.HK
	elif t == 166:
		input = C.SHOW
	B.step(s,g.db,input,0)

static func study_draw(v,g):
	var s = g.study.s
	var sample = {"s":s,"presidents":true,"energy":false,"players":[-1,-1],"cfg":g.cfg,"db":g.db,"atlas":g.atlas,"motion":s.ticks}
	var f = s.fighters[0]
	var frame = pose(sample,f)
	if f.id >= STARS.size():
		# All 20 drawings share a pivot. Keep the same scale across the loop.
		v.oval(150,291,81,7,"#0d0c22",0.6)
		v.image("actor-"+g.db[f.id].kit.id,region(frame),20,87,287,232,false,1.0)
		return
	var box = position(sample,f,0,frame)
	var id = STARS[f.id]
	var rect = g.atlas.actors[id][frame][0]
	var x = roundi((box[0]-roundi(f.x/4.0)+64)*1.4)
	var w = roundi(box[2]*1.4)
	var h = roundi(box[3]*1.4)
	v.oval(161,317,88,8,"#0d0c22",0.6)
	v.image("actor-"+id,rect,161+x,317-h,w,h,false,1.0)
