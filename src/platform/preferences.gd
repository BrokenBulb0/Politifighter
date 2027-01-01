extends RefCounted
# Decode only known fields. A bad custom position or replay must not prevent
# opening the game, or destroy unrelated scores and bindings.
const Campaign = preload("res://src/modes/campaign.gd")
const J = preload("res://src/playback/journal.gd")
const T = preload("res://src/input/touch.gd")
const CFG_RANGE = {"best":[0,24],"crowns":[0,999999],"language":[0,4],"level":[0,2],"quality":[0,3],"sound":[0,100],"music":[0,100],"ambience":[0,100],"voice":[0,100]}
const PAD_RANGE = {"profile":[0,2],"dead":[5,50],"sense":[50,180],"opacity":[20,100],"vibration":[0,100]}

static func vector(seq,n):
	return typeof(seq) == TYPE_ARRAY and seq.size() == n

static func copy_fields(dest,src,flags,limits):
	for k in flags:
		if typeof(src.get(k,0)) == TYPE_BOOL:
			dest[k] = src[k]
	for k in limits.keys():
		var span = limits[k]
		if J.bounded(src.get(k,-1),span[0],span[1]):
			dest[k] = src[k]

static func valid_bindings(row,keyboard):
	if not vector(row,15):
		return false
	var used = []
	for item in row:
		if keyboard:
			if typeof(item) != TYPE_STRING or item.length() > 32 or item in ["","Enter","Tab","Escape","Space","F2","F3","F4","F6"]:
				return false
		elif not J.bounded(item,0,30) or item == 9:
			return false
		if item in used:
			return false
		used.append(item)
	return true

# Old saves allowed two actions on one physical key. Preserve both lists
# wherever possible, assigning only the collisions to free defaults.
static func separate_keys(rows,initial):
	for i in range(rows[1].size()):
		if rows[1][i] in rows[0]:
			for defaults in [initial[1],initial[0]]:
				for candidate in defaults:
					if candidate not in rows[0] and candidate not in rows[1]:
						rows[1][i] = candidate
						break
				if rows[1][i] not in rows[0]:
					break

static func geometry(src,classic):
	var pad = T.settings()
	pad.profile = 1 if classic else 0
	if typeof(src.get("extras",false)) == TYPE_BOOL:
		pad.extras = src.get("extras",false)
	if J.bounded(src.get("space",0),85,120):
		pad.space = src.space
	for kind in ["size","alpha","coords"]:
		var table = src.get(kind,0)
		if typeof(table) != TYPE_DICTIONARY:
			continue
		for id in T.IDS:
			if not table.has(id):
				continue
			var value = table[id]
			if kind == "size" and J.bounded(value,75,140):
				pad.size[id] = value
			elif kind == "alpha" and J.bounded(value,20,100):
				pad.alpha[id] = value
			elif kind == "coords" and vector(value,2) and J.bounded(value[0],-128,768) and J.bounded(value[1],0,360):
				pad.coords[id] = value.duplicate()
	if T.placement_issue(pad) != "":
		pad.coords = {}
		pad.size = {}
		pad.space = 100
	return {"size":pad.size,"alpha":pad.alpha,"space":pad.space,"coords":pad.coords,"extras":pad.extras}

static func history(dest,rows,count):
	if typeof(rows) != TYPE_ARRAY:
		return
	for i in range(maxi(0,rows.size()-32),rows.size()):
		var src = rows[i]
		if typeof(src) != TYPE_DICTIONARY or typeof(src.get("mode",0)) != TYPE_STRING:
			continue
		if src.mode not in ["local","cpu","arcade","online","campaign","cup","survival"] or not J.bounded(src.get("win",-1),0,1):
			continue
		if not J.bounded(src.get("a",-1),0,count-1) or not J.bounded(src.get("b",-1),0,count-1) or not J.bounded(src.get("arena",-1),0,23):
			continue
		if not vector(src.get("p",0),2) or not J.bounded(src.p[0],0,2) or not J.bounded(src.p[1],0,2):
			continue
		if src.p[src.win] != 2 or src.p[1-src.win] > 1:
			continue
		var row = {"mode":src.mode,"win":src.win,"a":src.a,"b":src.b,"arena":src.arena,"p":src.p.duplicate()}
		if typeof(src.get("presidents",0)) == TYPE_BOOL and src.presidents:
			row["presidents"] = true
			if typeof(src.get("energy",0)) == TYPE_BOOL:
				row["energy"] = src.energy
		elif vector(src.get("players",0),2) and J.bounded(src.players[0],-1,1) and J.bounded(src.players[1],-1,1):
			row["players"] = src.players.duplicate()
		if J.bounded(src.get("seconds",-1),0,36000):
			row["seconds"] = src.seconds
		if i >= rows.size()-J.KEEP and J.valid(src.get("tape",0)):
			row["tape"] = src.tape.duplicate(true)
		dest.append(row)

static func restore(cfg,saved):
	if typeof(saved) != TYPE_DICTIONARY or not J.bounded(saved.get("version",0),1,1):
		return false
	copy_fields(cfg,saved,["calm","fps","subtitles","played","waltz"],CFG_RANGE)
	for mode in ["cup","survival"]:
		var row = saved.get(mode,[])
		if vector(row,5) and J.bounded(row[0],0,24) and J.bounded(row[1],0,23) and J.bounded(row[2],0,2 if mode == "cup" else 23) and J.bounded(row[3],0,2) and typeof(row[4]) == TYPE_BOOL:
			cfg[mode] = row.duplicate()
	if not cfg.cup.is_empty():
		var expected = [0,3,4][cfg.cup[2]]
		var scores = saved.get("cup_scores",[])
		for i in range(expected):
			var score = scores[i] if vector(scores,expected) else -1
			cfg.cup_scores.append(int(score) if J.bounded(score,0,3) else -1)
	var p = saved.get("pad",0)
	if typeof(p) == TYPE_DICTIONARY:
		copy_fields(cfg.pad,p,["touch","mirror","assist","floating"],PAD_RANGE)
		var grid = geometry(p,T.classic(cfg.pad))
		for k in grid.keys():
			cfg.pad[k] = grid[k]
		if typeof(p.get("stored",0)) == TYPE_DICTIONARY:
			for name in ["six","two"]:
				if typeof(p.stored.get(name,0)) == TYPE_DICTIONARY:
					cfg.pad.stored[name] = geometry(p.stored[name],name == "six")
	var initial_keys = cfg.keys.duplicate(true)
	for kind in ["keys","pads"]:
		if vector(saved.get(kind,0),2):
			for i in range(2):
				if valid_bindings(saved[kind][i],kind == "keys"):
					cfg[kind][i] = saved[kind][i].duplicate()
	separate_keys(cfg.keys,initial_keys)
	if vector(saved.get("drills",0),4) or vector(saved.get("drills",0),cfg.drills.size()):
		for i in range(saved.drills.size()):
			if J.bounded(saved.drills[i],0,255):
				cfg.drills[i] = saved.drills[i]
	for group in ["recognition","profiles","bodies"]:
		if vector(saved.get(group,0),4) or vector(saved.get(group,0),cfg[group].size()):
			for i in range(saved[group].size()):
				var rec = saved[group][i]
				if vector(rec,2) and J.bounded(rec[1],0,1000000) and J.bounded(rec[0],0,rec[1]):
					cfg[group][i] = rec.duplicate()
	cfg.books = Campaign.restore(saved.get("books",[]))
	history(cfg.history,saved.get("history",[]),cfg.drills.size())
	return true
