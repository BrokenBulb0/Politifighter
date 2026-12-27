extends RefCounted
## Reliable ordered transport adapter. All decisions use simulation ticks.
## Connection setup, consent and wall-clock timeouts belong to the platform.
const B = preload("res://src/combat/bout.gd")
const J = preload("res://src/playback/journal.gd")
const R = preload("res://src/net/rollback.gd")
const INTERVAL = 120

static func create(initial,seat):
	return {"net":R.create(initial,seat),"out":[],"ours":[],"other":[],"checkpoint":0,"checked":0,
		"paused":false,"pause_id":0,"ready":false,"partner":false,"failed":false,
		"agreed":false,"finished":false}

static func fail(room):
	room.failed = true
	return false

static func compare(room):
	while not room.ours.is_empty() and not room.other.is_empty():
		var a = room.ours.pop_front()
		var b = room.other.pop_front()
		if a[0] != b[0] or a[1] != b[1] or a[2] != b[2]:
			return fail(room)
		room.checked = a[1]
		if a[0] == "end":
			room.agreed = true
			room.out.append(["ack",a[1]])
	return true

static func checksum(s):
	var code = J.summary(s)+"/"+s.phase+"/"+str(s.freeze)+"/"+str(s.shots.size())
	for f in s.fighters:
		code += "/"+f.mode+"/"+f.move+"/"+str(f.age)+"/"+str(f.stun)+"/"+str(f.combo)
	return code

static func step(room,db,mask,tape):
	if room.paused or room.failed or room.finished:
		return
	var n = room.net
	var send = R.advance(n,db,mask,tape)
	if not send.is_empty():
		room.out.append(["i",send[0],send[1]])
	for s in n.commits:
		if s.ticks%INTERVAL == 0 or s.phase == "done":
			var report = ["end" if s.phase == "done" else "check",s.ticks,checksum(s)]
			room.ours.append(report)
			room.out.append(report)
			if room.ours.size() > 2 or not compare(room):
				fail(room)
				return
	# A projected end of a round must not reveal a result before confirmation.
	if n.view.phase != n.known.phase or n.view.round != n.known.round:
		n.view = B.snapshot(n.known)

static func freeze(room):
	room.paused = true
	room.pause_id += 1
	room.ready = false
	room.partner = false
	room.net.buffer = 0

static func request_pause(room):
	if not room.paused:
		freeze(room)
		room.out.append(["pause",room.pause_id])

static func decide(room,ready):
	if room.paused and room.ready != ready:
		room.ready = ready
		room.out.append(["ready" if ready else "hold",room.pause_id])
		if ready and room.partner:
			room.paused = false

static func receive(room,p):
	if room.failed or typeof(p) != TYPE_ARRAY or p.size() < 2 or p.size() > 3:
		return fail(room)
	var kind = p[0]
	var tick = p[1]
	var n = room.net
	if typeof(kind) != TYPE_STRING or not J.bounded(tick,1,2147483647):
		return fail(room)
	if kind == "i":
		if p.size() != 3 or not R.receive(n,tick,p[2]):
			return fail(room)
		return true
	if kind in ["check","end"]:
		if p.size() != 3 or typeof(p[2]) != TYPE_STRING or p[2].length() > 320:
			return fail(room)
		if tick < n.known.ticks-INTERVAL or tick > n.received or tick <= room.checkpoint or room.other.size() >= 2:
			return fail(room)
		if kind == "check" and tick != room.checkpoint+INTERVAL:
			return fail(room)
		room.other.append(p)
		room.checkpoint = tick
		return compare(room)
	if p.size() != 2:
		return fail(room)
	if kind == "ack" and room.agreed and tick == room.checked and not room.finished:
		room.finished = true
		return true
	if kind == "pause":
		if tick == room.pause_id and room.paused:
			return true
		if tick == room.pause_id+1 and not room.paused:
			freeze(room)
			return true
	# Consent can be withdrawn while the peer's confirmation is in flight.
	# Re-open the same pause if the other machine just started its countdown.
	if kind == "hold" and not room.paused and tick == room.pause_id:
		room.paused = true
		room.partner = false
		return true
	if kind in ["ready","hold"] and room.paused and tick == room.pause_id:
		room.partner = kind == "ready"
		if room.partner and room.ready:
			room.paused = false
		return true
	return fail(room)
