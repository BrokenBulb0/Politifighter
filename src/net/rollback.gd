extends RefCounted
## One ordered, reliable command stream per seat. Both peers run these rules.
## The host supplies only matchup settings and its own commands, never HP or a winner.
const B = preload("res://src/combat/bout.gd")
const C = preload("res://src/input/commands.gd")
const J = preload("res://src/playback/journal.gd")
const WINDOW = 8
# A server round trip may take longer than a direct data channel.
const RELAY_WINDOW = 16
const HELD = C.L | C.R | C.D | C.G

static func create(initial, seat):
	return {"window":WINDOW,"seat":seat,"known":B.snapshot(initial),"view":B.snapshot(initial),
		"local":[],"remote":[],"commits":[],"received":0,"sent":0,"forecast":0,
		"buffer":0,"stalled":false,"corrections":0,"stalls":0,"depth":0}

# A sender can be at most WINDOW inputs ahead of its peer. Reject impossible
# indices, out-of-range bitfields and duplicate packets before touching state.
static func receive(n,sequence,mask):
	if not J.bounded(sequence,1,2147483647) or not J.bounded(mask,0,C.ALL):
		return false
	if sequence != n.received+1 or sequence > n.sent+n.window:
		return false
	n.received = sequence
	if n.known.phase != "done":
		n.remote.append(mask)
	return true

static func pair(n,local_mask,remote_mask):
	return [local_mask,remote_mask] if n.seat == 0 else [remote_mask,local_mask]

# Retract all speculative steps. The input window is bounded even if a peer
# stops sending data. No presentation effect runs in this speculative loop.
static func rebuild(n,db):
	n.view = B.snapshot(n.known)
	for entry in n.local:
		entry[1] = n.forecast
		var input = pair(n,entry[0],n.forecast)
		B.step(n.view,db,input[0],input[1])
	n.depth = maxi(n.depth,n.local.size())

static func advance(n,db,mask,tape):
	n.commits.clear()
	if n.known.phase == "done":
		return []
	if n.local.size() >= n.window and n.remote.is_empty():
		# Preserve the first attack chord while waiting, including its direction.
		if n.buffer == 0 and (mask & ~HELD) != 0:
			n.buffer = mask & C.ALL
		n.stalled = true
		n.stalls += 1
		return []
	n.stalled = false
	var local_mask = n.buffer if n.buffer != 0 else mask & C.ALL
	n.buffer = 0
	n.sent += 1
	n.local.append([local_mask,-1])
	while not n.remote.is_empty() and not n.local.is_empty():
		var entry = n.local.pop_front()
		var confirmed = n.remote.pop_front()
		if entry[1] >= 0 and entry[1] != confirmed:
			n.corrections += 1
		var input = pair(n,entry[0],confirmed)
		J.sample(tape,n.known,input[0],input[1])
		B.step(n.known,db,input[0],input[1])
		n.commits.append(B.snapshot(n.known))
		# Avoid repeating an unconfirmed punch, jump or super.
		n.forecast = confirmed & HELD
		if n.known.phase == "done":
			n.local.clear()
			n.remote.clear()
			break
	rebuild(n,db)
	return [n.sent,local_mask]
