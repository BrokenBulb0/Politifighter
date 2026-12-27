extends RefCounted
const C = preload("res://src/input/commands.gd")
const IDS = ["stick","P","K","S","G","X","pause","MP","MK","HP","HK","A","T"]
const MASK = [0,16,32,64,128,256,0,512,1024,2048,4096,C.THROW,C.SHOW]
const CASUAL = [[86,273,53],[588,292,28],[526,311,26],[531,252,25],[468,288,24],[592,226,25],[320,69,17]]
const CLASSIC = [[82,276,51],[458,249,23],[458,305,23],[401,238,22],[401,296,23],[577,184,22],[320,69,17],[516,244,23],[516,300,23],[574,239,23],[574,295,23]]

const EXTRAS = [[468,229,23],[526,196,21]]
const SIX_EXTRAS = [[517,187,22],[458,191,20]]

static func settings():
	return {"profile":0,"mirror":false,"floating":false,"dead":23,"sense":100,"space":100,
		"opacity":67,"vibration":35,"coords":{},"size":{},"alpha":{},"touch":true,"extras":false,"assist":true,"stored":{}}

static func classic(cfg):
	return cfg.profile == 1 or (cfg.profile == 2 and not cfg.assist)

static func use_profile(cfg, profile, assist):
	var old = "six" if classic(cfg) else "two"
	cfg.profile = profile
	cfg.assist = assist
	var next_key = "six" if classic(cfg) else "two"
	if old == next_key:
		return
	cfg.stored[old] = {"coords":cfg.coords,"size":cfg.size,"alpha":cfg.alpha,"space":cfg.space,"extras":cfg.extras}
	var saved = cfg.stored.get(next_key,settings())
	cfg.coords = saved.coords
	cfg.size = saved.size
	cfg.alpha = saved.alpha
	cfg.space = saved.space
	cfg.extras = saved.extras

static func state():
	return {"digits":{},"origin":[0,0],"knob":[0,0],"stick":0,"latched":0,"pressed":0,"visible":false}

static func reset(t):
	t.digits = {}
	t.stick = 0
	t.pressed = 0
	t.latched = 0
	t.knob = [0,0]

# Keep the same IDs for saved controls across the 2- and 6-button layouts.
static func slot(cfg, i):
	return i+4 if i >= 7 and not classic(cfg) else i

static func layout(cfg, margin=0):
	var out = []
	var layout_data = CLASSIC if classic(cfg) else CASUAL
	var extra_data = SIX_EXTRAS if classic(cfg) else EXTRAS
	var count = layout_data.size()
	for i in range(count+(2 if cfg.extras else 0)):
		var item = layout_data[i] if i < count else extra_data[i-count]
		var id = IDS[slot(cfg,i)]
		var pos = cfg.coords.get(id,[item[0],item[1]])
		var x = pos[0]
		var y = pos[1]
		var r = int(item[2]*cfg.size.get(id,100)/100.0)
		if i != 0 and i != 6 and not cfg.coords.has(id):
			x = 533+(x-533)*cfg.space/100.0
			y = 270+(y-270)*cfg.space/100.0
		if i != 6:
			x += margin if i != 0 else -margin
		if cfg.mirror:
			x = 640-x
		out.append([clampi(roundi(x),r+5-margin,635+margin-r),clampi(roundi(y),r+5,355-r),r])
	return out

static func placement_issue(pad):
	# Validate narrow and expanded screens before a preference is persisted.
	for extra in [0,20,40,60,80]:
		var pts = layout(pad,extra)
		for i in range(pts.size()):
			var p = pts[i]
			if p[1]-p[2] < 41:
				return "Deja libre la parte superior"
			if p[1] >= 116 and p[1] <= 163 and p[0] >= 20 and p[0] <= 618:
				return "Deja libre el panel del editor"
			for j in range(i):
				var r = p[2]+pts[j][2]+2
				if dist2(p[0],p[1],pts[j]) < r*r:
					return "Separa los controles superpuestos"
	return ""

static func set_pos(cfg, i, x, y, margin=0):
	if cfg.mirror:
		x = 640-x
	if i != 6:
		x -= margin if i != 0 else -margin
	cfg.coords[IDS[slot(cfg,i)]] = [roundi(x),roundi(y)]

static func dist2(x, y, p):
	return (x-p[0])*(x-p[0]) + (y-p[1])*(y-p[1])

static func nearest(points, x, y):
	var best = -1
	var score = 1.0
	for i in range(points.size()):
		var p = points[i]
		var normalized = dist2(x,y,p)/float((p[2]+3)*(p[2]+3))
		if normalized <= score:
			score = normalized
			best = i
	return best

static func thumb(t, cfg, p, x, y):
	var dx = x-t.origin[0]
	var dy = y-t.origin[1]
	var size = sqrt(dx*dx+dy*dy)
	var scale = minf(1.0,p[2]*0.64/maxf(size,0.01))
	t.knob = [roundi(dx*scale),roundi(dy*scale)]
	t.stick = 0
	if size < maxf(3.0,p[2]*cfg.dead/float(cfg.sense)):
		return
	if absf(dx) >= absf(dy)*0.41421356:
		t.stick |= C.R if dx > 0 else C.L
	if absf(dy) >= absf(dx)*0.41421356:
		t.stick |= C.D if dy > 0 else C.U

static func refresh(t,cfg):
	t.pressed = 0
	for k in t.digits.keys():
		var i = t.digits[k]
		t.pressed |= t.stick if i == 0 else MASK[slot(cfg,i)]

static func held_by(t, i):
	for key in t.digits.keys():
		if t.digits[key] == i:
			return true
	return false

# phase 0 release, 1 press, 2 motion, 3 cancellation. Ownership is by pointer ID.
static func pointer(t, cfg, points, phase, finger, x, y):
	var key = str(finger)
	if phase == 0 or phase == 3:
		if t.digits.has(key):
			if phase == 3:
				t.latched &= ~(15 if t.digits[key] == 0 else MASK[slot(cfg,t.digits[key])])
			if t.digits[key] == 0:
				t.stick = 0
				t.knob = [0,0]
			t.digits.erase(key)
			refresh(t,cfg)
		return -1
	if phase == 2:
		if t.digits.has(key):
			var owned = t.digits[key]
			if owned == 0:
				t.latched &= ~15
				thumb(t,cfg,points[0],x,y)
			elif dist2(x,y,points[owned]) > pow(points[owned][2]*1.65,2):
				t.digits.erase(key)
			refresh(t,cfg)
		return -1
	if t.digits.has(key):
		return -1
	var i = nearest(points,x,y)
	if i == 6:
		return 6
	if cfg.floating and y > 147 and (x > 412 if cfg.mirror else x < 228) and i <= 0:
		i = 0
	if i < 0 or held_by(t,i):
		return -1
	if i == 0:
		t.origin = [x,y] if cfg.floating else [points[0][0],points[0][1]]
		thumb(t,cfg,points[0],x,y)
	t.digits[key] = i
	refresh(t,cfg)
	t.latched |= MASK[slot(cfg,i)] if i != 0 else t.stick
	return i

static func read(t):
	var value = t.pressed | t.latched
	t.latched = 0
	return value
