extends RefCounted
const C = preload("res://src/input/commands.gd")
const B = preload("res://src/combat/bout.gd")
const HISTORY = 120
const VISUAL_CLOCKS = ["motion","pan","shake","film","caster","duck"]
const SPEEDS = ["1×","1/2×","1/4×","Pausa"]
const STEP_COUNTS = [1,2,4,0]
const NAMES = {"lp":"P ligero","lk":"K ligera","mp":"P medio","mk":"K media","hp":"P fuerte","hk":"K fuerte",
	"cp":"P bajo","ck":"Barrido","throw":"Agarre","ap":"P aéreo","ak":"K aérea","show":"Gesto"}
const STATES = {"idle":"En guardia","walk":"Paso","crouch":"Agachado","jump":"Salto","guard":"Guardia","dash":"Impulso",
	"startup":"Inicio","active":"Activo","recovery":"Recuperación","hitstun":"Impacto","blockstun":"Bloqueo","knockdown":"Derribo","ko":"K.O.","win":"Victoria"}

static func init():
	return {"open":false,"rate":0,"step":0,"pending":[0,0],"wait":0,"inputs":[],"last":-1,
		"damage":0,"total":0,"combo":0,"result":"Sin contacto","gap":"","key":"","age":0}

static func reset_sample(lab):
	lab.pending = [0,0]
	lab.step = 0
	lab.wait = 0

# Keep snapshots outside the lab to avoid recursively copying its timeline.
# This memory is only used while training with the data panel open.
static func remember(g):
	if not g.lab.open or g.s.phase != "fight":
		return
	var state = {"s":B.snapshot(g.s),"cpu":g.cpu.duplicate(true),"fx":g.fx.duplicate(true),"lab":g.lab.duplicate(true)}
	for key in VISUAL_CLOCKS:
		state[key] = g[key]
	if g.rewind.size() >= HISTORY:
		g.rewind.pop_front()
	g.rewind.append(state)

static func rewind(g, count):
	if g.rewind.is_empty() or count < 1:
		return false
	var pos = maxi(0,g.rewind.size()-count)
	var state = g.rewind[pos]
	for key in state.keys():
		g[key] = state[key]
	while g.rewind.size() > pos:
		g.rewind.remove_at(g.rewind.size()-1)
	g.lab.rate = 3
	reset_sample(g.lab)
	g.resume = 0
	return true

static func schedule(lab, left, right):
	# Preserve short taps during slow motion. Single stepping consumes only
	# attacks and directions waiting at the time of the next manual step.
	lab.pending[0] |= left
	lab.pending[1] |= right
	if lab.rate == 3:
		if lab.step <= 0:
			return false
		lab.step -= 1
		return true
	lab.wait += 1
	if lab.wait >= STEP_COUNTS[lab.rate]:
		lab.wait = 0
		return true
	return false

static func command(mask, face):
	var result = str(C.keypad(mask,face))
	var buttons = [C.P,C.MP,C.HP,C.K,C.MK,C.HK,C.G,C.S,C.X,C.THROW,C.SHOW]
	var captions = ["P","MP","HP","K","MK","HK","G","S","X","A","T"]
	for i in range(buttons.size()):
		if (mask & buttons[i]) != 0:
			result += captions[i]
	return result

static func describe(db, a, key):
	if key == "throw":
		return db[a.id].kit.grapple.name
	if key in NAMES:
		return NAMES[key]
	for j in range(B.KEYS.size()):
		if key == B.KEYS[j]:
			return db[a.id].kit.titles[j]
	return ""

# Distance to the first horizontal overlap of a neutral jab, in arena pixels.
# Other states use their own advice instead of promising a hit on a moving target.
static func jab_gap(db,a,b):
	if a.mode not in ["walk","idle"] or b.mode not in ["idle","guard","crouch"] or b.inv > 0 or b.tumble or a.y != 0 or b.y != 0:
		return -1
	var m = db[a.id].book.lp
	var end = a.x+a.face*4*B.reach(a,m)
	var distance = B.LIMIT+1
	for box in B.hurt(db,b):
		if box[1] < 4*m.top and box[3] > 4*m.bottom:
			var gap = box[0]-end if a.face == 1 else end-box[2]
			distance = mini(distance,gap)
	if distance > B.LIMIT:
		return -1
	# Touching edges alone do not count as a hit.
	return maxi(0,int((distance+4)/4.0))

static func log_step(lab, s, db, left, hp):
	var a = s.fighters[0]
	var b = s.fighters[1]
	if s.phase != "fight":
		return
	if lab.last != left:
		if left != 0:
			lab.inputs.append(command(left,a.face))
			if lab.inputs.size() > 6:
				lab.inputs.pop_front()
		lab.last = left
	if a.move != "":
		lab.key = a.move
		lab.age = a.age
	for e in s.events:
		if e.kind == "refill" and e.side == 1:
			lab.total += hp-lab.damage
			lab.damage = hp
		if e.kind == "start" and e.side == 0:
			lab.gap = ""
			lab.result = "Sin contacto"
		var impact = e.kind == "hit" and e.side == 0
		var blocked = e.side == 1 and e.kind in ["block","parry"]
		if not impact and not blocked:
			continue
		if b.combo < 2 or blocked:
			lab.total = 0
		lab.damage = maxi(0,hp-b.hp)
		lab.total += lab.damage
		lab.combo = b.combo if impact else 0
		lab.result = "Impacto" if impact else ("Preciso" if e.kind == "parry" else "Bloqueo")
		lab.gap = ""
		# Frame advantage assumes no cancel. Exclude floating, projectile,
		# reflection and knockdown contacts with a different recovery rule.
		if a.move != "" and a.y == 0 and b.y == 0 and not b.tumble and b.hold == 0 and e.detail != "orb" and b.mode in ["hitstun","blockstun"]:
			var m = B.move_data(db,a)
			var diff = b.stun-(m.start+m.active+m.recover-a.age)
			lab.gap = ("+" if diff > 0 else "")+str(diff)+"F"
