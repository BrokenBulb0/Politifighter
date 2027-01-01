extends SceneTree
# A failing condition exits nonzero even with assertions disabled.
const Boot = preload("res://src/platform/boot.gd")
const App = preload("res://src/app.gd")
const Combat = preload("res://src/combat/bout.gd")
const Cmd = preload("res://src/input/commands.gd")
const Pad = preload("res://src/input/touch.gd")
const Rollback = preload("res://src/net/rollback.gd")
const Opponent = preload("res://src/ai/cpu.gd")
var failures = 0
var operation_count = 0
var stills = []
var actors = {}

func lens(factor,_x,_y):
	check(factor >= 1.0 and factor <= 1.25,"Invalid KO camera zoom")
	operation_count += 1

func box(_x,_y,_width,_height,_color,_a=1.0):
	operation_count += 1

func edge(_x,_y,_x2,_y2,_width,_color,_a=1.0):
	operation_count += 1

func oval(_x,_y,rx,ry,_color,_a=1.0):
	operation_count += 1
	check(rx >= 0 and ry >= 0,"Negative oval size")

func ring(_x,_y,r,_width,_color,_a=1.0):
	operation_count += 1
	check(r >= 0,"Negative ring size")

func poly(points,_color,_a=1.0):
	operation_count += 1
	check(points.size() >= 6 and points.size()%2 == 0,"Malformed polygon")

func label(title,_x,_y,sz,_color,_align=0,_w=0,_style=0):
	operation_count += 1
	check(title is String and sz > 0,"Invalid caption")

func image(id,src,x,y,w,h,flip=false,alpha=1.0):
	operation_count += 1
	check(Boot.ASSETS.has(id) or Boot.SCENERY.has(id) or actors.has(id) or id=="editions" or id.begins_with("ultimas") or id.begins_with("sur") or id.begins_with("guardia"),"Unknown texture "+id)
	check(w > 0 and h > 0 and alpha >= 0 and alpha <= 1.0,"Invalid texture dimensions")
	if id in ["bucaram","milei","correa","moreno"] or id.begins_with("duel-") or id.begins_with("sur") or id.begins_with("guardia"):
		stills.append([id,src,x,y,w,h,flip,alpha])

func render_frame(g):
	operation_count = 0
	stills.clear()
	App.draw(self,g)
	check(operation_count > 12,"Empty screen "+g.screen)
	for button in g.hot:
		check(button[0] >= 0 and button[0]+button[2] <= 640 and button[1] >= 0 and button[1]+button[3] <= 360,"Control outside menu")
	g.sounds.clear()

func press(g,what,arg=null):
	render_frame(g)
	for button in g.hot:
		if button[4] == what and (arg == null or arg == button[5]):
			var x = button[0]+button[2]*0.5
			var y = button[1]+button[3]*0.5
			App.pointer(g,1,17,x,y,true)
			App.pointer(g,0,17,x,y,true)
			return
	check(false,"Missing "+str(what)+" on "+g.screen)

func check_screens(g):
	var test_game = g.duplicate(true)
	for extra in [0,80]:
		App.layout(test_game,extra,extra)
		for screen in ["home","select","stage","story","settings","credits","edit","bind","guide","blind","recognition","history","graduate","pause","fight"]:
			test_game.screen = screen
			for profile in range(3):
				test_game.cfg.pad.profile = profile
				test_game.section = profile
				render_frame(test_game)
	App.go(test_game,"home")
	press(test_game,"help")
	for j in range(test_game.db.size()):
		for chapter in range(3):
			press(test_game,"guide_tab",chapter)
			render_frame(test_game)
		press(test_game,"book",1)
	press(test_game,"back")
	App.action(test_game,"test_art")
	for j in range(4):
		press(test_game,"reveal")
		press(test_game,"assess",j%2)
	check(test_game.screen == "recognition","Recognition route")
	for i in range(test_game.cfg.recognition.size()):
		check(test_game.cfg.recognition[i][1] == (1 if i in test_game.order else 0),"Unexpected portrait result")
	press(test_game,"back")
	App.action(test_game,"test_duel")
	for j in range(4):
		check(test_game.duel_test and test_game.screen == "blind" and not test_game.revealed,"Duel test revealed a name")
		press(test_game,"reveal")
		press(test_game,"assess",1)
	for j in range(4):
		check(test_game.cfg.profiles[j] == [1,1],"Duel test result missing")
		check(test_game.cfg.recognition[j][1] == 1,"Portrait test changed")
	press(test_game,"back")
	App.action(test_game,"test_body")
	var old = test_game.s.duplicate(true)
	for j in range(2):
		check(test_game.body_test and test_game.order.size() == 2,"Two fighters per body test")
		press(test_game,"study_pause")
		App.tick(test_game,0,0)
		check(test_game.study.s.ticks == 0,"Paused body preview")
		press(test_game,"study_frame")
		check(test_game.study.s.ticks == 1,"Single body frame")
		press(test_game,"study_pause")
		for frame in range(240):
			App.tick(test_game,0,0)
			render_frame(test_game)
		check(test_game.s == old,"Body preview touched active game")
		press(test_game,"reveal")
		press(test_game,"assess",j)
	check(test_game.screen == "recognition" and test_game.study.is_empty(),"Body test should discard its bout")
	check(test_game.cfg.bodies[0][1] == 1 and test_game.cfg.bodies[1][1] == 1,"Standalone body test")
	press(test_game,"back")
	check(test_game.screen == "home","Exit study")
	for i in range(4):
		var match_vm = g.duplicate(true)
		press(match_vm,"mode","training")
		press(match_vm,"fighter",i)
		press(match_vm,"fighter",(i+1)%4)
		press(match_vm,"stage",i%2)
		check(match_vm.screen == "fight","Selection route")
		render_frame(match_vm)
		var art = stills.duplicate(true)
		check(art.size()==2,"Expected two fixed portraits in the HUD")
		for n in range(222):
			App.tick(match_vm,Cmd.R if n < 121 else Cmd.X,0)
			if n%4 == 0:
				render_frame(match_vm)
				check(art == stills,"Portrait changed with the combat clock")
		App.interrupt(match_vm)
		press(match_vm,"boxes")
		press(match_vm,"dummy")
		press(match_vm,"settings")
		press(match_vm,"section",1)
		press(match_vm,"adjust",["dead",1])
		press(match_vm,"edit")
		press(match_vm,"save_layout")
		check(match_vm.cfg.pad.dead == 28,"Settings action")
		press(match_vm,"back")
		press(match_vm,"pause")
		check(match_vm.screen == "fight" and match_vm.boxes and match_vm.dummy == 1,"Pause route")
		App.pause(match_vm)
		press(match_vm,"lab")
		press(match_vm,"pause")
		press(match_vm,"position")
		press(match_vm,"frame")
		App.tick(match_vm,Cmd.MP,0)
		for t in range(16):
			App.tick(match_vm,0,0)
		check(match_vm.s.ticks == 1 and match_vm.lab.key == "mp","Single step")
		for t in range(8):
			press(match_vm,"frame")
			App.tick(match_vm,0,0)
		check(match_vm.lab.result == "Bloqueo" and match_vm.lab.total == 0 and match_vm.lab.gap == "-2F","Inspect dummy guard")
		App.pause(match_vm)
		for t in range(4):
			press(match_vm,"dummy")
		press(match_vm,"pause")
		press(match_vm,"position")
		for t in range(9):
			press(match_vm,"frame")
			App.tick(match_vm,Cmd.MP if t == 0 else 0,0)
		check(match_vm.lab.total > 0 and match_vm.lab.gap == "+5F" and match_vm.s.freeze > 0,"Frame data actual contact")
		press_after_tutorial(g,i)

func press_after_tutorial(g,i):
	var t = g.duplicate(true)
	t.mode = "tutorial"
	t.pick = [i,(i+1)%4]
	App.start(t)
	for n in range(1300):
		if t.screen != "fight":
			break
		var combo = Cmd.P if t.elapsed == 0 else (Cmd.MP if t.elapsed == 12 else 0)
		var input = [Cmd.R,Cmd.U,Cmd.P,Cmd.G,combo,Cmd.S,Cmd.X][t.lesson]
		App.tick(t,input if t.passed == 0 else 0,0)
		if n%16 == 0:
			render_frame(t)
	check(t.screen == "graduate","Tutorial "+str(i))

func check(ok, reason):
	if not ok:
		failures += 1
		push_error(reason)

func check_replay(g):
	var vm = g.duplicate(true)
	vm.pick = [0,1]
	vm.mode = "cpu"
	App.start(vm)
	var a = Opponent.init()
	for n in range(16000):
		if vm.screen != "fight":
			break
		if n == 210:
			App.interrupt(vm)
			press(vm,"settings")
			press(vm,"adjust",["profile",1])
			press(vm,"back")
			press(vm,"pause")
		App.tick(vm,Opponent.choose(a,vm.s,vm.db,0,2),0)
	check(vm.screen == "result","Replay needs completed match")
	if vm.screen != "result":
		return
	var last = Combat.snapshot(vm.s)
	if mini(last.fighters[0].hp,last.fighters[1].hp) == 0:
		press(vm,"watch_ko",0)
		check(vm.screen == "replay" and vm.s.ticks > 0,"KO replay checkpoint")
		for n in range(350):
			App.tick(vm,0,0)
		check(vm.replay.ok,"KO replay diverged")
		press(vm,"back")
		check(vm.s == last,"KO replay changed result")
	check(App.restore(vm,Boot.unpack(JSON.parse_string(JSON.stringify(vm.cfg)))),"Restore preference format")
	press(vm,"watch",0)
	if vm.screen != "replay":
		check(false,"Replay not available")
		return
	press(vm,"play_speed")
	for n in range(9000):
		if vm.replay.ended:
			break
		if n == 300:
			App.interrupt(vm)
			var frozen = Combat.snapshot(vm.s)
			App.tick(vm,Cmd.P,0)
			check(vm.s == frozen,"Paused replay advanced")
			press(vm,"playback")
		App.tick(vm,Cmd.HK|Cmd.U,0)
	check(vm.replay.ok,"Replayed native results diverged")
	press(vm,"back")
	check(vm.screen == "result" and vm.s == last and vm.cfg.history.size() == 1,"Restore after replay")

func check_optional_touches(game):
	for profile in range(3):
		for hand in [false,true]:
			var g = game.duplicate(true)
			g.cfg.pad.profile = profile
			g.cfg.pad.mirror = hand
			press(g,"settings")
			press(g,"toggle","extras")
			var n = 11 if profile == 1 else 7
			var layout = Pad.layout(g.cfg.pad)
			check(layout.size() == n+2,"Extra controls missing")
			press(g,"back")
			g.mode = "training"
			App.start(g)
			for index in range(2):
				App.action(g,"position")
				var button = layout[n+index]
				App.pointer(g,1,10,layout[0][0]+30,layout[0][1],true)
				App.pointer(g,1,11,button[0],button[1],true)
				App.tick(g,0,0)
				check(g.s.fighters[0].move == ["throw","show"][index],"Shortcut action")
				App.pointer(g,0,11,0,0,true)
				check(g.touch.pressed == Cmd.R,"Shortcut cleared the stick")
				App.pointer(g,3,10,0,0,true)
				render_frame(g)
			var saved = Boot.unpack(JSON.parse_string(JSON.stringify(g.cfg)))
			check(App.restore(g,saved) and g.cfg.pad.extras and Pad.layout(g.cfg.pad) == layout,"Shortcut persistence")

func check_drills(game):
	var g = game.duplicate(true)
	App.go(g,"home")
	press(g,"help")
	for id in range(g.db.size()):
		for slot in range(8):
			if slot == 0 or slot == 5:
				press(g,"guide_tab",0 if slot == 0 else 1)
			press(g,"drill",slot)
			var seen = false
			for tick in range(168):
				if not g.drill.demo:
					break
				App.tick(g,Cmd.HK,0)
				seen = seen or g.drill.success > 0
				if tick == 40:
					render_frame(g)
			check(seen and not g.drill.demo and g.s.ticks == 0,"No demonstration for "+str([id,slot]))
			for tick in range(198):
				var move = [Cmd.S,Cmd.R|Cmd.S,Cmd.L|Cmd.S,Cmd.D|Cmd.S,Cmd.X,Cmd.P|Cmd.K,Cmd.L|Cmd.THROW,Cmd.THROW][slot]
				App.tick(g,move if tick == 74 else 0,0)
			check(g.screen == "mastered","Did not finish drill "+str([id,slot]))
			press(g,"drill_back")
		check(g.cfg.drills[id] == 255,"Unrecorded drill success")
		press(g,"book",1)
	press(g,"back")
	check(g.screen == "home" and g.cfg.history.is_empty(),"Drill left records in match history")

func check_rewind(game):
	var g = game.duplicate(true)
	g.mode = "training"
	g.pick = [2,3]
	App.start(g)
	App.action(g,"position")
	App.action(g,"lab")
	g.dummy = 4
	for i in range(52):
		App.tick(g,Cmd.X if i == 0 else 0,0)
	var past = [g.s,g.cpu,g.fx,g.lab.total,g.pan,g.motion].duplicate(true)
	for i in range(30):
		App.tick(g,Cmd.P if i%8 == 0 else 0,0)
	var later = [g.s,g.cpu,g.fx,g.lab.total,g.pan,g.motion].duplicate(true)
	press(g,"rewind",30)
	check(g.lab.rate == 3 and past == [g.s,g.cpu,g.fx,g.lab.total,g.pan,g.motion],"Native rewind lost state")
	for i in range(30):
		App.action(g,"frame")
		App.tick(g,Cmd.P if i%8 == 0 else 0,0)
	check(later == [g.s,g.cpu,g.fx,g.lab.total,g.pan,g.motion],"Restored frame sequence diverged")

func check_rollback(g):
	var expected = Combat.create(2,3,false,false)
	expected.fighters[1].pad.assisted = false
	var peer = Rollback.create(expected,0)
	var tape = App.J.empty()
	var left = [Cmd.R,Cmd.R,Cmd.P,0,Cmd.S,0,0,0]
	var right = [Cmd.L,Cmd.L,0,Cmd.D|Cmd.S,0,0,Cmd.G,0]
	for i in range(190):
		if i >= 3:
			var past = (i-3)%8
			check(Rollback.receive(peer,i-2,right[past]),"Accept remote row")
			Combat.step(expected,g.db,left[past],right[past])
		var wire = Rollback.advance(peer,g.db,left[i%8],tape)
		check(wire == [i+1,left[i%8]],"Outgoing input sequence")
		check(peer.known == expected,"Reconciled state differs at "+str(i))
	check(peer.corrections > 0 and peer.depth == 3,"Predictions were not corrected")
	check(not Rollback.receive(peer,peer.received,0),"Duplicate message")
	check(tape.ticks == expected.ticks and App.J.valid(tape),"Only confirmed frames on tape")
	for i in range(8):
		Rollback.advance(peer,g.db,Cmd.P,tape)
	check(peer.stalled and peer.local.size() == Rollback.WINDOW,"Stalled guest must bound prediction")

	var peers = [g.duplicate(true),g.duplicate(true)]
	for i in range(2):
		check(App.join(peers[i],i,0,1,0,true,false),"Open network match")
	for tick in range(375):
		if tick == 134:
			App.interrupt(peers[1])
		if tick == 139:
			for p in peers:
				check(p.screen == "pause","Both peers must wait")
				render_frame(p)
				App.pause(p)
		for p in peers:
			App.tick(p,Cmd.R if p.seat == 0 else Cmd.L,0)
		for i in range(2):
			for packet in peers[i].room.out:
				check(App.receive(peers[1-i],packet),"Ordered network packet")
			peers[i].room.out.clear()
		if tick == 234:
			render_frame(peers[1])
	# J2 paused before frame 134, J1 paused upon receiving that message.
	# Flush the sample in transit before comparing the same confirmed tick.
	check(peers[0].room.net.known.ticks+1 == peers[1].room.net.known.ticks,"One in-flight sample when pausing")
	App.tick(peers[0],Cmd.R,0)
	check(peers[0].room.net.known == peers[1].room.net.known,"Both peers reached the same step")
	check(peers[0].room.checked == 240 and peers[1].room.checked == 240,"Checkpoints agree")
	check(peers[0].tape == peers[1].tape,"Both players record the same tape")

func check_pacing(g):
	var vm = g.duplicate(true)
	vm.cfg.fps = true
	App.matchup(vm,1,true)
	for step in range(100):
		App.tick(vm,0,0)
	var clock = 1000000
	for step in range(241):
		App.Pace.frame(vm,clock)
		clock += 16667
		if step == 120:
			App.Pace.press(vm,clock-7210)
			App.Pace.before_step(vm,clock)
		App.tick(vm,0,0)
	App.pause(vm)
	check(vm.report[0] == [240,167,167,0,60,60],"Native frame interval summary")
	check(vm.report[1][0] == 1 and vm.report[1][2] == 72,"Native input interval")
	render_frame(vm)

func check_calibration(g):
	var vm = g.duplicate(true)
	press(vm,"settings")
	press(vm,"section",1)
	press(vm,"test_pad")
	check(vm.screen == "calibrate","Physical controls check unavailable")
	var points = Pad.layout(vm.cfg.pad)
	for step in range(8):
		var angle = TAU*step/8.0
		App.pointer(vm,1 if step == 0 else 2,10,points[0][0]+37*cos(angle),points[0][1]+37*sin(angle),true)
	App.pointer(vm,0,10,0,0,true)
	check(vm.trial.directions == 8 and not vm.trial.rest,"Missing joystick sectors")
	for slot in range(1,6):
		App.pointer(vm,1,slot,points[slot][0],points[slot][1],true)
		App.pointer(vm,0,slot,0,0,true)
	check(vm.trial.task == 5,"Single touch checks")
	App.pointer(vm,1,36,points[1][0],points[1][1],true)
	App.pointer(vm,1,41,points[2][0],points[2][1],true)
	check(vm.trial.task == 6 and vm.trial.peak == 2,"Chords require two contacts")
	App.interrupt(vm)
	check(vm.touch.pressed == 0 and not vm.trial.rest,"Interrupted sample must release")
	press(vm,"pad_report")
	check(vm.screen == "pad_report","Partial report unavailable")
	press(vm,"back")
	check(vm.screen == "settings" and vm.trial.is_empty(),"Ephemeral results")

func check_menus(g):
	var sample = g.duplicate(true)
	App.matchup(sample,2)
	render_frame(sample)
	check(sample.screen == "ready" and sample.pick == [2,3],"Direct CPU matchup")
	press(sample,"warmup")
	for i in range(92):
		App.tick(sample,0,0)
	check(App.Lab.jab_gap(sample.db,sample.s.fighters[0],sample.s.fighters[1]) > 0,"Starting advice")
	for i in range(90):
		App.tick(sample,Cmd.R,0)
	check(App.Lab.jab_gap(sample.db,sample.s.fighters[0],sample.s.fighters[1]) == 0,"In range")
	App.pause(sample)
	press(sample,"challenge")
	check(sample.mode == "cpu" and not sample.s.practice,"Practice to CPU challenge")
	App.go(sample,"select",1)
	render_frame(sample)
	App.steer(sample,13)
	check(sample.expanded and sample.focus == 6,"D-pad should retain the guest column")
	App.steer(sample,14)
	check(sample.focus == 5,"Left across the guest row")
	press(sample,"borrow")
	App.go(sample,"select",1)
	render_frame(sample)
	App.steer(sample,13)
	check(sample.expanded and sample.focus == 6,"D-pad should retain the same column with guest moves")
	App.steer(sample,14)
	check(sample.focus == 5,"Left across the alternate row")
	check(App.menu_stick(0.8,-0.11,-1) == 15 and App.menu_stick(0.45,0.0,15) == 15,"Stick hysteresis")
	check(App.menu_stick(-0.1,0.2,15) == -1,"Stick neutral")
	sample.capture = 4
	App.remap(sample,"1")
	check(sample.cfg.keys[0][4] == "1" and sample.cfg.keys[1][4] == "J","Swap between seats")
	var legacy = App.DEFAULT_KEYS.duplicate(true)
	legacy[0][4] = "1"
	check(App.restore(sample,{"version":1,"keys":legacy}) and sample.cfg.keys[1][4] == "J","Repair shared keyboard keys")

func check_books(g):
	var sample = g.duplicate(true)
	App.go(sample,"home")
	App.action(sample,"books")
	for actor in range(25):
		press(sample,"cover",actor)
		for route in range(App.Campaign.PARTS[actor].size()):
			press(sample,"read",route)
			press(sample,"start")
			for n in range(132):
				App.tick(sample,Cmd.S | (Cmd.R if route == 1 else 0) if n == 90 else 0,0)
			check(sample.chapter.seal,"Campaign active move")
			sample.s.phase = "round_end"
			sample.s.pause_ticks = 1
			sample.s.points = [2,0]
			sample.s.winner = 0
			App.tick(sample,0,0)
			check(sample.cfg.books[App.Campaign.issue_id(actor,route)] == [1,1],"Book checkpoint")
			press(sample,"chapter",1)
			press(sample,"back")
		press(sample,"back")
	check(App.restore(sample,sample.cfg) and sample.cfg.books[7] == [1,1] and sample.cfg.books[28] == [1,1] and sample.cfg.books[49] == [1,1],"Restored book")

func check_score(source):
	var g = source.duplicate(true)
	var cues = App.Arena.TRACKS
	for id in App.Arena.MUSIC:
		var song = load("res://assets/audio/music/"+id+".mp3")
		check(song != null and song.get_length() >= 10.0,"Missing score "+id)
	for i in range(cues.size()):
		App.matchup(g,2,true,i,3)
		App.draw(self,g)
		check(g.sounds[-1][1]>0,"Venue entrance pitch")
		check(App.track(g) == cues[i],"Training music")
		g.s.round = 2
		check(App.track(g) == App.Arena.SECOND[i] and App.track(g) != cues[i],"Second round music")
		App.pause(g)
		check(not App.quiet(g) and App.score_gain(g)<0.4,"Pause music")

func _initialize():
	var g = App.create(Boot.read_json("res://data/league.json"),Boot.read_json("res://data/atlas.json"),true)
	check(g.db.size() == 25,"Sudamérica · 25 kits")
	for id in g.atlas.motions:
		var sheet = g.atlas.motions[id]
		var path = "res://assets/fighters/"+sheet.code+"/combate.png"
		check(ResourceLoader.exists(path),"Missing actor "+id)
		actors["actor-"+id] = true
	check(actors.size() == 23,"Missing regional sheets")
	var probe = g.duplicate(true)
	for i in range(2,g.db.size()):
		App.matchup(probe,i,true,0,i)
		probe.s.phase = "fight"
		var a = probe.s.fighters[0]
		check(App.UI.extra_art(probe).has("actor-"+probe.db[i].kit.id),"Missing body request")
		for t in range(12):
			App.tick(probe,Cmd.MP if t == 0 else 0,0)
			if t == 8:
				check(App.Cast.pose(probe,a) == 6,"Punch sync")
				render_frame(probe)
	check_score(g)
	check_screens(g)
	check_menus(g)
	check_books(g)
	check_calibration(g)
	check_pacing(g)
	check_rollback(g)
	check_drills(g)
	check_optional_touches(g)
	check_rewind(g)
	check_replay(g)
	var damaged = g.duplicate(true)
	check(App.restore(damaged,{"version":1,"quality":"x","history":[0,{}],"pad":{"coords":{"P":[526,311]}}}),"Damaged preferences")
	check(damaged.cfg.history.size() == 0 and damaged.cfg.quality == 1 and damaged.cfg.pad.coords.is_empty(),"Fallback after damaged input")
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
	var path = ProjectSettings.globalize_path("res://builds/logs")
	DirAccess.make_dir_recursive_absolute(path)
	var trace = FileAccess.open(path.path_join("states.ndjson"),FileAccess.WRITE)
	if trace == null:
		push_error("Cannot write state checkpoints")
		quit(1)
		return
	for i in range(g.db.size()):
		for j in range(g.db.size()):
			if (i >= 4 or j >= 4) and j != g.db[i].kit.get("foe",-1) and j != (i+9)%g.db.size():
				continue
			var fight = Combat.create(i,j)
			fight.seed = (i+1)*1709+j*37
			var a = Opponent.init()
			var b = Opponent.init()
			while fight.phase != "done" and fight.ticks < 36000:
				var left = Opponent.choose(a,fight,g.db,0,1)
				var right = Opponent.choose(b,fight,g.db,1,2)
				var phase_before = fight.phase
				Combat.step(fight,g.db,left,right)
				if fight.ticks%60 == 0 or not fight.events.is_empty() or fight.phase != phase_before:
					trace.store_line(JSON.stringify([i,j,fight,a,b,left,right]))
			check(fight.phase == "done","CPU stalled")
			journal.append([fight.ticks,fight.winner,fight.points,fight.fighters[0].hp,fight.fighters[1].hp])
	trace.close()
	print("PF_TRACE ",JSON.stringify(journal))
	print("PF_NATIVE failures=",failures)
	quit(1 if failures > 0 else 0)
