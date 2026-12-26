extends SceneTree
# A failing condition exits nonzero even with assertions disabled.
const Boot = preload("res://src/platform/boot.gd")
const App = preload("res://src/app.gd")
const Combat = preload("res://src/combat/bout.gd")
const Cmd = preload("res://src/input/commands.gd")
const Pad = preload("res://src/input/touch.gd")
const Opponent = preload("res://src/ai/cpu.gd")
var failures = 0

func check(ok, reason):
	if not ok:
		failures += 1
		push_error(reason)

func _initialize():
	var g = App.create(Boot.read_json("res://data/league.json"),Boot.read_json("res://data/atlas.json"),true)
	check(g.db.size() == 4,"Four independent kits")
	var s = Combat.create(0,1,false,false)
	s.fighters[0].x = 1400
	s.fighters[1].x = 1620
	for step_id in range(5):
		Combat.step(s,g.db,Cmd.P,0)
	check(s.fighters[1].hp == 1000,"Startup hit too early")
	Combat.step(s,g.db,0,0)
	check(s.fighters[1].hp == 952 and s.freeze == 6,"First hit did not connect")
	var copy = Combat.snapshot(s)
	for i in range(130):
		Combat.step(s,g.db,Cmd.P if i%19 == 0 else 0,0)
		Combat.step(copy,g.db,Cmd.P if i%19 == 0 else 0,0)
	check(s == copy,"Snapshot diverged")
	var t = Pad.state()
	var pts = Pad.layout(g.cfg.pad)
	Pad.pointer(t,g.cfg.pad,pts,1,3,122,273)
	Pad.pointer(t,g.cfg.pad,pts,1,6,588,292)
	check(Pad.read(t) == (Cmd.R|Cmd.P),"Multitouch")
	Pad.pointer(t,g.cfg.pad,pts,0,3,0,0)
	check(Pad.read(t) == Cmd.P,"Touch release")
	Pad.reset(t)
	check(Pad.read(t) == 0,"Reset")
	var journal = []
	for i in range(4):
		for j in range(4):
			var fight = Combat.create(i,j)
			fight.seed = (i+1)*1709+j*37
			var a = Opponent.init()
			var b = Opponent.init()
			while fight.phase != "done" and fight.ticks < 36000:
				var left = Opponent.choose(a,fight,g.db,0,1)
				var right = Opponent.choose(b,fight,g.db,1,2)
				Combat.step(fight,g.db,left,right)
			check(fight.phase == "done","CPU stalled")
			journal.append([fight.ticks,fight.winner,fight.points,fight.fighters[0].hp,fight.fighters[1].hp])
	print("PF_TRACE ",JSON.stringify(journal))
	print("PF_NATIVE failures=",failures)
	quit(1 if failures > 0 else 0)
