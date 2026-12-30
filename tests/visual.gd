extends SceneTree
# Captures the actual compatibility renderer. Must run with a display driver.
const Boot = preload("res://src/platform/boot.gd")
const App = preload("res://src/app.gd")
const Cmd = preload("res://src/input/commands.gd")
const OUT = "res://builds/visual/"
var surface
var g
var captures = 0
var failed = false

func _initialize():
	run.call_deferred()

func shot(id):
	surface.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image = root.get_texture().get_image()
	if image == null or image.is_empty():
		push_error("No frame available for "+id)
		failed = true
		return
	var size = image.get_size()
	var colours = {}
	for y in range(8,size.y,13):
		for x in range(8,size.x,13):
			colours[image.get_pixel(x,y).to_rgba32()] = true
	if colours.size() < 100 or size != Vector2i(1280,720):
		push_error("Bad frame "+id+" size "+str(size)+" colors "+str(colours.size()))
		failed = true
	if image.save_png(OUT+"godot-"+id+".png") != OK:
		push_error("Could not save "+id)
		failed = true
	captures += 1
	print("PF_FRAME ",id," ",size," ",colours.size())

func tick(n, left=0, right=0):
	for i in range(n):
		App.tick(g,left,right)
	g.sounds.clear()

func run():
	if DisplayServer.get_name() == "headless":
		push_error("Rendering test requires a real display driver or Xvfb")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	root.size = Vector2i(1280,720)
	surface = Boot.new()
	root.add_child(surface)
	surface.set_physics_process(false)
	surface.set_process_input(false)
	if surface.speakers.size() != 12 or surface.routes.size() != 5 or surface.audio.size() != Boot.CUES.size():
		push_error("Missing audio channel or stream")
		failed = true
	for hint in Boot.CUES:
		if surface.audio.get(hint) == null or surface.audio[hint].get_length() <= 0:
			push_error("Unreadable cue "+hint)
			failed = true
	for position in [-50,-25,25,50]:
		var bus = AudioServer.get_bus_index(surface.routes[position])
		if bus < 0 or AudioServer.get_bus_effect_count(bus) != 1 or not is_equal_approx(AudioServer.get_bus_effect(bus,0).pan, position/100.0):
			push_error("Invalid stereo position "+str(position))
			failed = true
	g = surface.game
	g.cfg = App.defaults(true)
	g.cfg.quality = 3
	g.mobile = true
	await process_frame
	surface._resize_canvas()
	await shot("home")
	App.action(g,"mode","local")
	g.focus = 1
	await shot("select")
	App.action(g,"fighter",0)
	App.action(g,"fighter",1)
	App.action(g,"stage",0)
	tick(130)
	await shot("fight")
	g.cfg.pad.touch = false
	App.matchup(g,0,true,1)
	tick(133)
	await shot("mayo")
	tick(57,Cmd.R)
	tick(12,Cmd.MP)
	await shot("impact")
	g.cfg.pad.touch = true
	var names = ["wave","storm","mind","platform"]
	for i in range(4):
		g.mode = "training"
		g.pick = [i,i^1]
		g.stage = [1,0,1,0][i]
		App.start(g)
		tick(100)
		if i in [1,3]:
			tick(34,Cmd.R)
		tick([27,28,42,31][i],Cmd.X)
		await shot(names[i])
		if i == 2:
			tick(25)
			await shot("discharge")
	App.action(g,"position")
	App.action(g,"lab")
	g.boxes = true
	tick(9,Cmd.MP)
	await shot("lab")
	App.go(g,"gallery")
	g.guide = 2
	await shot("gallery")
	App.action(g,"voices")
	App.action(g,"listen")
	tick(24)
	await shot("voices")
	App.back(g)
	App.matchup(g,1)
	await shot("ready")
	App.action(g,"warmup")
	tick(100)
	await shot("coach")
	for i in range(4):
		g.mode = "local"
		g.pick = [i,i^1]
		g.stage = int(i/2.0)
		App.start(g)
		tick(98)
		tick(50,Cmd.R,Cmd.L)
		tick(1,Cmd.L|Cmd.THROW)
		tick([4,3,17,5][i])
		await shot("grip"+str(i))
	App.action(g,"books")
	await shot("books")
	App.action(g,"cover",2)
	App.action(g,"read",1)
	await shot("chapter")
	if not surface.textures.has("editions"):
		push_error("Missing book covers")
		failed = true
	App.start(g)
	tick(99)
	await shot("quest")
	App.action(g,"home")
	App.action(g,"presidents")
	g.focus = 5
	await shot("sur")
	App.matchup(g,21)
	await shot("mujica")
	App.go(g,"gallery")
	g.guide = 10
	await shot("bachelet")
	App.action(g,"test_duel")
	await shot("profiles")
	App.matchup(g,24,true)
	tick(95)
	g.s.fighters[0].x = 1350
	g.s.fighters[1].x = 1722
	tick(1,Cmd.X)
	tick(32)
	await shot("caracas")
	App.matchup(g,2,true,0,3)
	tick(108)
	tick(33,Cmd.R)
	tick(29,Cmd.X)
	await shot("correa")
	App.matchup(g,7,true,1,8)
	tick(105)
	await shot("brasil")
	if surface.textures.has("editions") or captures != 29:
		push_error("Incomplete visual test")
		failed = true
	quit(1 if failed else 0)
