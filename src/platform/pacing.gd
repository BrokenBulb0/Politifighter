extends RefCounted
## Measurement only. Wall-clock values never enter the simulator or a replay.
const COUNT = 240

static func create():
	return {"frames":[],"arrivals":[],"clock":-1,"step":0,"pending":-1}

static func disconnect_clock(stats):
	stats.clock = -1
	stats.pending = -1

static func active(g):
	if not g.cfg.fps or g.screen != "fight" or g.s.phase != "fight" or g.resume > 0:
		return false
	if g.mode == "training" and g.lab.rate != 0:
		return false
	return g.mode != "drill" and g.mode != "tutorial"

static func push(window,dt,steps):
	if window.size() >= COUNT:
		window.pop_front()
	window.append([dt,steps])

# Keep the first press of a frame. The next simulation step consumes all
# latched presses together, irrespective of the number of active devices.
static func press(g,us):
	if active(g) and g.metrics.pending < 0:
		g.metrics.pending = us

static func before_step(g,us):
	var p = g.metrics
	if p.pending >= 0:
		if active(g) and us >= p.pending:
			push(p.arrivals,us-p.pending,0)
		p.pending = -1

static func frame(g,us):
	var p = g.metrics
	if not active(g):
		disconnect_clock(p)
		return
	if p.clock >= 0 and us > p.clock and g.s.ticks >= p.step:
		push(p.frames,us-p.clock,g.s.ticks-p.step)
	p.clock = us
	p.step = g.s.ticks

# Compute the summary only when opening the pause panel. Values are in
# tenths of milliseconds. The percentile uses nearest rank, including ties.
static func summary(window):
	if window.is_empty():
		return [0,0,0,0,0,0]
	var total = 0
	var late = 0
	var steps = 0
	var ordered = []
	for row in window:
		total += row[0]
		steps += row[1]
		if row[0] > 25000:
			late += 1
		ordered.append(row[0])
	ordered.sort()
	var count = window.size()
	var median = ordered[int((count-1)/2.0)]
	var upper = ordered[ceilf(count*0.95)-1]
	var hz = 1000000.0/maxi(1,total)
	return [count,roundi(median/100.0),roundi(upper/100.0),late,roundi(count*hz),roundi(steps*hz)]

static func ms(tenths):
	return str(int(tenths/10.0))+"."+str(tenths%10)+" ms"
