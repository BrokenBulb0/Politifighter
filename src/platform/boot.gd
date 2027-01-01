extends Node2D
## Platform adapter. Rules, menus and scene composition are shared with the portable build.
const Game = preload("res://src/app.gd")
const Pace = preload("res://src/platform/pacing.gd")
const Touch = preload("res://src/input/touch.gd")
const ASSETS = {
	"gritos":"res://assets/fx/gritos.png",
	"actor-bucaram":"res://assets/fighters/ecu-1/combate.png",
	"actor-milei":"res://assets/fighters/arg-1/combate.png",
	"grapples":"res://assets/fx/grapples.png",
	"strokes":"res://assets/fx/strokes.png",
	"impact":"res://assets/fx/impact.png",
	"techniques":"res://assets/fx/techniques.png",
	"finales":"res://assets/fx/finales.png",
	"broadcast":"res://assets/stages/broadcast.png",
	"duel-bucaram":"res://assets/fighters/ecu-1/duel.png",
	"duel-milei":"res://assets/fighters/arg-1/duel.png",
	"duel-correa":"res://assets/fighters/ecu-2/duel.png",
	"duel-moreno":"res://assets/fighters/ecu-3/duel.png",
	"sparks":"res://assets/fx/sparks.png",
	"plaza-life":"res://assets/stages/plaza-life.png",
	"bucaram":"res://assets/fighters/ecu-1/portrait.png",
	"milei":"res://assets/fighters/arg-1/portrait.png",
	"correa":"res://assets/fighters/ecu-2/portrait.png",
	"moreno":"res://assets/fighters/ecu-3/portrait.png",
	"quito":"res://assets/stages/ecu/quito.png",
	"mayo":"res://assets/stages/arg/mayo.png",
	"ribbons":"res://assets/ui/ribbons.png",
	"logo":"res://assets/ui/logo.png"
}
const SCENERY = {
	"guayaquil":"res://assets/stages/ecu/guayaquil.png",
	"obelisco":"res://assets/stages/arg/obelisco.png",
	"lima":"res://assets/stages/per/lima.png",
	"brasilia":"res://assets/stages/bra/brasilia.png",
	"santiago":"res://assets/stages/sur/santiago.png",
	"valparaiso":"res://assets/stages/sur/valparaiso.png",
	"montevideo":"res://assets/stages/sur/montevideo.png",
	"colonia":"res://assets/stages/sur/colonia.png",
	"lapaz":"res://assets/stages/sur/lapaz.png",
	"sucre":"res://assets/stages/sur/sucre.png",
	"rio":"res://assets/stages/sur/rio.png",
	"cusco":"res://assets/stages/sur/cusco.png",
	"bogota":"res://assets/stages/sur/bogota.png",
	"cartagena":"res://assets/stages/sur/cartagena.png",
	"caracas":"res://assets/stages/sur/caracas.png",
	"maracaibo":"res://assets/stages/sur/maracaibo.png",
	"asuncion":"res://assets/stages/sur/asuncion.png",
	"encarnacion":"res://assets/stages/sur/encarnacion.png",
	"georgetown":"res://assets/stages/sur/georgetown.png",
	"newamsterdam":"res://assets/stages/sur/newamsterdam.png",
	"paramaribo":"res://assets/stages/sur/paramaribo.png",
	"nickerie":"res://assets/stages/sur/nickerie.png"
}
const CUES = preload("res://src/audio/cues.gd").SAMPLES
const SAVE = "user://preferences-v1.json"
const JOY_MAP = [0,1,2,3,8,-1,9,10,11,4,5,12,13,14,15]
var game = {}
var textures = {}
var audio = {}
var speakers = []
var preview_speaker = null
var routes = {}
var music_player = AudioStreamPlayer.new()
var tracks = {}
var stage_audio = ""
var music_gain = 0.0
var cinema_clock = 0.0
var has_focus = true
var speaker = 0
var keys = {}
var pads = {}
var axes = {}
var menu_vectors = {}
var menu_axes = {}
var latched = [0,0]
var generation = 0
var canvas_origin = Vector2.ZERO
var canvas_scale = 1.0
var smoke_state = ""
var smoke_mask = -1
var mouse_down = false
var vertical = false
var display_font = load("res://assets/ui/Cabildo.ttf")
var title_font = FontVariation.new()
var body_font = FontVariation.new()

static func unpack(value):
	# JSON numbers are doubles in Godot. Convert integral fields at the IO boundary.
	if value is Dictionary:
		for k in value.keys():
			value[k] = unpack(value[k])
	elif value is Array:
		for i in range(value.size()):
			value[i] = unpack(value[i])
	elif value is float and value == floor(value):
		return int(value)
	return value

static func read_json(path):
	var data = unpack(JSON.parse_string(FileAccess.get_file_as_string(path)))
	if path == "res://data/atlas.json":
		data.motions = unpack(JSON.parse_string(FileAccess.get_file_as_string("res://data/motions.json")))
		data.actors = unpack(JSON.parse_string(FileAccess.get_file_as_string("res://data/actors.json")))
		data.recordings = unpack(JSON.parse_string(FileAccess.get_file_as_string("res://data/recordings.json")))
	return data

func _ready():
	for id in ASSETS:
		textures[id] = load(ASSETS[id])
	for cue in CUES:
		audio[cue] = load("res://assets/audio/sfx/"+cue+".wav")
	for cue in Game.Arena.MUSIC:
		var path = "res://assets/audio/music/"+cue+".mp3"
		if ResourceLoader.exists(path):
			var stream = load(path)
			stream.loop = true
			tracks[cue] = stream
	add_child(music_player)
	for position in [-50,-25,0,25,50]:
		var route = "PF " + str(position)
		var bus = AudioServer.get_bus_index(route)
		if bus == -1:
			AudioServer.add_bus()
			bus = AudioServer.bus_count-1
			AudioServer.set_bus_name(bus,route)
			AudioServer.set_bus_send(bus,"Master")
			if position != 0:
				var stereo = AudioEffectPanner.new()
				stereo.pan = position/100.0
				AudioServer.add_bus_effect(bus,stereo)
		routes[position] = route
	for i in range(12):
		var player = AudioStreamPlayer.new()
		speakers.append(player)
		add_child(player)
	title_font.base_font = ThemeDB.fallback_font
	title_font.variation_embolden = 1.22
	title_font.variation_transform = Transform2D(Vector2(0.93,0.11),Vector2(0,1),Vector2.ZERO)
	body_font.base_font = ThemeDB.fallback_font
	body_font.variation_embolden = 0.45
	game = Game.create(read_json("res://data/league.json"),read_json("res://data/atlas.json"),DisplayServer.is_touchscreen_available())
	game.has_music = not tracks.is_empty()
	game.can_link = true
	if FileAccess.file_exists(SAVE):
		var stored = JSON.new()
		if stored.parse(FileAccess.get_file_as_string(SAVE)) != OK or not Game.restore(game,unpack(stored.data)):
			Game.note(game,"Se usarán los ajustes iniciales")
	Input.joy_connection_changed.connect(_on_device)
	get_viewport().size_changed.connect(_resize_canvas)
	_resize_canvas()
	queue_redraw()

func _resize_canvas():
	if game.is_empty():
		return
	var viewport_size = get_viewport_rect().size
	var area = Rect2(Vector2.ZERO,viewport_size)
	if OS.has_feature("mobile"):
		var safe = Rect2(DisplayServer.get_display_safe_area())
		var factor = viewport_size / Vector2(DisplayServer.screen_get_size())
		if safe.has_area():
			area = Rect2(safe.position*factor,safe.size*factor)
	var previous = vertical
	vertical = area.size.x < area.size.y
	area = area.intersection(Rect2(Vector2.ZERO,viewport_size))
	if not area.has_area():
		area = Rect2(Vector2.ZERO,viewport_size)
	var far = viewport_size-area.end
	var fit = Game.fit(game,viewport_size.x,viewport_size.y,area.position.x,area.position.y,far.x,far.y)
	canvas_scale = fit[2]
	canvas_origin = Vector2(fit[0],fit[1])
	if previous != vertical:
		Game.interrupt(game)
	reset_devices()

func reset_devices():
	Pace.disconnect_clock(game.metrics)
	keys.clear()
	axes.clear()
	pads.clear()
	latched = [0,0]
	mouse_down = false
	Touch.reset(game.touch)
	Game.cancel_drag(game)

func _on_device(_device, connected):
	menu_vectors.erase(_device)
	menu_axes.erase(_device)
	if not connected:
		_stop_input()

func _stop_input():
	if not game.is_empty():
		Game.interrupt(game)
		reset_devices()
		music_player.stream_paused = true
		for voice in speakers:
			voice.stop()

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_RESUMED,NOTIFICATION_APPLICATION_FOCUS_IN,NOTIFICATION_WM_WINDOW_FOCUS_IN]:
		has_focus = true
	var losing = what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_WINDOW_FOCUS_OUT]
	var returning = what in [NOTIFICATION_APPLICATION_RESUMED,NOTIFICATION_APPLICATION_FOCUS_IN] and OS.has_feature("mobile")
	if losing:
		has_focus = false
	if losing or returning:
		# Some Android surfaces stop drawing before the last pause is observed.
		# Revalidate held inputs and keep a suspended match paused on return.
		_stop_input()
		if OS.has_feature("pf_smoke") and not game.is_empty():
			print("PF_LIFECYCLE ",what," ",game.screen," ",game.s.ticks," ",game.touch.pressed)
			smoke_state = ""
			smoke_mask = -1
		queue_redraw()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST and not game.is_empty():
		Game.back(game)

func key_name(event):
	var code = event.physical_keycode if event.physical_keycode else event.keycode
	if code == KEY_KP_ENTER:
		return "EnterPad"
	if code >= KEY_KP_0 and code <= KEY_KP_9:
		return str(code-KEY_KP_0)
	return OS.get_keycode_string(code)

func _key_event(event):
	var name_code = key_name(event)
	if not event.pressed:
		keys.erase(name_code)
		return
	if event.echo:
		return
	if name_code == "Escape" or (game.screen == "fight" and name_code == "Enter"):
		Game.back(game)
	elif game.capture >= 0:
		if game.device < 2:
			Game.remap(game,name_code)
	elif game.screen == "fight" and game.mode == "training" and name_code in ["F2","F3","F4","F6"]:
		if event.shift_pressed and name_code in ["F3","F4"]:
			Game.action(game,"rewind",1 if name_code == "F4" else 30)
		else:
			Game.action(game,{"F2":"lab","F3":"speed","F4":"frame","F6":"position"}[name_code])
	elif game.screen == "fight":
		if game.cfg.fps and (name_code in game.cfg.keys[0] or name_code in game.cfg.keys[1]):
			Pace.press(game,Time.get_ticks_usec())
		keys[name_code] = true
		latch()
	elif name_code in ["Space","Enter","EnterPad"]:
		Game.activate(game)
	elif name_code == "Tab":
		Game.navigate(game,-1 if event.shift_pressed else 1)
	elif name_code in ["Left","Up","Right","Down"]:
		Game.steer(game,{"Up":12,"Down":13,"Left":14,"Right":15}[name_code])

func _joy_event(event):
	var devices = Input.get_connected_joypads()
	var device = devices.find(event.device)
	if device == 0 and devices.size() == 1:
		if game.capture >= 0 and game.device >= 2:
			device = game.device-2
		elif game.mode == "local" and game.screen == "fight" and game.mobile and game.cfg.pad.touch:
			device = 1
	if device < 0 or device > 1:
		return
	if event is InputEventJoypadMotion:
		if event.axis == JOY_AXIS_LEFT_X or event.axis == JOY_AXIS_LEFT_Y:
			var vec = axes.get(device,Vector2.ZERO)
			vec[event.axis] = event.axis_value
			axes[device] = vec
			var raw = menu_vectors.get(event.device,Vector2.ZERO)
			raw[event.axis] = event.axis_value
			menu_vectors[event.device] = raw
			var previous = menu_axes.get(event.device,-1)
			var direction = Game.menu_stick(raw.x,raw.y,previous)
			menu_axes[event.device] = direction
			if game.screen != "fight" and direction != -1 and direction != previous:
				Game.steer(game,direction)
		elif event.axis in [JOY_AXIS_TRIGGER_LEFT,JOY_AXIS_TRIGGER_RIGHT]:
			var index = 6 if event.axis == JOY_AXIS_TRIGGER_LEFT else 7
			_button(device,index,event.axis_value >= 0.5)
	else:
		if event.button_index < JOY_MAP.size() and JOY_MAP[event.button_index] >= 0:
			_button(device,JOY_MAP[event.button_index],event.pressed)

func _button(device, index, pressed):
	var prev = pads.get(device,0)
	if not pressed:
		pads[device] = prev & ~(1 << index)
		return
	if prev & (1 << index):
		return
	pads[device] = prev | (1 << index)
	if index == 9:
		Game.back(game)
	elif game.capture >= 0:
		if game.device == device+2:
			Game.remap(game,index)
	elif game.screen == "fight":
		if game.cfg.fps:
			Pace.press(game,Time.get_ticks_usec())
		latch()
	elif index == 0:
		Game.activate(game)
	elif index == 1:
		Game.back(game)
	elif index in [12,13,14,15]:
		Game.steer(game,index)

func latch():
	for i in range(2):
		latched[i] |= read_controls(i)

func read_controls(seat):
	var mask = 0
	var buttons = pads.get(seat,0)
	for i in range(Game.BITS.size()):
		if keys.has(game.cfg.keys[seat][i]) or buttons & (1 << int(game.cfg.pads[seat][i])):
			mask |= Game.BITS[i]
	var vec = axes.get(seat,Vector2.ZERO)
	if vec.length() > maxf(0.15,game.cfg.pad.dead/100.0):
		if absf(vec.x) >= absf(vec.y)*0.4142:
			mask |= 1 if vec.x < 0 else 2
		if absf(vec.y) >= absf(vec.x)*0.4142:
			mask |= 4 if vec.y < 0 else 8
	return mask

func _input(event):
	if game.is_empty() or vertical:
		return
	if event is InputEventKey or event is InputEventScreenTouch or event is InputEventJoypadButton or event is InputEventMouseButton:
		game.menu_music = true
	if event is InputEventKey:
		_key_event(event)
	elif event is InputEventJoypadMotion or event is InputEventJoypadButton:
		_joy_event(event)
	elif event is InputEventScreenTouch or event is InputEventScreenDrag:
		var pt = (event.position-canvas_origin)/canvas_scale
		var phase = 2
		if event is InputEventScreenTouch:
			phase = 3 if event.canceled else (1 if event.pressed else 0)
		var was = game.touch.pressed
		Game.pointer(game,phase,event.index,pt.x,pt.y,true)
		if game.cfg.fps and (game.touch.pressed & ~was) != 0:
			Pace.press(game,Time.get_ticks_usec())
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		mouse_down = event.pressed
		var pt = (event.position-canvas_origin)/canvas_scale
		Game.pointer(game,1 if mouse_down else 0,999,pt.x,pt.y,false)
	elif event is InputEventMouseMotion:
		var pt = (event.position-canvas_origin)/canvas_scale
		if mouse_down:
			Game.pointer(game,2,999,pt.x,pt.y,false)
		else:
			var idx = Game.hit_index(game,pt.x,pt.y)
			if idx >= 0:
				game.focus = idx
	sync_devices()

func sync_devices():
	if game.invite:
		game.invite = false
		if OS.shell_open("https://brokenbulb0.github.io/Politifighter/jugar/?sala") != OK:
			Game.note(game,"No se pudo abrir la sala web")
	if generation != game.generation:
		generation = game.generation
		reset_devices()
	if game.haptic > 0:
		if OS.has_feature("mobile"):
			Input.vibrate_handheld(maxi(5,int(game.haptic/4.0)),game.haptic/100.0)
		game.haptic = 0
	if game.dirty and game.drag < 0:
		game.dirty = false
		var temp = SAVE+".tmp"
		var out = FileAccess.open(temp,FileAccess.WRITE)
		var ok = false
		if out != null:
			out.store_string(JSON.stringify(game.cfg))
			out.flush()
			ok = out.get_error() == OK
			out.close()
		if not ok or DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(SAVE)) != OK:
			Game.note(game,"No se pudieron guardar los ajustes")

func _physics_process(_delta):
	if game.is_empty() or vertical:
		return
	cinema_clock += Game.cinema_rate(game)
	if cinema_clock < 1.0:
		return
	cinema_clock -= 1.0
	if game.metrics.pending >= 0:
		Pace.before_step(game,Time.get_ticks_usec())
	Game.tick(game,read_controls(0)|latched[0],read_controls(1)|latched[1])
	if OS.has_feature("pf_smoke") and OS.is_debug_build() and game.screen == "fight":
		var sample = game.s.fighters[0].pad.held
		if sample != smoke_mask:
			smoke_mask = sample
			print("PF_SAMPLE ",sample," ",game.s.ticks," ",game.s.fighters[0].move)
	latched = [0,0]
	sync_devices()
	game.frame_rate = Engine.get_frames_per_second()
	if preview_speaker != null and (game.listening <= 0 or game.screen != "voices"):
		preview_speaker.stop()
		preview_speaker = null
	for e in game.sounds:
		if game.cfg.sound > 0 and audio.has(e[0]):
			for scan in range(speakers.size()):
				if not speakers[speaker].playing:
					break
				speaker = (speaker+1)%speakers.size()
			var player = speakers[speaker]
			player.bus = routes.get(e[3] if e.size() > 3 else 0,"Master")
			player.stream = audio[e[0]]
			player.pitch_scale = e[1]/100.0
			player.volume_db = linear_to_db(0.36*game.cfg.sound*e[2]/10000.0*Game.Cues.VOICE_GAIN.get(e[0],100)/100.0)
			if game.screen == "voices" and e[0] == game.db[game.listen_id].kit.voice:
				preview_speaker = player
			player.play()
			speaker = (speaker+1)%speakers.size()
	game.sounds.clear()
	_score()
	queue_redraw()

func _score():
	# A headless worker has no device to drain the playback queue.
	if DisplayServer.get_name() == "headless":
		return
	var target = Game.track(game)
	music_player.stream_paused = not has_focus or Game.quiet(game)
	if music_player.stream_paused:
		return
	if target != stage_audio:
		music_gain = move_toward(music_gain,0.0,0.09)
		if music_gain <= 0.0 and tracks.has(target):
			stage_audio = target
			music_player.stream = tracks[target]
			music_player.play()
	else:
		music_gain = move_toward(music_gain,1.0,0.06)
	var level = Game.score_gain(game)
	music_player.volume_db = linear_to_db(maxf(0.0001,game.cfg.music/100.0*music_gain*level))

func _draw():
	if game.is_empty():
		return
	draw_set_transform(canvas_origin,0,Vector2.ONE*canvas_scale)
	if vertical:
		label("Gira el dispositivo",320,180,28,"#fff7e4")
		return
	if game.cfg.fps:
		Pace.frame(game,Time.get_ticks_usec())
	if game.screen in ["books","cover","chapter"]:
		if not textures.has("editions"):
			textures.editions = load("res://assets/ui/editions.png")
			game.covers = textures.editions != null
	else:
		textures.erase("editions")
	var needed = Game.UI.extra_art(game)
	for key in textures.keys():
		if not ASSETS.has(key) and key != "editions" and key not in needed:
			textures.erase(key)
	for key in needed:
		if textures.has(key):
			continue
		if SCENERY.has(key):
			textures[key] = load(SCENERY[key])
		elif key.begins_with("actor-"):
			var code = game.atlas.motions[key.trim_prefix("actor-")].code
			textures[key] = load("res://assets/fighters/"+code+"/combate.png")
		elif key.begins_with("sur") or key.begins_with("guardia"):
			textures[key] = load("res://assets/fighters/sur/"+key+".png")
		else:
			textures[key] = load("res://assets/fx/"+key+".png")
	Game.draw(self,game)
	if OS.has_feature("pf_smoke") and OS.is_debug_build():
		var tag = game.screen+"."+str(game.seat)+"."+game.s.phase
		if game.screen == "fight":
			tag += "."+str(game.touch.pressed)
			if game.resume > 0:
				tag += ".resuming"
		if tag != smoke_state:
			smoke_state = tag
			print("PF_DEVICE ",tag," ",game.mode," ",game.s.ticks," ",get_window().size," ",game.margin)

func lens(factor,x,y):
	var origin = canvas_origin+Vector2(x,y)*canvas_scale*(1.0-factor)
	draw_set_transform(origin,0,Vector2.ONE*canvas_scale*factor)

func box(x,y,w,h,c,a=1.0):
	draw_rect(Rect2(x,y,w,h),Color(c,a))

func edge(x,y,ex,ey,w,c,a=1.0):
	draw_line(Vector2(x,y),Vector2(ex,ey),Color(c,a),w)

func oval(x,y,rx,ry,c,a=1.0):
	var pts = PackedVector2Array()
	for i in range(24):
		var angle = i*TAU/24.0
		pts.append(Vector2(x+cos(angle)*rx,y+sin(angle)*ry))
	draw_colored_polygon(pts,Color(c,a))

func ring(x,y,r,w,c,a=1.0):
	draw_arc(Vector2(x,y),r,0.0,TAU,40,Color(c,a),w)

func poly(points,c,a=1.0):
	var pts = PackedVector2Array()
	for i in range(0,points.size(),2):
		pts.append(Vector2(points[i],points[i+1]))
	draw_colored_polygon(pts,Color(c,a))

func image(id,src,x,y,w,h,flip=false,a=1.0):
	var tex = textures[id]
	var source = Rect2(Vector2.ZERO,tex.get_size()) if src.is_empty() else Rect2(src[0],src[1],src[2],src[3])
	draw_texture_rect_region(tex,Rect2(x,y,-w if flip else w,h),source,Color(1,1,1,a))

func label(title,x,y,size,c,align=0,width=0,style=0):
	var display = Game.UI.A.display_type(title,size,style)
	if display:
		title = str(title).to_upper()
	var font = display_font if display else (title_font if style != 0 else body_font)
	var font_size = maxi(7,roundi(size))
	var measure = font.get_string_size(str(title),HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
	if width > 0 and measure > width:
		font_size = maxi(6,floori(font_size*width/measure))
		measure = font.get_string_size(str(title),HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
	var pos = Vector2(roundf(x-measure*(align+1)*0.5),roundf(y+font_size*(0.408 if display else 0.36)))
	if style == 2:
		draw_string_outline(font,pos,str(title),HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,maxi(2,int(size*0.16)),Color("#090c22"))
	draw_string(font,pos,str(title),HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color(c))

func _exit_tree():
	music_player.stop()
	music_player.stream = null
	tracks.clear()
