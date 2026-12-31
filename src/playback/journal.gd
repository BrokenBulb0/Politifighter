extends RefCounted
# One input sample for each real call to Bout.step. Render and menu time
# never enter this stream. The simulation is authoritative during review.
const B = preload("res://src/combat/bout.gd")
const C = preload("res://src/input/commands.gd")
const VERSION = B.RULES
const KEEP = 3
const MAX_TICKS = 36000
const MAX_RUNS = 8192

static func empty():
	return {"ver":VERSION,"ticks":0,"runs":[],"reset":true,"full":false,"summary":""}

static func sample(tape, s, left, right):
	if tape.full:
		return
	var count = tape.runs.size()
	if count == 0:
		tape.ver = s.rules
	if count >= MAX_RUNS or tape.ticks >= MAX_TICKS:
		tape.full = true
		tape.runs.clear()
		return
	tape.ticks += 1
	var flags = (1 if tape.reset else 0) | (2 if s.fighters[0].pad.assisted else 0)
	# Existing tapes use the same assistance on both seats. Bit 2 signals an
	# independent right-seat profile without changing the earlier encoding.
	if s.fighters[0].pad.assisted != s.fighters[1].pad.assisted:
		flags |= 4
	tape.reset = false
	if count > 0 and (flags & 1) == 0:
		var tail = tape.runs[count-1]
		if tail[1] == left and tail[2] == right and (tail[3] & 6) == flags and tail[4] == s.seed:
			tail[0] += 1
			return
	tape.runs.append([1,left,right,flags,s.seed])

static func summary(s):
	var result = str(s.ticks)+"/"+str(s.seed)+"/"+str(s.round)+"/"+str(s.clock)+"/"+str(s.winner)
	for f in s.fighters:
		result += "/"+str(f.id)+"/"+str(f.x)+"/"+str(f.y)+"/"+str(f.hp)+"/"+str(f.meter)+"/"+str(s.points[f.seat])
	return result

static func bounded(value, low, high):
	return typeof(value) == TYPE_INT and value >= low and value <= high

static func valid(tape):
	if typeof(tape) != TYPE_DICTIONARY or not bounded(tape.get("ver",-1),1,VERSION):
		return false
	if not bounded(tape.get("ticks",-1),1,MAX_TICKS) or typeof(tape.get("runs",0)) != TYPE_ARRAY:
		return false
	if typeof(tape.get("summary",0)) != TYPE_STRING or tape.summary.length() > 220:
		return false
	if tape.runs.size() == 0 or tape.runs.size() > MAX_RUNS:
		return false
	var duration = 0
	for row in tape.runs:
		if typeof(row) != TYPE_ARRAY or row.size() != 5:
			return false
		if not bounded(row[0],1,MAX_TICKS) or not bounded(row[1],0,C.ALL) or not bounded(row[2],0,C.ALL):
			return false
		if not bounded(row[3],0,7) or not bounded(row[4],0,2147483647):
			return false
		duration += row[0]
	return duration == tape.ticks and (tape.runs[0][3] & 1) != 0

static func start(row):
	return {"record":row,"index":0,"part":0,"paused":false,"ended":false,"ok":false,"speed":0,"step":false}

# Position the cursor immediately after a previously confirmed snapshot.
# The last run may have grown since the checkpoint was taken.
static func seek(replay,consumed):
	if consumed < 0 or consumed >= replay.record.tape.ticks:
		return false
	var runs = replay.record.tape.runs
	for i in range(runs.size()):
		if consumed < runs[i][0]:
			replay.index = i
			replay.part = consumed
			return true
		consumed -= runs[i][0]
	return false

static func resume_round(replay, s, db):
	var tape = replay.record.tape
	if replay.ended or replay.index >= tape.runs.size():
		return false
	var row = tape.runs[replay.index]
	if s.ticks == 0:
		s.rules = tape.ver
	if replay.part == 0 and (row[3] & 1) != 0:
		for f in s.fighters:
			f.pad = C.fresh()
			f.pad.assisted = (row[3] & 2) != 0
			if f.seat == 1 and (row[3] & 4) != 0:
				f.pad.assisted = not f.pad.assisted
	# CPU decisions are already encoded. Keep its deterministic seed to
	# support comparisons even after a branch or an interrupted match.
	s.seed = row[4]
	B.step(s,db,row[1],row[2])
	replay.part += 1
	if replay.part == row[0]:
		replay.index += 1
		replay.part = 0
	if s.phase == "done" or replay.index >= tape.runs.size():
		replay.ended = true
		replay.paused = true
		replay.ok = s.phase == "done" and summary(s) == tape.summary and s.ticks == tape.ticks
	return true
