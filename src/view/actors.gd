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
	return g.presidents and maxi(g.pick[0],g.pick[1]) >= STARS.size()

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

static func pose(g,f):
	var a = index(g,f)
	var mode = f.mode
	var n = thrown(g,f)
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
	var id = STARS[index(g,f)]
	var frame = pose(g,f)
	var rect = g.atlas.actors[id][frame][0]
	var p = position(g,f,pan,frame)
	v.image("actor-"+id,rect,p[0],p[1],p[2],p[3],f.face < 0,1.0)

static func preview(v,g,actor,center,ground,height,flip):
	var id = STARS[actor]
	var frame = idle(actor,g.motion+actor*19,g.cfg.calm)
	var row = g.atlas.actors[id][frame]
	var rect = row[0]
	var h = roundi(height*row[1]/float(g.atlas.actors[id][0][1]))
	var w = roundi(h*rect[2]/float(rect[3]))
	v.image("actor-"+id,rect,center-roundi(w*0.5),ground-h,w,h,flip,1.0)

static func socket(g,f,pan,foot=false):
	var x = roundi(f.x/4.0)-64-pan
	var y = GROUND-roundi(f.y/4.0)
	if foot:
		return [x+f.face*29,y-12]
	if duel(g):
		var bounds = B.hurt(g.db,f)[0]
		return [x+f.face*12,y-roundi((bounds[3]-f.y)/8.0)]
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
	var sample = {"s":s,"presidents":false,"players":[-1,-1],"cfg":g.cfg,"db":g.db,"atlas":g.atlas,"motion":s.ticks}
	var f = s.fighters[0]
	var frame = pose(sample,f)
	var box = position(sample,f,0,frame)
	var id = STARS[f.id]
	var rect = g.atlas.actors[id][frame][0]
	var x = roundi((box[0]-roundi(f.x/4.0)+64)*1.4)
	var w = roundi(box[2]*1.4)
	var h = roundi(box[3]*1.4)
	v.oval(161,317,88,8,"#0d0c22",0.6)
	v.image("actor-"+id,rect,161+x,317-h,w,h,false,1.0)
