extends RefCounted
const C = preload("res://src/input/commands.gd")

static func roll(s, n):
	s.seed = int((s.seed * 48271) % 2147483647)
	return s.seed % n

# Recovery between decisions, in simulation ticks. All inputs still go
# through the same command reader, with the same hit and damage windows.
const TEMPO = [-6,-7,-5,-7,2,1,-6,8,-4,3,0,0,1,2,8,0,-7,3,1,1,0,-3,3,3,8]

static func init():
	return {"wait":0, "held":0, "last":0}

# Both sides use the public command channel, with a reaction cadence, no future inputs.
static func choose(bot, s, db, seat, level):
	if s.phase != "fight":
		bot.wait = 0
		return 0
	if s.freeze > 0:
		return bot.held
	if bot.wait > 0:
		bot.wait -= 1
		return bot.held
	var a = s.fighters[seat]
	var b = s.fighters[1-seat]
	var gap = int(absi(a.x-b.x)/4.0)
	var front = C.R if a.face == 1 else C.L
	var back = C.L if a.face == 1 else C.R
	var roll_by = roll(s,100)
	var kit = db[a.id].kit
	var style = kit.id
	var plan = kit.get("brain",{})
	bot.wait = maxi(2,[16,9,5][level]+roll(s,6)+TEMPO[a.id])
	bot.held = 0
	var danger = b.mode == "startup" or b.mode == "active" or s.shots.size() > 0
	if a.y > 0 and s.rules >= 3 and a.stun == 0 and gap < 92 and level > 0:
		if a.move == "ap" and a.landed:
			return C.K
		if not danger and a.move == "" and a.vy >= -4 and roll_by < 20*level:
			bot.wait = 6
			return C.P
	if danger and roll_by < [18,48,74][level] and (gap < 142 or b.move == "super" or s.shots.size() > 0):
		if a.y == 0 and level > 0 and plan.get("style","") == "counter" and gap <= 97 and b.mode == "startup" and b.move != "throw":
			var until = db[b.id].book[b.move].start-b.age
			if until >= db[a.id].book.s2.start and until <= 10 and roll_by < 26*level:
				return C.S | back
		bot.held = C.G
		if b.move != "" and db[b.id].book[b.move].level == "low":
			bot.held |= C.D
		return bot.held
	if a.stun > 0:
		return 0
	var finish_gap = 230 if style in ["bucaram","correa"] else 120
	if kit.has("brain"):
		var end = db[a.id].book.super
		finish_gap = end.reach+end.get("run",0)+8
	if a.meter == 100 and gap < finish_gap and roll_by < 47:
		return C.X
	if a.y > 0 and gap < 116:
		return C.K
	if b.y > 80 and gap < 107 and roll_by < 70:
		return C.D | C.S
	if a.chain > 0 and roll_by < [24,52,81][level]:
		return C.P if a.chain == 1 else C.HK
	if kit.has("brain"):
		if gap <= 60 and not danger and b.stun == 0 and b.y == 0 and roll_by < plan.throwrate:
			return C.THROW
		if gap > (148 if plan.style == "space" else 86) and gap < plan.range and s.shots.is_empty() and roll_by < plan.aggression:
			return C.S if plan.favored == 0 else C.S | front
		if plan.style == "space" and gap >= 80 and gap <= 145 and not danger and roll_by < 56:
			return C.S | front
		if plan.style == "space" and gap < 80 and roll_by > 79 and not danger:
			if gap < 61:
				return C.THROW | back
			bot.held = back
			return back
		if plan.style == "wall" and gap > 72 and gap < 104 and roll_by < 36:
			return C.S
		if plan.style == "rush" and gap < 75 and a.chain == 0 and roll_by >= 77:
			return C.P
		if plan.style == "tactical" and gap > 64 and gap < 126 and roll_by >= 75:
			return C.S | back
	if style == "milei" and gap < 91 and not danger and roll_by < 41:
		return C.S
	if style == "moreno" and gap > 76 and gap < 129 and roll_by < 52:
		return C.S | front
	if style == "correa" and gap > 87 and gap < 186 and roll_by < 48:
		return C.S | front
	if style == "bucaram" and gap > 78 and gap < 147 and roll_by < 45:
		return C.S | front
	if gap > 108:
		if style == "correa" and gap > 151 and roll_by < 37 and s.shots.size() == 0:
			return C.S
		if style == "milei" and gap < 195 and roll_by < 29:
			return front | C.S
		if style == "moreno" and gap < 185 and roll_by < 30:
			return C.S
		bot.held = front
		return front | C.U if roll_by >= 84 else front
	if gap > 74:
		if roll_by < 25:
			bot.held = front
			return front
		if roll_by < 48:
			return C.MK
		if roll_by < 76:
			return C.S | front
		return C.S
	if roll_by < [22,12,6][level]:
		bot.held = back
		return back
	if gap <= 61 and (b.mode == "guard" or roll_by < 20):
		var corner = a.x < 435 if a.face > 0 else a.x > 2637
		return C.THROW|back if level > 0 and corner else C.THROW
	if roll_by < 35:
		bot.held = C.G
		return C.G
	if roll_by < 48:
		return C.S | back
	if roll_by < 59:
		return C.D | C.K
	if roll_by < 74:
		return C.P
	if roll_by < 84:
		return C.HP
	return C.S if style != "correa" else C.D | C.S
