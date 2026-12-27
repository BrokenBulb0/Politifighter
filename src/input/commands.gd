extends RefCounted
# One bitfield per seat per simulation tick. Directions are absolute, commands relative.
const L = 1
const R = 2
const U = 4
const D = 8
const P = 16
const K = 32
const S = 64
const G = 128
const X = 256
const MP = 512
const MK = 1024
const HP = 2048
const HK = 4096
const SHOW = 8192
const THROW = 16384
const FISTS = 2576
const FEET = 5152
const ALL = 32767

static func fresh():
	return {"prev":0, "held":0, "edge":0, "history":[], "dir":5, "tap":0, "tap_age":0, "tech":0, "back_throw":false, "buf":"", "life":0, "dash":0, "guard_age":60, "assisted":true}

static func axis(mask):
	return int((mask & R) != 0) - int((mask & L) != 0)

static func keypad(mask, face):
	return 5 + axis(mask) * face + 3 * (int((mask & U) != 0) - int((mask & D) != 0))

static func motion(h, pattern):
	var k = pattern.size() - 1
	for i in range(h.size() - 1, -1, -1):
		var d = h[i].dir
		if d == 5:
			continue
		if d != pattern[k]:
			return false
		k -= 1
		if k < 0:
			return true
	return false

static func resolve(c, face, airborne, chain, meter):
	var hit = c.edge
	var x = axis(c.held) * face
	var duck = (c.held & D) != 0
	var punch = (hit & FISTS) != 0
	var kick = (hit & FEET) != 0
	if airborne:
		if punch or kick:
			return "ak" if kick else "ap"
		return ""
	if (hit & THROW) != 0 or ((punch or kick) and (c.held & FISTS) != 0 and (c.held & FEET) != 0):
		return "throw"
	if (hit & X) != 0:
		return "super" if meter >= 100 else ""
	if (hit & S) != 0:
		if duck:
			return "s3"
		if x == -1:
			return "s2"
		if x == 1:
			return "s1"
		return "s0"
	if punch or kick:
		if not c.assisted:
			if punch and meter >= 100 and motion(c.history, [2,3,6,2,3,6]):
				return "super"
			if punch and motion(c.history, [6,2,3]):
				return "s3"
			if punch and motion(c.history, [2,3,6]):
				return "s0"
			if motion(c.history, [2,1,4]):
				return "s2" if kick else "s1"
		if duck:
			return "ck" if kick else "cp"
		if (hit & HP) != 0:
			return "hp"
		if (hit & HK) != 0:
			return "hk"
		if (hit & MP) != 0:
			return "mp"
		if (hit & MK) != 0:
			return "mk"
		if c.assisted:
			if x < 0 or chain == 2:
				return "hk" if kick else "hp"
			if x > 0 or chain == 1:
				return "mk" if kick else "mp"
		return "lk" if kick else "lp"
	if (hit & SHOW) != 0:
		return "show"
	if (hit & U) != 0:
		return "jump"
	return ""

static func sample(c, mask, face, airborne, chain, meter, frozen):
	c.held = mask & ALL
	c.edge = c.held & ~c.prev
	c.prev = c.held
	c.dir = keypad(c.held, face)
	if not frozen:
		c.life = maxi(0, c.life - 1)
		c.tech = maxi(0, c.tech - 1)
		c.tap_age += 1
		c.guard_age += 1
		if c.life == 0:
			c.buf = ""
	for item in c.history:
		item.age += 1
	while c.history.size() > 0 and c.history[0].age > 26:
		c.history.pop_front()
	if c.history.size() == 0 or c.history[c.history.size()-1].dir != c.dir:
		c.history.append({"dir":c.dir, "age":0})
	if (c.edge & G) != 0:
		c.guard_age = 0
	var x = axis(c.held)
	var request = resolve(c, face, airborne, chain, meter)
	if request == "throw":
		c.tech = 7
		c.back_throw = x*face < 0
	if request == "super" or request.begins_with("s") and request != "show":
		c.history.clear()
	if x != 0 and (c.edge & (R | L)) != 0:
		if c.tap == x and c.tap_age <= 12 and request == "":
			request = "dash"
			c.dash = x
			c.tap = 0
		else:
			c.tap = x
		c.tap_age = 0
	if request != "":
		c.buf = request
		c.life = 6

static func consume(c):
	c.life = 0
	c.buf = ""
