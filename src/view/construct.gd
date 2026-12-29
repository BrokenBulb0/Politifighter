extends RefCounted
# Independent fantasy machines. Only these drawings receive an animation.
# The editorial artwork never supplies frames, face layers or body parts.
const B = preload("res://src/combat/bout.gd")
const GROUND = 282
const HEIGHT = [100,98,84,94,94,94,86,110,99,98,68,74,70,99,96,38]
const PIVOT = [49,47,51,47,48,36,42,42,43,22,28,30,49,48,48,49]
const STEP = [0,1,0,8]
const WIND = {"lp":4,"mp":4,"hp":4,"cp":12,"ap":3,"lk":8,"mk":8,"hk":8,"ak":3,"ck":12,"throw":13,"s0":4,"s1":2,"s2":13,"s3":12,"super":4,"show":13}
const RELEASE = {"lp":5,"mp":5,"hp":6,"cp":5,"ap":6,"lk":10,"mk":9,"hk":9,"ak":11,"ck":10,"throw":6,"s0":5,"s1":6,"s2":13,"s3":7,"super":6,"show":7}
const SPECIAL = {"dance":9,"slide":10,"reprise":13,"lift":7,"saw":6,"rush":2,"vault":11,"rake":7,"orb":5,"pull":6,"reflect":13,"megaphone":7,"turbo":2,"spin":11,"shield":13,"hydro":7,"wave":5,"storm":6,"mind":7,"platform":13}

static func pose(g,f):
	var mode = f.mode
	var t = g.motion
	if mode == "ko":
		return 14 if f.y > 0 or g.s.freeze > 0 else 15
	if mode == "win":
		return 13 if g.s.pause_ticks > 56 else 7
	if mode in ["hitstun","knockdown"] or f.hold > 0:
		return 15 if f.tumble and f.y == 0 and f.vy <= 0 and f.hold == 0 else 14
	if mode in ["guard","blockstun"]:
		return 12 if (f.pad.held & 8) != 0 else 13
	if f.move != "":
		var m = B.move_data(g.db,f)
		var at = f.age-m.start
		var wind = WIND[f.move]
		var release = SPECIAL.get(m.tag,RELEASE[f.move])
		if g.db[f.id].kit.has("poses") and f.move in B.KEYS:
			release = g.db[f.id].kit.poses[{"s0":0,"s1":1,"s2":2,"s3":3,"super":4}[f.move]]
		if at <= 0:
			if f.move == "super":
				return 12 if f.age*3 < m.start else (13 if f.age*3 < m.start*2 else 4)
			if f.move == "hp" and f.age < 4:
				return 13
			if f.move == "hk" and f.age < 4:
				return 12
			return wind
		if at <= m.active:
			if f.move == "throw" and f.landed:
				return 7
			if m.has("beats") and not (f.beat == m.beats.size()-1):
				if at == m.beats[f.beat+1]-1 and g.s.freeze == 0:
					return 4 if release in [5,6,7] else 8
				if f.beat%2 == 0:
					return 5 if release in [6,7] else (6 if release == 5 else 9)
			return release
		var elapsed = at-m.active
		if f.move == "throw" and f.landed and elapsed < 9:
			return 7
		if elapsed*4 < m.recover:
			return release
		if f.y > 0:
			return 3
		if f.move in ["ck","cp"] or m.tag == "slide" or m.has("dip"):
			return 12
		if elapsed*4 < m.recover*3:
			if release in [9,10,11]:
				return 8
			if release == 7:
				return 12
			return 13
		return 0
	if mode == "crouch":
		return 12
	if mode == "dash":
		return 2
	if f.y > 0 or mode == "jump":
		return 3 if f.vy > -19 else 8
	if mode == "walk":
		return STEP[int(t/5.0)%4]
	if mode == "recovery":
		return 12
	if g.s.phase == "intro":
		return 12 if g.s.pause_ticks > 70 else (7 if g.s.pause_ticks > 48 else (13 if g.s.pause_ticks > 26 else 0))
	return 13 if not g.cfg.calm and (t+f.seat*29+f.id*7)%113 < 11 else 0

# The slide and heel kick may share an empty corner of a crop. The atlas
# records disjoint source strips to exclude all pixels of the adjacent cel.
static func blit(v,key,rect,left,top,w,h,flip):
	if rect.size() == 4:
		v.image(key,rect,left,top,w,h,flip,1.0)
		return
	for part in rect[4]:
		var dx = part[0]-rect[0]
		var dy = part[1]-rect[1]
		var x0 = roundi(w*dx/float(rect[2]))
		var x1 = roundi(w*(dx+part[2])/float(rect[2]))
		var y0 = roundi(h*dy/float(rect[3]))
		var y1 = roundi(h*(dy+part[3])/float(rect[3]))
		if x1 > x0 and y1 > y0:
			v.image(key,part,left+(w-x1 if flip else x0),top+y0,x1-x0,y1-y0,flip,1.0)

static func position(g,f,pan,frame):
	var kit = g.db[f.id].kit
	var x = roundi(f.x/4.0)-64-pan
	var y = GROUND-roundi(f.y/4.0)
	var rect = g.atlas.constructs[kit.machine][frame]
	var h = roundi((kit.height+10)*HEIGHT[frame]*0.01)
	if f.move == "cp" and frame == 5:
		h = roundi(kit.height*0.59)
	if f.move == "lk" and frame == 10:
		h = roundi(kit.height*0.6)
	var w = roundi(h*rect[2]/float(rect[3]))
	var anchor = roundi(w*PIVOT[frame]*0.01)
	if f.move in ["lp","lk","mp","mk","hp","hk","cp","ck","ap","ak"] and frame in [5,6,9,10,11]:
		# Place the end of the fist or boot on the forward edge of the
		# active hitbox, without stretching the pixel art.
		var reach = B.reach(f,B.move_data(g.db,f))
		anchor = w-reach
		if anchor < 6:
			anchor = 6
	if frame == 14:
		anchor += mini(8,f.stun)
	if frame == 15:
		anchor = roundi(w*0.54)
	return [x-(anchor if f.face > 0 else w-anchor),y-h,w,h]

static func shadow(v,g,f,pan):
	var x = roundi(f.x/4.0)-64-pan
	var spread = 25+g.db[f.id].kit.wide
	var k = clampf(1-f.y/900.0,0.51,1.0)
	v.oval(x,GROUND,spread*k+9,7*k,"#161332",0.31*k)
	v.oval(x,GROUND,spread*k,4*k,"#0d0c22",0.5*k)
	v.oval(x,GROUND,28*k,1.5,"#ffda44" if f.seat == 0 else "#66f4f4",0.82)

static func draw(v,g,f,pan):
	var key = g.db[f.id].kit.machine
	var frame = pose(g,f)
	var rect = g.atlas.constructs[key][frame]
	var p = position(g,f,pan,frame)
	blit(v,"bot-"+key,rect,p[0],p[1],p[2],p[3],f.face < 0)

static func socket(g,f,pan,foot=false):
	var kit = g.db[f.id].kit
	var x = roundi(f.x/4.0)-64-pan
	var y = GROUND-roundi(f.y/4.0)
	return [x+f.face*(kit.wide+10),y-(12 if foot else roundi(kit.height*0.6))]
