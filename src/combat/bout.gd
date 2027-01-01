extends RefCounted
# Simulation only. Distances, velocity and acceleration are in quarter pixels.
const C = preload("res://src/input/commands.gd")
const FLOOR_LEFT = 152
const FLOOR_RIGHT = 2920
const CENTER = 1536
const LIMIT = 2016
const TOTAL = 5940
const RULES = 3
const OUTRO = 116
const SLOW_END = 54
const KEYS = ["s0","s1","s2","s3","super"]

static func library(data):
	var result = []
	for kit in data.kits:
		var book = {}
		for group in [data.normals,kit.specials]:
			for key in group.keys():
				var row = group[key]
				var m = {}
				for j in range(data.fields.size()):
					m[data.fields[j]] = row[j]
				if group == data.normals and key != "throw" and key != "show":
					m.reach += kit.bonus
					if kit.id == "milei":
						m.damage = int(m.damage * 0.93)
					if kit.id == "moreno":
						m.bottom = maxi(0, m.bottom - 11)
						m.top -= 7
						if key in ["lk","mk","hk","ck","ak"]:
							m.tag = "piston" if key != "ck" else "spin_low"
					if kit.has("strength"):
						m.damage = int(m.damage*kit.strength/100.0)
				if kit.has("mod") and kit.mod.has(key):
					for prop in kit.mod[key].keys():
						m[prop] = kit.mod[key][prop]
				book[key] = m
		result.append({"kit":kit, "book":book})
	return result

static func seat(id, side, energy, casual):
	var pad = C.fresh()
	pad.assisted = casual
	return {"id":id, "seat":side, "hp":1000, "meter":energy, "x":CENTER+(side*2-1)*448, "y":0,
		"face":1-2*side, "vx":0, "vy":0, "push":0, "move":"", "mode":"idle", "age":0,
		"hit":false, "landed":false, "stun":0, "tumble":false, "captured":false, "inv":0, "dash":0, "dash_x":0,
		"reverse":false, "hold":0, "armor":0, "beat":0, "combo":0, "chain":0, "buff":0, "counter":0, "spark":0, "pad":pad}

static func create(a, b, training=false, intro=true):
	var energy = 100 if training else 0
	return {"rules":RULES,"crossing":[], "fighters":[seat(a,0,energy,true),seat(b,1,energy,true)],"round":1, "points":[0,0],
		"ticks":0, "clock":TOTAL, "freeze":0, "phase":"intro" if intro else "fight", "pause_ticks":90,
		"winner":-1, "practice":training, "shots":[], "finisher":{}, "events":[], "last":"", "seed":71, "quiet":0}

static func emit(s, kind, side, x=0, y=0, detail=""):
	s.events.append({"kind":kind,"side":side,"x":x,"y":y,"detail":detail})

static func restart(s):
	var old = s.fighters
	for i in range(2):
		s.fighters[i] = seat(old[i].id,i,100 if s.practice else old[i].meter,old[i].pad.assisted)
	s.shots.clear()
	s.finisher = {}
	s.crossing.clear()
	s.freeze = 0
	s.quiet = 0
	s.clock = TOTAL
	s.winner = -1
	s.pause_ticks = 80
	s.phase = "intro"

static func cancel(f):
	f.move = ""
	f.reverse = false
	f.armor = 0
	f.beat = 0
	f.age = 0
	f.hit = false
	f.landed = false
	f.chain = 0

static func move_data(db, f):
	return db[f.id].book[f.move]

static func can_cancel(db, f, req, rules):
	if not f.landed or req == "" or f.age > move_data(db,f).start + 10:
		return false
	if req == "jump" or req == "dash":
		return false
	var m = move_data(db,f)
	var n = db[f.id].book[req]
	if f.y > 0:
		return rules >= 3 and f.move == "ap" and req == "ak"
	if req == "throw" or req == "show" or f.move == "throw":
		return false
	if n.power == 6:
		return m.power < 6
	return m.power < n.power and m.power <= 3 and n.power <= 5

static func begin(s, db, f, key):
	var kit = db[f.id].kit
	var c = f.pad
	if key == "jump":
		f.vy = kit.jump
		f.vx = C.axis(c.held) * (kit.walk+6)
		f.mode = "jump"
		emit(s,"jump",f.seat,f.x,0)
	elif key == "dash":
		f.dash = 10
		f.dash_x = c.dash
		if c.dash != f.face:
			f.inv = 4
		emit(s,"dash",f.seat,f.x,0)
	elif key != "" and db[f.id].book.has(key):
		if key == "super":
			if f.meter < 100:
				C.consume(c)
				return
			f.meter = 0
			emit(s,"super",f.seat,f.x,f.y,key)
		cancel(f)
		f.move = key
		f.reverse = key == "throw" and c.back_throw and s.rules >= 2
		var m = move_data(db,f)
		f.armor = m.get("armor",0)
		if m.has("inv"):
			f.inv = m.inv
		if m.tag in ["lift","rake","hydro","megaphone"]:
			f.inv = 4
		emit(s,"start",f.seat,f.x,f.y,m.tag)
	C.consume(c)

static func update_attack(s, db, f):
	var m = move_data(db,f)
	f.age += 1
	f.mode = "startup"
	var age = f.age - m.start
	if age > m.active:
		f.mode = "recovery"
	elif age > 0:
		f.mode = "active"
	# Hitstop freezes the age clock. Re-arm only at the authored beat,
	# never on subsequent ticks within the same window.
	if age > 1 and m.has("beats") and age in m.beats:
		f.hit = false
		f.beat += 1
		emit(s,"beat",f.seat,f.x,f.y,m.tag)
	if age == 1:
		f.armor = 0
		emit(s,"active",f.seat,f.x,f.y,m.tag)
		if m.has("shot"):
			var flight = m.shot
			s.shots.append({"owner":f.seat,"x":f.x+f.face*157,"y":flight[1],"dx":f.face*flight[0],"life":flight[2]})
			f.hit = true
		if m.has("jump"):
			f.vy = m.jump
			f.vx = f.face*m.get("drift",0)
		if m.tag == "orb":
			s.shots.append({"owner":f.seat,"x":f.x+f.face*170,"y":260,"dx":f.face*23,"life":87})
			f.hit = true
		if m.tag == "platform":
			f.buff = 360
		if m.tag in ["rake","lift","hydro","vault"]:
			f.vy = 26 if m.tag != "hydro" else 32
			f.vx = 8*f.face
	if age > -5 and age <= m.active:
		if m.has("run"):
			f.x += m.run*f.face
		elif m.tag in ["rush","turbo","storm"]:
			f.x += 31*f.face
		elif m.tag in ["slide","dance","spin","saw","vault"]:
			f.x += 13*f.face
		elif m.tag == "drive" and age <= 1:
			f.x += 6*f.face
	if f.age <= 4 and m.has("retreat"):
		f.x -= f.face*m.retreat
	if m.tag == "dance" and f.age <= 4:
		f.x -= 10*f.face
	if m.tag == "vault" and f.age <= 5:
		f.x -= 14*f.face

static func advance(s, db, f):
	var c = f.pad
	var kit = db[f.id].kit
	f.spark = maxi(0,f.spark-1)
	f.counter = maxi(0,f.counter-1)
	f.inv = maxi(0,f.inv-1)
	f.buff = maxi(0,f.buff-1)
	if f.move != "":
		var m = move_data(db,f)
		if f.age >= m.start + m.active + m.recover:
			cancel(f)
	if f.stun > 0:
		f.stun -= 1
		f.x += f.push
		f.push -= signi(f.push) * mini(3,absi(f.push))
		if f.stun == 0:
			f.push = 0
			if f.tumble:
				f.inv = 5
			f.tumble = false
			f.captured = false
	elif f.dash <= 0:
		f.combo = 0
		var request = c.buf
		# Two independent fingers rarely land on the same tick. The full throw
		# startup runs from the second press and is identical on every device.
		var chord = request == "throw" and f.age <= 2 and f.move in ["lp","mp","hp","lk","mk","hk","cp","ck"]
		if f.move == "" or chord or can_cancel(db,f,request,s.rules):
			if f.y == 0 and request in ["ap","ak"]:
				request = "lp" if request == "ap" else "lk"
			if request != "" and (f.y == 0 or request in ["ap","ak"]):
				begin(s,db,f,request)
		if f.move == "" and f.y == 0 and f.vy == 0 and f.dash == 0:
			var dx = C.axis(c.held)
			f.mode = "idle"
			if (c.held & C.D) != 0:
				f.mode = "crouch"
			elif (c.held & C.G) != 0:
				f.mode = "guard"
			elif dx != 0:
				f.mode = "walk"
				f.x += dx * (kit.walk if dx == f.face else kit.walk-2)
		elif f.move == "" and f.y > 0:
			f.mode = "guard" if s.rules >= 3 and (c.held & (C.G | C.D)) == C.G else "jump"
	if f.dash > 0:
		f.x += f.dash_x * kit.dash
		f.dash -= 1
		f.mode = "dash"
	if f.move != "":
		update_attack(s,db,f)
	if f.hold > 0:
		f.hold -= 1
		f.y = mini(284,f.y+20)
		f.vy = 0
		f.vx = 0
		if f.hold == 0:
			f.mode = "knockdown"
			f.tumble = true
			f.vy = -16
			f.push = -f.face*14
			s.freeze = maxi(s.freeze,4)
			emit(s,"discharge",1-f.seat,f.x,f.y+231,"mind")
	elif f.y > 0 or f.vy != 0:
		f.x += f.vx
		f.y = maxi(0,f.y+f.vy)
		f.vy -= 3
		if f.y == 0:
			f.vy = 0
			f.vx = 0
			emit(s,"land",f.seat,f.x)
			if f.move in ["ap","ak"]:
				cancel(f)
				f.stun = 3
				f.mode = "recovery"

static func orient(f, other):
	if f.move == "" and f.dash == 0 and f.stun == 0 and f.x != other.x:
		var next_face = signi(other.x - f.x)
		if f.face != next_face:
			f.pad.history.clear()
		f.face = next_face

# A reverse throw swaps the two fields over sixteen simulation ticks.
# Both endpoints were legal on contact, including throws from a corner.
# Hitstop freezes the route and the normal pushboxes return on landing.
static func cross_over(s):
	if s.crossing.is_empty():
		return
	var route = s.crossing
	var caster = s.fighters[route[0]]
	var target = s.fighters[1-route[0]]
	if caster.move != "throw" or not target.tumble:
		s.crossing.clear()
		return
	route[1] += 1
	var t = route[1]
	var progress = t*t*(48-2*t)
	var delta = int((route[3]-route[2])*progress/4096.0)
	caster.x = route[2]+delta
	target.x = route[3]-delta
	if t == 16:
		for f in s.fighters:
			f.face = signi(s.fighters[1-f.seat].x-f.x)
			f.pad.history.clear()
			f.pad.tap = 0
		s.crossing.clear()

static func separate(s, db):
	var a = s.fighters[0]
	var b = s.fighters[1]
	if a.x > b.x:
		a = s.fighters[1]
		b = s.fighters[0]
	a.x = clampi(a.x,FLOOR_LEFT,FLOOR_RIGHT)
	b.x = clampi(b.x,FLOOR_LEFT,FLOOR_RIGHT)
	var gap = 4*(db[a.id].kit.wide+db[b.id].kit.wide+6)
	if s.crossing.is_empty() and absi(b.y-a.y) < 320 and b.x - a.x < gap:
		a.x = clampi(int((a.x+b.x-gap)/2.0),FLOOR_LEFT,FLOOR_RIGHT-gap)
		b.x = a.x + gap
	elif b.x - a.x > LIMIT:
		a.x += int((b.x-a.x-LIMIT)/2.0)
		b.x = a.x + LIMIT
	orient(a,b)
	orient(b,a)

# Contact rectangles [left, bottom, right, top] in fixed-point space.
static func hurt(db, f):
	var kit = db[f.id].kit
	var w = kit.wide*4
	var h = kit.height*4-44
	if f.mode == "crouch" or f.move in ["cp","ck"] or (f.pad.held & C.D) != 0 and f.mode == "blockstun":
		h = int(h*0.57)
	if f.move != "":
		var attack = move_data(db,f)
		if attack.tag == "slide":
			h = 192
		elif attack.has("dip") and f.mode != "recovery":
			h = attack.dip*4
	if f.y > 0:
		h -= 40
	var boxes = [[f.x-w,f.y+28,f.x+w,f.y+h]]
	if kit.id == "moreno":
		boxes.append([f.x-w-56,f.y,f.x+w+60,f.y+148])
	else:
		boxes.append([f.x-w-18,f.y,f.x+w+18,f.y+76])
	if f.move != "" and f.mode == "active":
		var m = move_data(db,f)
		if m.power < 4:
			var end_x = f.x+f.face*int(m.reach*2.6)
			boxes.append([mini(f.x,end_x),f.y+4*m.bottom,maxi(f.x,end_x),f.y+4*m.top])
	return boxes

static func reach(f, m):
	return m.reach + (12 if f.buff > 0 and m.power < 4 else 0)

static func strike(db, f, inspect=false):
	if f.move == "" or f.mode != "active" or (f.hit and not inspect):
		return []
	var m = move_data(db,f)
	if m.level == "none" or m.tag == "orb" or m.has("shot"):
		return []
	var width = 4*reach(f,m)
	var near = -width if m.tag == "spin" or m.get("both",false) else 0
	var x1 = f.x + f.face*near
	var x2 = f.x + f.face*width
	return [mini(x1,x2),f.y+4*m.bottom,maxi(x1,x2),f.y+4*m.top]

static func overlaps(rect, boxes):
	if rect.size() != 4:
		return false
	for b in boxes:
		if b[0] < rect[2] and b[2] > rect[0] and b[1] < rect[3] and b[3] > rect[1]:
			return true
	return false

static func candidate(db, a, b):
	if b.inv > 0 or b.tumble:
		return ""
	var rect = strike(db,a)
	if rect.size() == 0:
		return ""
	if a.move == "throw" and (b.y > 0 or b.stun > 0 or absi(b.x-a.x) > 252):
		return ""
	return a.move if overlaps(rect,hurt(db,b)) else ""

static func break_throw(s):
	for f in s.fighters:
		cancel(f)
		f.dash = 0
		f.mode = "recovery"
		f.stun = 12
		f.push = -f.face*18
		f.pad.tech = 0
		C.consume(f.pad)
	s.freeze = 6
	emit(s,"tech",0,int((s.fighters[0].x+s.fighters[1].x)/2.0),268)

static func guarded(b, m, rules):
	if m.level == "throw" or b.dash > 0 or b.move != "":
		return false
	if b.stun > 0 and b.mode != "blockstun":
		return false
	var mask = b.pad.held
	var low = (mask & C.D) != 0
	if b.y > 0:
		# Back alone controls movement in the air. Supers always break air guard.
		return rules >= 3 and not low and (mask & C.G) != 0 and m.level != "low" and m.power < 6 and not b.tumble
	if m.level == "low" and not low or m.level == "high" and low:
		return false
	return (mask & C.G) != 0 or C.axis(mask)*b.face < 0

static func interrupt(f):
	cancel(f)
	f.dash = 0
	f.vx = 0
	f.vy = mini(0,f.vy)
	f.inv = 0
	f.hold = 0

static func counters(m):
	return m.tag in ["reprise","shield","reflect"] or m.get("reply",false)

# Damage in the guide is the full sum, including the rounding remainder.
static func portion(m, beat):
	if not m.has("beats"):
		return m.damage
	var count = float(m.beats.size())
	return int((beat+1)*m.damage/count)-int(beat*m.damage/count)

static func reward(f, m):
	f.meter = mini(100,f.meter+m.get("charge",0))
	f.hp = mini(1000,f.hp+m.get("heal",0))
	f.buff = maxi(f.buff,m.get("boost",0))

static func contact(s, db, a, b, key, bullet=false):
	var m = db[a.id].book[key]
	var beat = 0 if bullet else a.beat
	var last_hit = not m.has("beats") or beat+1 >= m.beats.size()
	var value = portion(m,beat)
	var sign_dir = 1 if a.x <= b.x else -1
	var px = b.x-sign_dir*62
	var py = b.y+4*clampi(m.bottom+20,26,db[b.id].kit.height-15)
	if not bullet:
		a.hit = true
	if m.level == "throw" and b.pad.tech > 0:
		break_throw(s)
		return
	if b.mode == "startup" and b.armor > 0 and m.level != "throw" and m.power < 6:
		b.armor -= 1
		b.hp = maxi(0,b.hp-int(value*0.35))
		b.spark = 4
		s.freeze = 5
		s.quiet = 0
		emit(s,"block",b.seat,px,py,"armor")
		return
	if b.mode == "active" and b.move != "" and m.level != "throw":
		var reply = move_data(db,b)
		if counters(reply):
			s.freeze = 8
			b.meter = mini(100,b.meter+13)
			b.inv = 10
			emit(s,"parry",b.seat,px,py,reply.tag)
			if reply.tag == "shield":
				b.buff = maxi(90,b.buff)
				b.hp = mini(1000,b.hp+18)
				return
			if reply.get("reply",false):
				reward(b,reply)
				if reply.damage == 0:
					return
				if not bullet and absi(a.x-b.x) >= reply.reach*4:
					return
			if bullet or absi(a.x-b.x) < reply.reach*4:
				interrupt(a)
				a.mode = "hitstun"
				a.hp = maxi(0,a.hp-reply.damage)
				a.stun = reply.stun
				a.push = -sign_dir*reply.push
				if reply.has("draw"):
					a.push = sign_dir*reply.draw
				a.combo = 1
				b.counter = 32
				b.landed = true
				b.hit = true
				b.age = reply.start+reply.active+12
				emit(s,"hit",b.seat,a.x,a.y+236,reply.tag)
				return
	if guarded(b,m,s.rules):
		var perfect = b.pad.guard_age <= 2 and b.stun == 0 and (b.pad.held & C.G) != 0
		b.stun = 4 if perfect else m.lock
		b.mode = "blockstun"
		b.push = sign_dir * (3 if perfect or not last_hit else maxi(5,m.push))
		b.meter = mini(100,b.meter+(11 if perfect else 5))
		a.meter = mini(100,a.meter+(0 if key == "super" else 4))
		s.freeze = 6
		if not perfect and m.power >= 4:
			b.hp = maxi(1,b.hp-int(value/16.0))
		if perfect and not bullet:
			a.push = -sign_dir*10
			a.x = clampi(a.x+2*a.push,FLOOR_LEFT,FLOOR_RIGHT)
		emit(s,"parry" if perfect else "block",b.seat,px,py,m.tag)
		return
	var punish = b.mode == "startup"
	if punish:
		a.counter = 32
	var count = b.combo + 1 if b.mode == "hitstun" else 1
	var scaling = maxi(44,100-13*maxi(0,count-1-beat)) + (12 if punish else 0)
	if a.buff > 0 and m.power < 4:
		scaling += 9
	interrupt(b)
	b.combo = count
	b.hp = maxi(0,b.hp-int(value*scaling/100.0))
	b.meter = mini(100,b.meter+(8 if last_hit else 1)+int(value/22.0))
	if key != "super":
		a.meter = mini(100,a.meter+(9 if last_hit else 1)+int(value/18.0))
	b.stun = m.stun + (3 if punish else 0)
	b.mode = "hitstun"
	b.spark = 5
	b.push = sign_dir * (m.push if last_hit else 2)
	if last_hit and m.power >= 4:
		reward(a,m)
		if m.has("draw"):
			b.push = -sign_dir*m.draw
		if m.has("launch"):
			b.tumble = true
			b.mode = "knockdown"
			b.vy = m.launch
	if m.tag == "pull":
		b.push = -sign_dir*49
	if m.tag == "mind":
		b.hold = 30
	if m.tag in ["sweep","spin_low","throw","lift","hydro","rake","megaphone","slide","wave","storm","platform"]:
		b.tumble = true
		b.mode = "knockdown"
		b.vy = 18 if m.tag != "throw" else 29
		if m.tag == "throw" and s.rules >= 2:
			b.captured = true
			var arc = db[a.id].kit.grapple
			b.vy = arc.lift
			b.push = sign_dir*arc.push
			if a.reverse:
				b.push = 0
				s.crossing = [a.seat,0,a.x,b.x]
	if b.y > 0 and b.hold == 0:
		b.vy = maxi(10,b.vy)
	if not bullet and a.move == key:
		a.landed = true
		a.chain = m.power if m.power < 3 else 0
	s.freeze = maxi(s.freeze,clampi(5+m.power,6,12) if last_hit else 4)
	s.quiet = 0
	emit(s,"hit",a.seat,px,py,m.tag)

static func resolve_hits(s, db):
	var a = s.fighters[0]
	var b = s.fighters[1]
	var x = candidate(db,a,b)
	var y = candidate(db,b,a)
	if x == "throw" and b.pad.tech > 0 or y == "throw" and a.pad.tech > 0:
		break_throw(s)
		return
	if x != "" and y != "":
		var p = db[a.id].book[x].power
		var q = db[b.id].book[y].power
		if p > q:
			y = ""
		elif q > p:
			x = ""
	if x != "":
		contact(s,db,a,b,x)
	if y != "":
		contact(s,db,b,a,y)
	for j in range(s.shots.size()-1,-1,-1):
		var shot = s.shots[j]
		shot.x += shot.dx
		shot.life -= 1
		var target = s.fighters[1-shot.owner]
		if target.inv == 0 and not target.tumble and overlaps([shot.x-56,shot.y-56,shot.x+56,shot.y+56],hurt(db,target)):
			contact(s,db,s.fighters[shot.owner],target,"s0",true)
			shot.life = 0
		if shot.life <= 0 or shot.x < 0 or shot.x > 3072:
			s.shots.remove_at(j)

# Count real 60 Hz ticks throughout the round break. Only the actors,
# impact and environment move at a third of the pace during a knockout.
static func knockout(s):
	return s.phase == "round_end" and mini(s.fighters[0].hp,s.fighters[1].hp) == 0

static func slow(s):
	return knockout(s) and OUTRO-s.pause_ticks < SLOW_END

static func motion_tick(s):
	return s.freeze == 0 and (not slow(s) or (OUTRO-s.pause_ticks)%3 == 0)

static func finish(s):
	var a = s.fighters[0]
	var b = s.fighters[1]
	if s.practice:
		if b.hp <= 0:
			emit(s,"refill",1)
		if a.hp <= 0 or b.hp <= 0 or s.quiet > 135:
			a.hp = 1000
			b.hp = 1000
			s.quiet = 0
		return
	if a.hp > 0 and b.hp > 0 and s.clock > 0:
		return
	s.winner = -1 if a.hp == b.hp else (0 if a.hp > b.hp else 1)
	if s.winner != -1:
		s.points[s.winner] += 1
	s.phase = "round_end"
	s.pause_ticks = OUTRO
	s.shots.clear()
	s.crossing.clear()
	if knockout(s) and s.winner != -1:
		var lead = s.fighters[s.winner]
		if lead.landed and lead.move != "":
			s.finisher = {"id":lead.id,"seat":lead.seat,"move":lead.move,"age":lead.age,"beat":lead.beat,"landed":true,
				"reverse":false,"buff":lead.buff,"face":lead.face,"y":lead.y,"vy":lead.vy,"elapsed":0}
	for f in s.fighters:
		cancel(f)
		f.hold = 0
		f.combo = 0
		f.counter = 0
		f.vx = 0
		f.vy = mini(18,f.vy)
		if f.hp == 0:
			f.vy = maxi(16,f.vy)
		f.mode = "win" if f.seat == s.winner else "ko"
	emit(s,"round_end",s.winner,0,0,"ko" if knockout(s) else "time")

static func step(s, db, left, right):
	s.events.clear()
	if s.phase == "done":
		return
	s.ticks += 1
	if s.phase != "fight":
		if s.phase == "round_end":
			# Preserve the final impact, then let airborne fighters land before the result.
			if s.freeze > 0:
				s.freeze -= 1
			elif motion_tick(s):
				if s.finisher.has("move"):
					s.finisher.elapsed += 1
				for f in s.fighters:
					f.spark = 0
					if f.y > 0 or f.vy > 0:
						f.y = maxi(0,f.y+f.vy)
						f.vy = f.vy-3 if f.y > 0 else 0
						if f.y == 0:
							emit(s,"land",f.seat,f.x)
		s.pause_ticks -= 1
		if s.pause_ticks <= 0:
			if s.phase == "intro":
				s.phase = "fight"
				emit(s,"fight",0)
			elif maxi(s.points[0],s.points[1]) >= 2:
				s.phase = "done"
			else:
				s.round += 1
				restart(s)
		return
	for f in s.fighters:
		C.sample(f.pad,left if f.seat == 0 else right,f.face,f.y > 0,f.chain,f.meter,s.freeze > 0)
	if s.freeze > 0:
		s.freeze -= 1
		return
	if not s.practice:
		s.clock = maxi(0,s.clock-1)
	s.quiet += 1
	for f in s.fighters:
		if s.practice:
			f.meter = 100
		advance(s,db,f)
	cross_over(s)
	separate(s,db)
	resolve_hits(s,db)
	finish(s)

static func snapshot(s):
	return s.duplicate(true)
