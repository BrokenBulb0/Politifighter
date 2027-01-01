extends RefCounted
const Words = preload("res://src/ui/words.gd")
const Campaign = preload("res://src/modes/campaign.gd")
const B = preload("res://src/combat/bout.gd")
const Cast = preload("res://src/view/actors.gd")
const A = preload("res://src/view/arena.gd")
const Tour = preload("res://src/view/tour.gd")
const Drill = preload("res://src/combat/drill.gd")
const Lab = preload("res://src/combat/training.gd")
const TestPad = preload("res://src/input/calibration.gd")
const Pace = preload("res://src/platform/pacing.gd")
const T = preload("res://src/input/touch.gd")
const INK = "#0d1028"
const NAVY = "#202449"
const DARK = "#111739"
const LI = "#c8cee5"
const W = "#fff9e4"
const GOLD = "#ffda44"
const RED = "#ff4837"
const SKY = "#66f4f4"
const LEVELS = ["Suave","Media","Intensa"]
const PROFILES = ["Casual","Clásico","Personalizado"]
const QUALITY = ["Bajo","Medio","Alto","Ultra"]
const MODES = {"exhibition":"Exhibición","drill":"Ensayo", "cpu":"Contra CPU","local":"Versus local","online":"Sala privada","training":"Entrenamiento","tutorial":"Tutorial","cup":"Torneo","survival":"Supervivencia","arcade":"Arcade","campaign":"Historia"}
const LESSONS = ["Muévete","Salta","Acierta un golpe","Bloquea un puñetazo","Encadena dos impactos","Conecta un poder","Acaba con el súper"]
const HINTS = ["Desliza la palanca a un lado","Mueve el joystick arriba","Pulsa P o K","Mantén G al recibir el golpe","Pulsa P dos veces al conectar","Pulsa S cerca de tu rival","Pulsa X con la barra llena"]
const SLATE = ["La urna pide la palabra","Se suspende la gravedad","La plaza decide"]
const BASIC = ["Ligero","Medio","Fuerte","Agarre o escape","Defensa baja","Desplazamiento"]
const CASUAL = ["P / K","Adelante + P / K","Atrás + P / K","P + K","Abajo + G","Doble dirección"]
const CLASSIC = ["P / K","MP / MK","HP / HK","P + K","Abajo + G","Doble dirección"]

static func word(g,key):
	return Words.lookup(g.cfg.language,key)

static func hot(g, x, y, w, h, act, arg: Variant=0):
	g.hot.append([x,y,w,h,act,arg])
	return g.focus == g.hot.size()-1

static func button(v, g, x, y, w, h, title, act, arg: Variant=0, primary=false):
	var selected = hot(g,x,y,w,h,act,arg)
	var bg = GOLD if selected else (RED if primary else NAVY)
	var col = INK if selected else W
	A.slant(v,x-3,y+3,w,h,5,INK)
	A.slant(v,x,y,w,h,5,bg)
	if selected:
		v.box(x+4,y+1,w-4,2,W,0.67)
	v.label(word(g,title),x+w*0.5+2,y+h*0.5,minf(h*0.5,16.0),col,0,w-9,1)

static func background(v, g):
	var ext = g.border
	v.box(-ext,-110,640+ext*2,600,INK)
	v.poly([-ext,0,340,0,40,360,-ext,360],"#1b2047")
	for j in range(14):
		var x = (j*91+(0 if g.cfg.calm else int(g.motion*0.26)))%1350-350
		A.slant(v,x,-2,30 if j%4 == 0 else 4,366,-220,"#485390",0.13)
	v.poly([401,360,640+ext,61,640+ext,360],"#431e48",0.53)
	for i in range(10):
		A.slant(v,3+i*11,349,6,11,-6,RED if i < 6 else "#49496d")

static func header(v, g, title, side=""):
	v.box(-g.border,-g.above,640+2*g.border,52+g.above,INK,0.92)
	A.slant(v,-5,8,13,34,9,RED)
	A.slant(v,12,8,5,34,9,GOLD)
	v.label(word(g,title),32,25,24,W,-1,365,1)
	if side != "":
		v.label(word(g,side),615,26,13,GOLD,1,208,1)
	v.box(0,50,640,2,RED)

# The short diagonal wipe uses presentation time. It never captures input.
static func transition(v,g):
	if g.wipe <= 0 or g.cfg.calm:
		return
	var u = (15-g.wipe)/15.0
	var cover = 1.0-u
	var x = (640+2*g.border+430)*u-340-g.border
	var top = -g.above
	var h = 360+g.above+g.below
	v.box(-g.border,top,640+2*g.border,h,INK,0.43*cover*cover)
	A.slant(v,x-66,top,200,h,98,INK,0.79*cover)
	A.slant(v,x+104,top,38,h,98,RED,0.92*cover)
	A.slant(v,x+154,top,9,h,98,GOLD,cover)
	A.slant(v,x+174,top,3,h,98,W,cover)

static func home(v, g):
	var t = 0 if g.cfg.calm else g.motion
	A.stage(v,g,sin(t*0.008)*26)
	v.box(-g.border,-g.above,640+g.border*2,360+g.above+g.below,INK,0.24)
	v.poly([-g.border,-g.above,305,-g.above,65,360,-g.border,360],INK,0.34)
	for i in range(7):
		var shaft = 32+i*57
		v.poly([165,224,shaft,-g.above,shaft+24,-g.above],GOLD,0.13)
	v.oval(83,334,71,7,INK,0.72)
	v.oval(239,334,72,7,INK,0.72)
	Cast.preview(v,g,0,83,334,145,false)
	Cast.preview(v,g,1,239,334,146,true)
	v.image("logo",[],62,1+roundi(1.5*sin(t*0.053)),221,147,false,1.0)

	v.poly([393,-g.above,644+g.border,-g.above,644+g.border,360+g.below,305,360+g.below],INK,0.96)
	A.slant(v,303,-g.above,7,360+g.above+g.below,87,RED)
	A.slant(v,297,-g.above,3,360+g.above+g.below,87,GOLD)
	v.label("VERSUS",404,30,21,W,-1,105,1)
	v.label(word(g,"SUDAMÉRICA"),612,32,12,GOLD,1,113,1)
	v.box(399,49,213,2,"#485178")
	button(v,g,392,59,107,37,"Contra CPU","presidents","cpu")
	button(v,g,508,59,100,37,"Dos jugadores","mode","local")
	var words = ["HISTORIA","ARCADE","ENTRENAMIENTO"]
	for i in range(3):
		var y = 102+i*42
		var x = 385-i*8
		var width = 113 if i == 1 else 223+i*8
		var active = hot(g,x-5,y,width+10,38,"mode",["campaign","arcade","training"][i])
		if active:
			x -= 8
			width += 8
			A.slant(v,x+1,y+4,width,35,7,RED)
		A.slant(v,x,y,width,35,7,GOLD if active else NAVY)
		A.slant(v,x+4,y+4,4,27,5,INK if active else "#535c8c")
		v.label(word(g,words[i]),x+21,y+18,17,INK if active else W,-1,width-54,1)
		v.label("›",x+width-14,y+17,22,INK if active else LI,0,20,1)
	button(v,g,363,226,118,32,"Técnicas","help")
	button(v,g,491,226,117,32,"Tutorial","mode","tutorial")
	v.box(354,265,258,2,"#485178")
	button(v,g,352,274,148,32,"Ajustes","settings")
	button(v,g,344,310,264,28,"Historial de combates","history")
	button(v,g,49,151,246,34,"INVITAR A UN AMIGO" if g.can_link else "DUELO AL AZAR","invite" if g.can_link else "quick",0,true)
	button(v,g,511,274,97,32,"Música","radio")
	button(v,g,505,144,101,35,"Copas","events")
	button(v,g,111,303,101,30,"Ver pelea","exhibit")
	v.box(-g.border,340,640+2*g.border,20+g.below,INK)
	v.label(str(g.db.size())+" "+word(g,"LUCHADORES")+"    /    "+str(A.STAGES.size())+" "+word(g,"ESCENARIOS"),13,350,10,LI,-1,315,1)
	v.label(word(g,"TOCA PARA ELEGIR" if g.mobile else "FLECHAS   /   ENTER   /   ESC"),625,350,10,GOLD,1,245,1)

static func select_screen(v, g):
	var first_index = g.region_page*25
	var count = mini(25,g.db.size()-first_index)
	if g.focus < count:
		g.highlight = first_index+g.focus
	var active = g.highlight
	if active < first_index or active >= first_index+count:
		active = first_index
	var chosen = g.db[active].kit
	var role = word(g,"J1" if g.seat == 0 else ("J2" if g.mode == "local" else "CPU"))
	var choice = g.players[g.seat] if g.players[g.seat] >= 0 else Cast.cast(g,g.seat)
	var player = g.db[choice].kit.short
	var question = "Elige a tu luchador" if g.seat == 0 else ("Elige al jugador 2" if g.mode == "local" else "Elige al rival")
	if g.mode == "tutorial" and g.seat == 1:
		question = "Elige con quién practicar"
	header(v,g,question if g.presidents else "Prestar poderes",word(g,MODES[g.mode]).to_upper()+"    /    "+role)
	v.poly([0,52,280,52,202,360,0,360],chosen.accent,0.18)
	v.poly([0,156,229,63,251,63,0,215],chosen.accent,0.25)
	v.poly([8,208,269,92,269,110,20,216],chosen.accent,0.14)
	for n in range(count):
		var i = first_index+n
		var kit = g.db[i].kit
		var x = 265+(n%5)*71
		var y = 62+int(n/5.0)*58
		var selected = hot(g,x,y,67,55,"fighter",i)
		var first = g.seat == 1 and i == g.pick[0]
		var tint = GOLD if selected else (SKY if first else "#3a4165")
		v.box(x,y,67,55,tint)
		v.box(x+2,y+2,63,51,INK)
		A.portrait(v,g,kit.id,x+9,y+2,49,false)
		v.box(x+2,y+43,63,10,tint if selected else INK,1.0 if selected else 0.92)
		v.label(kit.short,x+33,y+48,10,INK if selected else W,0,62,1)
		if first or selected:
			v.box(x,y,18,13,SKY if first else GOLD)
			v.label(word(g,"J1") if first else role,x+9,y+6,9,INK,0,17,1)
	v.oval(127,184,78,6,INK,0.68)
	Cast.showcase(v,g,active,125,184,119,g.seat != 0)
	A.slant(v,40,186,175,17,6,RED)
	v.label(chosen.country.to_upper(),127,194,12,W,0,151,1)
	v.label(chosen.name,127,216,18,W,0,238,2)
	v.label(chosen.titles[4],127,236,13,GOLD,0,231,1)
	if g.presidents:
		if g.mode in ["campaign","tutorial"]:
			var caption = "LUEGO ELIGE UNA BIOGRAFÍA" if g.mode == "campaign" else "TUTORIAL   /   7 LECCIONES"
			v.label(caption,126,259,11,SKY,0,226,1)
			button(v,g,15,292,126,39,"Técnicas","card",active)
			button(v,g,154,292,84,39,"Volver","back")
			return
		var style = "DUELO DE ENERGÍA" if g.energy else "CUERPO A CUERPO"
		v.label(word(g,style) if g.seat == 0 else word(g,"J1")+"   /   "+g.db[g.pick[0]].kit.short+"    VS    "+role,126,254,11,SKY,0,229,1)
		if g.db.size() > 25:
			button(v,g,15,264,225,34,"Norte, Centro y Caribe   ›" if first_index == 0 else "‹   Sudamérica","roster_page",0,true)
		else:
			button(v,g,15,264,103,34,"Técnicas","card",active)
			button(v,g,125,264,115,34,"Cuerpo a cuerpo" if g.energy else "Usar energía","style")
		if g.mode in ["cup","survival"]:
			v.label(word(g,"UNA SOLA VIDA"),81,324,11,GOLD,0,130,1)
		elif g.can_link and g.mode == "local" and g.seat == 0:
			button(v,g,15,305,133,38,"Invitar a un amigo","invite",0,true)
		else:
			button(v,g,15,305,133,38,"Prestar poderes","borrow")
		button(v,g,158,305,82,38,"Volver","back")
	else:
		v.label("TÉCNICAS PROPIAS" if active < Cast.STARS.size() else "PODERES INVITADOS",126,255,10,SKY,0,224,1)
		button(v,g,15,305,139,38,"Poderes propios","presidents")
		button(v,g,164,305,76,38,"Volver","back")
		button(v,g,15,264,225,34,"Invitados con "+player+"   ›","partner")

static func ready(v,g):
	A.stage(v,g,0)
	v.box(-g.border,-g.above,640+2*g.border,360+g.above+g.below,INK,0.14)
	A.face_off(v,g)
	v.box(-g.border,-g.above,640+2*g.border,51+g.above,INK,0.92)
	for i in range(2):
		var kit = Cast.fighter(g,i)
		var style = g.db[g.pick[i]].kit
		var title = kit.alias if kit.id == style.id else "Poderes de "+style.short
		var x = 140+i*360
		var color = GOLD if i == 0 else SKY
		v.label(kit.name,x,17,20,W,0,250,2)
		v.label((word(g,"J1")+"   /   " if i == 0 else "CPU   /   ")+title,x,38,13,color,0,232,1)
	A.slant(v,276,6,78,49,10,RED)
	v.label("VS",321,30,31,W,0,62,2)
	A.slant(v,158,56,318,22,6,INK,0.92)
	v.label(A.NAMES[g.stage]+"   /   "+LEVELS[g.cfg.level],320,67,13,W,0,292,1)
	v.box(-g.border,293,640+2*g.border,67+g.below,INK,0.95)
	button(v,g,24,306,165,41,"Combatir","challenge",0,true)
	button(v,g,200,306,143,41,"Entrenar","warmup")
	button(v,g,354,306,143,41,"Elegir","mode","cpu")
	button(v,g,508,306,108,41,"Menú","home")

static func stage_screen(v, g):
	header(v,g,"Elige escenario",Cast.fighter(g,0).short+"    VS    "+Cast.fighter(g,1).short)
	for cell in range(6):
		var i = 6*g.stage_page+cell
		if i >= A.STAGES.size():
			break
		var x = 20+(cell%3)*203
		var y = 64+int(cell/3.0)*111
		var focus = hot(g,x-2,y-2,197,104,"stage",i)
		var accent = GOLD if focus else "#474e73"
		v.box(x-3,y-3,199,106,accent)
		if i < Tour.FIRST:
			v.image(A.STAGES[i],[],x,y,193,100,false,1.0 if focus else 0.83)
		else:
			Tour.paint(v,g,i,0,x,y,true)
			if not focus:
				v.box(x,y,193,100,INK,0.17)
		var tag = 27+A.GENRES[i].length()*6
		A.slant(v,x,y,tag,17,-4,INK,0.94)
		v.box(x+5,y+6,2,6,SKY)
		v.box(x+9,y+3,2,9,SKY)
		v.box(x+13,y+7,2,5,SKY)
		v.label(A.GENRES[i],x+20,y+8,11,W,-1,tag-23,0)
		v.box(x,y+65,193,35,INK,0.92)
		v.box(x,y+65,193,2,accent)
		v.label(A.NAMES[i],x+8,y+76,14,GOLD if focus else W,-1,177,1)
		v.label(A.CITIES[i],x+8,y+92,10,LI,-1,176,1)
		if focus:
			A.slant(v,x+161,y,27,24,5,GOLD)
			v.label("›",x+177,y+11,19,INK,0,23,1)
	if g.mode in ["cpu","arcade","cup","survival"]:
		button(v,g,25,297,123,38,"CPU  ·  "+word(g,LEVELS[g.cfg.level]),"adjust",["level",1])
	else:
		v.label(Cast.fighter(g,0).name+"   VS   "+Cast.fighter(g,1).name,26,316,12,W,-1,119,1)
	button(v,g,157,297,40,38,"‹","prev_plaza")
	button(v,g,202,297,99,38,str(g.stage_page+1)+" / "+str(int((A.STAGES.size()+5)/6.0))+"   ›","next_plaza")
	button(v,g,311,297,148,38,PROFILES[g.cfg.pad.profile],"adjust",["profile",1])
	button(v,g,482,297,127,38,"Volver","back")

static func overlay(v, g, title, sub):
	v.box(-g.border,-80,640+g.border*2,520,INK,0.8)
	A.slant(v,135,25,354,61,16,RED)
	A.slant(v,144,21,354,61,16,INK)
	v.label(word(g,title),324,44,25,W,0,336,1)
	v.label(sub,324,68,12,GOLD,0,340,1)

static func performance_panel(v,g):
	var frame = g.report[0]
	var presses = g.report[1]
	if frame[0] == 0:
		return
	v.box(9,103,149,196,NAVY,0.95)
	v.label(str(frame[4])+" FPS",21,120,17,GOLD,-1,126,1)
	v.label(str(frame[5])+" pasos/s",21,140,12,W,-1,126)
	v.label(str(frame[0])+" intervalos",21,158,12,LI,-1,126)
	v.label("P50   "+Pace.ms(frame[1]),21,178,12,W,-1,126)
	v.label("P95   "+Pace.ms(frame[2]),21,196,12,W,-1,126)
	v.label(">25 ms   "+str(frame[3]),21,214,12,W,-1,126)
	v.box(19,229,128,1,SKY)
	v.label("Entrada a paso",21,244,12,SKY,-1,126,1)
	v.label(str(presses[0])+" muestras",21,263,12,LI,-1,126)
	v.label(("P95   "+Pace.ms(presses[2])) if presses[0] > 0 else "Sin muestras",21,281,12,W,-1,126)

static func paused(v, g):
	overlay(v,g,"PAUSA",word(g,MODES[g.mode])+"   /   "+A.NAMES[g.stage])
	if g.mode == "exhibition":
		button(v,g,171,102,294,36,"Continuar","pause",0,true)
		button(v,g,171,145,294,36,"Jugar este duelo","challenge")
		button(v,g,171,188,294,36,"Siguiente duelo","show_next")
		button(v,g,171,231,294,36,"Menú","home")
		return
	if g.cfg.fps and g.report.size() == 2 and g.mode not in ["drill","tutorial"]:
		performance_panel(v,g)
	if g.live:
		var msg = "Tu rival está listo" if g.room.partner else "Los dos deben confirmar para seguir"
		v.label(word(g,"Esperando al rival…" if g.room.ready else msg),320,117,14,LI,0,329,1)
		if g.room.ready:
			button(v,g,171,145,294,39,"Cancelar espera","wait_partner")
			button(v,g,171,207,294,39,"Abandonar sala","home")
		else:
			button(v,g,171,145,294,39,"Listo para seguir","pause",0,true)
			button(v,g,171,207,294,39,"Abandonar sala","home")
		return
	button(v,g,171,102,294,36,"Continuar","pause",0,true)
	if g.mode == "drill":
		button(v,g,171,145,294,36,"Ver demostración","demo")
		button(v,g,171,188,294,36,"Intentar ahora","practice")
		button(v,g,171,231,294,36,"Ajustes","settings")
		button(v,g,171,274,294,36,"Volver a técnicas","drill_back")
		return
	button(v,g,171,144,140,33,"Técnicas","help")
	button(v,g,323,144,142,33,"Ajustes","settings")
	if g.mode == "training":
		button(v,g,171,184,140,33,"Reiniciar","retry")
		button(v,g,323,184,142,33,"Combatir CPU","challenge")
	else:
		button(v,g,171,184,294,33,"Reiniciar combate","retry")
	var yy = 225
	if g.mode == "training":
		var dummy = ["Quieto","Guardia alta","Guardia baja","Puño","CPU"][g.dummy]
		button(v,g,171,yy,140,35,dummy,"dummy")
		button(v,g,323,yy,142,35,"Ocultar cajas" if g.boxes else "Ver cajas","boxes")
		yy += 43
		button(v,g,171,yy,140,35,"Ocultar datos" if g.lab.open else "Ver datos","lab")
		button(v,g,323,yy,142,35,"Ritmo  "+Lab.SPEEDS[g.lab.rate],"speed")
		yy += 43
	button(v,g,171,yy,294,35,"Menú principal","home")

static func results(v, g):
	var s = g.s
	var kit = Cast.fighter(g,s.winner)
	var win = s.winner == 0
	var text = word(g,"GANA")+" "+kit.name
	var again = g.mode == "arcade" and win and g.series < 2
	if g.mode == "arcade" and win and not again:
		text = "¡SESIÓN CERRADA!"
	overlay(v,g,text,str(s.points[0])+"    /    "+str(s.points[1])+"       •       "+word(g,MODES[g.mode]))
	A.illustration(v,g,kit.id,186,295,173)
	if g.mode == "campaign":
		if win:
			button(v,g,299,120,232,40,"Leer el final" if g.series == 2 else "Siguiente capítulo","chapter",g.series+1,true)
			button(v,g,299,170,232,36,"Repetir capítulo","retry")
		else:
			button(v,g,299,120,232,40,"Reintentar","retry",0,true)
			button(v,g,299,170,232,36,"Volver a la portada","back")
	elif g.mode in ["cup","survival"]:
		if win and not g.cfg[g.mode].is_empty():
			button(v,g,299,120,232,40,"Siguiente duelo","resume_run",g.mode,true)
		else:
			button(v,g,299,120,232,40,"Nueva participación","mode",g.mode,true)
		button(v,g,299,170,232,36,"Ver copas","events")
	elif g.mode == "online":
		if g.can_link:
			button(v,g,299,120,232,40,"Nueva sala","invite",0,true)
		v.label(word(g,"Resultado confirmado"),415,188,14,SKY,0,228,1)
	else:
		button(v,g,299,120,232,40,"Siguiente duelo" if again else "Revancha","continue" if again else "retry",0,true)
		button(v,g,299,170,232,36,"Cambiar selección","mode",g.mode)
	if g.cfg.history.size() > 0 and g.cfg.history[g.cfg.history.size()-1].has("tape"):
		var index = g.cfg.history.size()-1
		if not g.highlights.is_empty() and mini(s.fighters[0].hp,s.fighters[1].hp) == 0:
			button(v,g,299,216,133,36,"Pelea completa","watch",index)
			button(v,g,441,216,90,36,"Ver K.O.","watch_ko",index,true)
		else:
			button(v,g,299,216,232,36,"Ver repetición","watch",index)
	button(v,g,299,262,232,36,"Menú principal","home")
	if g.mode in ["cup","survival"]:
		var info = str(g.series+int(win))+" victorias"
		if win and g.cfg[g.mode].is_empty():
			info = "¡CAMPEÓN!    /    "+info
		v.label(info,320,324,16,GOLD,0,550,1)
	elif g.mode == "campaign":
		var saved = g.cfg.books[g.chapter.issue]
		var line = word(g,"Sello conseguido") if win and g.chapter.seal else word(g,"Gana y ejecuta")+" "+g.db[g.pick[0]].kit.titles[g.chapter.slot]
		if not win and g.chapter.seal:
			line = word(g,"Poder ejecutado. Falta ganar el duelo.")
		v.label(line+"    /    "+str(Campaign.count(saved[1]))+" "+word(g,"de")+" 3 "+word(g,"sellos"),320,324,13,GOLD,0,565,2)
	else:
		var duel = Campaign.pairing(g.pick[0],g.pick[1]) if g.mode == "arcade" and g.presidents else []
		if not duel.is_empty():
			var status = "RETO CUMPLIDO" if g.goal_hits >= duel[6] else "RETO   "+str(g.goal_hits)+" / "+str(duel[6])
			v.label(status+"    •    "+duel[4],320,324,14,GOLD if g.goal_hits >= duel[6] else LI,0,550,1)
		else:
			v.label(kit.closing,320,324,13,W,0,565,2)

static func events(v,g):
	header(v,g,"Copas","UN JUGADOR   /   ELIMINACIÓN")
	for i in range(2):
		var mode = ["cup","survival"][i]
		var x = 34+295*i
		var row = g.cfg[mode]
		A.slant(v,x,70,270,212,11,INK,0.95)
		v.label(word(g,MODES[mode]).to_upper(),x+137,98,22,GOLD,0,238,1)
		v.label(word(g,["Ocho participantes. Gana tres duelos.","Vence a tus 24 rivales sin perder."][i]),x+136,126,13,W,0,237)
		v.label(word(g,"Títulos")+"  "+str(g.cfg.crowns) if i == 0 else word(g,"Récord")+"  "+str(g.cfg.best)+" "+word(g,"de")+" 24",x+136,151,13,SKY,0,230,1)
		if row.size() == 5:
			button(v,g,x+19,171,225,37,g.db[row[0]].kit.short+"   /   "+word(g,"Duelo")+" "+str(row[2]+1),"resume_run",mode,true)
		button(v,g,x+19,223,225,38,"Nueva partida","mode",mode)
	v.label(word(g,"Se guarda al iniciar cada duelo."),35,318,13,LI,-1,345)
	button(v,g,469,300,126,36,"Volver","back")

static func fixture(v,g):
	var cup = g.mode == "cup"
	var part = ["CUARTOS","SEMIFINAL","FINAL"][g.series] if cup else word(g,"Duelo").to_upper()+" "+str(g.series+1)+" "+word(g,"de").to_upper()+" 24"
	header(v,g,MODES[g.mode],part)
	v.label(A.NAMES[g.stage]+"    /    "+A.CITIES[g.stage],320,78,14,SKY,0,570,1)
	if cup:
		var ids = g.bracket
		for i in range(8):
			var id = ids[i]
			var x = 30+146*int(i/2.0)
			var y = 104+(i%2)*34
			var ink = GOLD if id == g.pick[0] else (SKY if id == g.pick[1] else LI)
			A.slant(v,x,y,136,30,5,NAVY)
			v.label(g.db[id].kit.short,x+68,y+15,13,ink,0,124,1)
		if g.series > 0:
			for i in range(3):
				var score = g.cup_scores[i]
				var id = ids[2+2*i+([1,1,0][i] if score < 0 else int(score/2.0))]
				var label = g.db[id].kit.short
				if score >= 0:
					label += "   2–"+str(score%2)
				v.label(label,249+146*i,188,12,SKY,0,136,1)
			v.label(g.db[g.pick[0]].kit.short,103,188,12,GOLD,0,136,1)
			if g.series == 2 and g.cup_scores[3] >= 0:
				v.label(g.db[g.pick[1]].kit.short+"   2–"+str(g.cup_scores[3]%2),465,209,12,SKY,0,245,1)
	else:
		for i in range(24):
			var x = 23+(i%8)*75
			var y = 105+int(i/8.0)*34
			A.slant(v,x,y,71,29,4,GOLD if i == g.series else NAVY)
			v.label(g.db[g.ladder[i]].kit.short,x+36,y+15,10,INK if i == g.series else (SKY if i < g.series else LI),0,65,1)
	v.label(g.db[g.pick[0]].kit.short+"     VS     "+g.db[g.pick[1]].kit.short,320,242,24,W,0,540,1)
	button(v,g,80,282,231,46,"Combatir","start",0,true)
	button(v,g,337,282,215,46,"Guardar y salir","events")

static func story(v, g):
	A.stage(v,g,0,true)
	header(v,g,"Acta 0"+str(g.series+1),"ARCADE   /   3 DUELOS")
	var rival = Cast.fighter(g,1)
	if Cast.duel(g):
		Cast.showcase(v,g,g.pick[1],510,278,168,true)
	else:
		Cast.preview(v,g,Cast.cast(g,1),510,278,186,true)
	if g.pick[1] >= Cast.STARS.size() and not g.presidents:
		v.label("Poderes de "+g.db[g.pick[1]].kit.short,510,287,12,SKY,0,198,1)
	A.slant(v,20,102,359,135,18,INK,0.95)
	var duel = Campaign.pairing(g.pick[0],g.pick[1]) if g.presidents else []
	if duel.is_empty():
		v.label(SLATE[g.series],54,132,20,GOLD,-1,313,1)
		var text = g.db[g.pick[0]].kit.episodes[g.series]
		paragraph(v,text,54,163,307,40,W)
	else:
		v.label(duel[2],54,122,19,GOLD,-1,307,1)
		paragraph(v,duel[3],54,146,308,41,W)
		v.label("RETO   /   "+duel[4],54,219,12,SKY,-1,308,1)
	button(v,g,48,263,244,42,"Combatir con "+rival.name,"start",0,true)
	button(v,g,443,300,129,32,"Salir","home")

static func onoff(enabled):
	return "Sí" if enabled else "No"

static func row(v, g, x, y, name, value, key, flip=false):
	v.box(x,y,282,35,NAVY,0.79)
	v.label(word(g,name),x+10,y+17,13,W,-1,132)
	if flip:
		button(v,g,x+157,y+2,116,30,str(value),"toggle",key)
	else:
		button(v,g,x+144,y+2,28,30,"−","adjust",[key,-1])
		v.label(word(g,str(value)),x+209,y+18,12,GOLD,0,69,1)
		button(v,g,x+246,y+2,28,30,"+","adjust",[key,1])

static func settings(v, g):
	var cfg = g.cfg
	var pad = cfg.pad
	header(v,g,"Ajustes","GUARDADO AUTOMÁTICO")
	for i in range(3):
		button(v,g,23+199*i,64,191,33,["Controles","Pantalla táctil","Imagen y audio"][i],"section",i,g.section == i)
	if g.section == 0:
		row(v,g,25,114,"Perfil",PROFILES[pad.profile],"profile")
		row(v,g,25,160,"Asistir combos",onoff(pad.profile == 0 or pad.profile == 2 and pad.assist),"assist",true)
		row(v,g,25,206,"Dificultad CPU",LEVELS[cfg.level],"level")
		row(v,g,25,252,"Mostrar botones",onoff(pad.touch),"touch",true)
		button(v,g,330,114,277,36,"Teclado y mandos","bind")
		button(v,g,330,160,277,36,"Mover botones táctiles","edit")
		row(v,g,330,206,"Agarre y gesto",onoff(pad.extras),"extras",true)
		v.label("A   Agarre y escape     T   Gesto" if pad.extras else "P + K    Agarre y escape",335,258,13,SKY,-1,262,1)
		v.label("Doble dirección    Impulso     G    Defensa",335,278,12,W,-1,262)
	elif g.section == 1:
		row(v,g,25,114,"Zona muerta",str(pad.dead)+"%","dead")
		row(v,g,25,160,"Sensibilidad",str(pad.sense)+"%","sense")
		row(v,g,25,206,"Palanca flotante",onoff(pad.floating),"floating",true)
		row(v,g,25,252,"Modo zurdo",onoff(pad.mirror),"mirror",true)
		row(v,g,330,114,"Opacidad",str(pad.opacity)+"%","opacity")
		row(v,g,330,160,"Separación",str(pad.space)+"%","space")
		row(v,g,330,206,"Vibración",str(pad.vibration)+"%","vibration")
		button(v,g,331,252,275,35,"Editar distribución","edit")
	else:
		row(v,g,25,114,"Gráficos",QUALITY[cfg.quality],"quality")
		row(v,g,25,160,"Reducir efectos",onoff(cfg.calm),"calm",true)
		row(v,g,25,206,"FPS y tiempos",onoff(cfg.fps),"fps",true)
		row(v,g,330,114,"Efectos",str(cfg.sound)+"%","sound")
		row(v,g,330,160,"Ambiente",str(cfg.ambience)+"%","ambience")
		if g.has_music:
			row(v,g,330,252,"Música",str(cfg.music)+"%","music")
		row(v,g,330,206,"Subtítulos",onoff(cfg.subtitles),"subtitles",true)
		row(v,g,25,252,"Voces",str(cfg.voice)+"%","voice")
	if g.section == 0:
		button(v,g,204,306,244,34,Words.NAMES[g.cfg.language],"language")
	elif g.section == 2:
		button(v,g,204,306,244,34,"Radio 8 bits","radio")
	if g.section == 1:
		button(v,g,204,306,244,34,"Probar controles","test_pad")
	button(v,g,28,306,148,34,"Créditos","credits")
	button(v,g,477,306,132,34,"Volver","back",0,true)

static func credits(v, g):
	header(v,g,"Créditos","SESIÓN EXTRAORDINARIA")
	for i in range(4):
		var kit = g.db[i].kit
		var x = 31+i*53
		v.box(x,72,47,47,kit.accent)
		A.portrait(v,g,kit.id,x+1,73,45,false)
	v.label("POLITIFIGHTER",257,83,24,GOLD,-1,333,1)
	v.label("Sátira panamericana de ficción",258,108,15,W,-1,334)
	v.box(30,132,575,1,NAVY)
	v.label("ARTE Y SONIDO",31,153,13,SKY,-1,178,1)
	v.label("Arte con ImageGen. Tipografía Cabildo. Golpes con sonidos de Hitokage Production.",32,174,13,W,-1,570)
	v.label("FUENTES",31,204,13,SKY,-1,115,1)
	v.label("Voces de archivo. Créditos, contexto y licencias en references/voice.json.",32,224,13,W,-1,570)
	v.label("github.com/BrokenBulb0/Politifighter",32,243,13,GOLD,-1,351)
	v.label("MOTOR",31,272,13,SKY,-1,108,1)
	v.label("Godot Engine   /   MIT   /   godotengine.org/license",107,272,13,W,-1,493)
	v.label("Música original   /   8 bits",32,321,13,LI,-1,225,1)
	button(v,g,259,304,183,38,"Archivo sonoro","voices")
	button(v,g,477,306,132,34,"Volver","back",0,true)

const SONGS = {
	"menu": ["Sesión extraordinaria","Menú  /  Apertura"],
	"vals": ["La mesa directiva","Menú  /  Vals"],
	"title": ["Primera plana","Portada"],
	"victory": ["Mayoría absoluta","Victoria"],
	"quito": ["Plaza Grande","Ecuador  /  Sanjuanito"],
	"andes": ["El pregón","Ecuador  /  Sanjuanito"],
	"mayo": ["Casa Rosada","Argentina  /  Tango"],
	"arrabal": ["Último corte","Argentina  /  Tango"],
	"guayaquil": ["El Malecón","Ecuador  /  Pasillo"],
	"rio": ["Río Guayas","Ecuador  /  Pasillo"],
	"obelisco": ["Noche en el Obelisco","Argentina  /  Cumbia villera"],
	"villera": ["La tribuna","Argentina  /  Cumbia villera"],
	"lima": ["Plaza Mayor","Perú  /  Chicha"],
	"selva": ["Luces del Cusco","Perú  /  Chicha"],
	"brasilia": ["Las curvas de Brasilia","Brasil  /  Bossa nova"],
	"samba": ["Segunda vuelta","Brasil  /  Samba"],
	"cueca": ["Vuelta en La Moneda","Chile  /  Cueca"],
	"puerto": ["Subida al cerro","Chile  /  Cueca porteña"],
	"candombe": ["Llamadas del Sur","Uruguay  /  Candombe"],
	"milonga": ["A la luz del faro","Uruguay  /  Milonga"],
	"caporales": ["Altura","Bolivia  /  Caporales"],
	"bailecito": ["Pasos de Sucre","Bolivia  /  Bailecito"],
	"ipanema": ["Olas de Río","Brasil  /  Bossa nova"],
	"vallenato": ["Desde el balcón","Colombia  /  Vallenato"],
	"costena": ["Ronda en la muralla","Colombia  /  Cumbia costeña"],
	"joropo": ["Contrapunteo","Venezuela  /  Joropo"],
	"gaita": ["Relámpago del lago","Venezuela  /  Gaita zuliana"],
	"polca": ["Bajo los lapachos","Paraguay  /  Polca paraguaya"],
	"guarania": ["Orillas del Paraná","Paraguay  /  Guarania"],
	"calypso": ["La hora de la plaza","Guyana  /  Calipso"],
	"chutney": ["Mercado del Berbice","Guyana  /  Chutney soca"],
	"kaseko": ["La ribera","Surinam  /  Kaseko"],
	"kawina": ["Tambores del muelle","Surinam  /  Kawina"],
	"maipo": ["Vuelta por el Maipo","Chile  /  Cueca"],
	"pacifico": ["Escaleras del puerto","Chile  /  Cueca porteña"],
	"barrio": ["Barrio Sur","Uruguay  /  Candombe"],
	"orilla": ["La orilla del Plata","Uruguay  /  Milonga"],
	"cumbre": ["Sobre las nubes","Bolivia  /  Caporales"],
	"patio": ["Danza en el patio","Bolivia  /  Bailecito"],
	"carioca": ["Brisa de Copacabana","Brasil  /  Bossa nova"],
	"piedra": ["Calles de piedra","Perú  /  Chicha"],
	"sabana": ["La sabana","Colombia  /  Vallenato"],
	"muralla": ["Noche en la muralla","Colombia  /  Cumbia costeña"],
	"llanos": ["Al pie del Ávila","Venezuela  /  Joropo"],
	"lago": ["El puente del lago","Venezuela  /  Gaita zuliana"],
	"lapacho": ["Flor de lapacho","Paraguay  /  Polca paraguaya"],
	"parana": ["Rumbo al Paraná","Paraguay  /  Guarania"],
	"demerara": ["Demerara","Guyana  /  Calipso"],
	"berbice": ["Sobre el Berbice","Guyana  /  Chutney soca"],
	"rivier": ["Aan de rivier","Surinam  /  Kaseko"],
	"nickerie": ["Noche en Nickerie","Surinam  /  Kawina"],
	"cana": ["La cuesta del reloj","Canadá  /  Reel quebequense"],
	"canb": ["Torre entre la nieve","Canadá  /  Reel quebequense"],
	"usaa": ["Jazz del elevado","Estados Unidos  /  Jump blues"],
	"usab": ["Puente de cobre","Estados Unidos  /  Jump blues"],
	"mexa": ["Campanas del valle","México  /  Son jalisciense"],
	"mexb": ["Serenata tapatía","México  /  Son jalisciense"],
	"blza": ["Luz del muelle","Belice  /  Brukdown"],
	"blzb": ["Bajo los cayos","Belice  /  Brukdown"],
	"cria": ["Telón de marimba","Costa Rica  /  Punto guanacasteco"],
	"crib": ["Brisa de Guanacaste","Costa Rica  /  Punto guanacasteco"],
	"slva": ["Volcán de fondo","El Salvador  /  Xuc"],
	"slvb": ["Dos agujas","El Salvador  /  Xuc"],
	"gtma": ["Bajo el arco","Guatemala  /  Son de marimba"],
	"gtmb": ["Orilla de jade","Guatemala  /  Son de marimba"],
	"hnda": ["Vuelta por los cerros","Honduras  /  Punta"],
	"hndb": ["Tambor del litoral","Honduras  /  Punta"],
	"nica": ["Pasos en la plaza","Nicaragua  /  Palo de mayo"],
	"nicb": ["Viento de mayo","Nicaragua  /  Palo de mayo"],
	"pana": ["Cristal del istmo","Panamá  /  Cumbia panameña"],
	"panb": ["Turno de esclusas","Panamá  /  Cumbia panameña"],
	"atga": ["Pregón en el puerto","Antigua y Barbuda  /  Benna"],
	"atgb": ["Marea de bronce","Antigua y Barbuda  /  Benna"],
	"bhsa": ["Desfile de medianoche","Bahamas  /  Junkanoo"],
	"bhsb": ["Caracol de luz","Bahamas  /  Junkanoo"],
	"brba": ["Reloj de coral","Barbados  /  Spouge"],
	"brbb": ["Vuelta al malecón","Barbados  /  Spouge"],
	"cuba": ["Son de la escalinata","Cuba  /  Son montuno"],
	"cubb": ["Patio de oriente","Cuba  /  Son montuno"],
	"dmaa": ["Mañana de mercado","Dominica  /  Bouyon"],
	"dmab": ["Eco en la colina","Dominica  /  Bouyon"],
	"doma": ["Patio de piedra","República Dominicana  /  Merengue"],
	"domb": ["Subida al Cibao","República Dominicana  /  Merengue"],
	"grda": ["Vuelta del puerto","Granada  /  Soca"],
	"grdb": ["Viernes junto al mar","Granada  /  Soca"],
	"htia": ["Dos torres al sol","Haití  /  Konpa"],
	"htib": ["Balcones de colores","Haití  /  Konpa"],
	"jama": ["Bajo en la bahía","Jamaica  /  Ska"],
	"jamb": ["Arena y contratiempo","Jamaica  /  Ska"],
	"knaa": ["El reloj de la plaza","San Cristóbal y Nieves  /  String band"],
	"knab": ["Falda del volcán","San Cristóbal y Nieves  /  String band"],
	"lcaa": ["Cuadrilla del parque","Santa Lucía  /  Kwadril"],
	"lcab": ["Doble cumbre","Santa Lucía  /  Kwadril"],
	"vcta": ["Ritmo de las arcadas","San Vicente y las Granadinas  /  Ragga soca"],
	"vctb": ["Velas al viento","San Vicente y las Granadinas  /  Ragga soca"],
	"ttoa": ["Vuelta a la sabana","Trinidad y Tobago  /  Calipso y soca"],
	"ttob": ["Última llamada","Trinidad y Tobago  /  Calipso y soca"]
}

static func radio(v,g):
	header(v,g,"Radio 8 bits",word(g,"PISTA")+"  "+str(g.track_id+1)+"   /   "+str(A.MUSIC.size()))
	var song = SONGS[A.MUSIC[g.track_id]]
	A.slant(v,38,79,558,130,18,INK,0.96)
	v.label(song[1],320,102,15,SKY,0,409,1)
	v.label(song[0].to_upper(),320,139,24,GOLD,0,405,1)
	for i in range(36):
		var h = 5 if g.cfg.calm or g.cfg.music == 0 else 4+roundi(17*absf(sin(i*0.5+g.time/14.0)*cos(i+g.time/7.0)))
		v.box(179+i*8,189-h,5,h,RED if i%4 == 0 else SKY)
	button(v,g,48,116,51,48,"‹","tune",-1)
	button(v,g,535,116,51,48,"›","tune",1)
	button(v,g,44,229,222,37,word(g,"Menú")+"  /  "+word(g,"Vals" if g.cfg.waltz else "Apertura"),"waltz")
	button(v,g,287,229,53,37,"−","adjust",["music",-1])
	v.label(word(g,"Música")+"  "+str(g.cfg.music)+"%",423,248,14,W,0,141,1)
	button(v,g,506,229,52,37,"+","adjust",["music",1])
	button(v,g,44,289,222,40,"Voces de archivo","voices")
	button(v,g,379,289,181,40,"Volver","back")

static func recordings(v,g):
	var kit = g.db[g.listen_id].kit
	var clip = g.atlas.recordings[kit.id]
	header(v,g,"Archivo sonoro","VOCES DE ARCHIVO   /   SÁTIRA")
	v.poly([0,52,263,52,177,360,0,360],kit.accent,0.19)
	v.box(26,77,184,184,INK)
	v.box(22,73,184,184,kit.accent)
	A.portrait(v,g,kit.id,25,76,178,false)
	A.slant(v,19,241,191,30,5,INK)
	v.label(kit.short,115,256,18,W,0,178,1)
	v.label(kit.name,238,79,20,kit.light,-1,356,1)
	v.label("«"+kit.phrase+"»",237,110,23,W,-1,357,1)
	A.slant(v,231,133,371,55,5,INK,0.91)
	var peaks = clip.peaks
	var edge = (kit.phrase_frames-g.listening)*peaks.size()/float(kit.phrase_frames)
	for i in range(peaks.size()):
		var h = peaks[i]
		var col = GOLD if g.listening > 0 and i <= edge else SKY
		v.box(234+5*i,160-h,3,h*2,col)
	v.label(clip.label,235,211,13,W,-1,353,1)
	v.label(clip.credit,235,231,13,LI,-1,368)
	v.label(clip.rights,235,252,13,SKY,-1,238,1)
	v.label(str(clip.ms)+" ms",601,252,12,LI,1,110)
	v.label(word(g,"Grabación recortada. Combate de ficción."),236,273,12,LI,-1,367)
	button(v,g,229,295,117,43,"Detener" if g.listening > 0 else "Escuchar","listen",0,true)
	button(v,g,27,295,82,43,"‹","record",-1)
	button(v,g,118,295,82,43,"›","record",1)
	if g.mode != "drill":
		button(v,g,357,295,134,43,"Probar súper","listen_drill")
	button(v,g,502,295,99,43,"Volver","back")

static func calibration(v,g):
	var trial = g.trial
	A.stage(v,g,0)
	A.face_off(v,g)
	v.box(-g.border,-g.above,640+2*g.border,360+g.above+g.below,INK,0.28)
	v.box(-g.border,-g.above,640+2*g.border,41+g.above,INK,0.97)
	var done = trial.directions+trial.task
	var total = 8+trial.tasks.size()
	v.label(str(done)+" / "+str(total),15,19,15,SKY,-1,73,1)
	v.label(TestPad.title(trial),266,19,17,W,0,344,1)
	button(v,g,460,4,102,32,"Resultados","pad_report")
	button(v,g,571,4,60,32,"Salir","back")
	v.box(0,39,640*done/float(total),3,GOLD)
	A.draw_touch(v,g)

static func report(v,g):
	var trial = g.trial
	header(v,g,"Prueba táctil",PROFILES[g.cfg.pad.profile])
	var done = trial.directions+trial.task
	var total = 8+trial.tasks.size()
	v.label("Prueba completa" if done == total else "Prueba parcial",321,81,20,GOLD,0,525,1)
	var names = ["Direcciones","Retos de botones","Contactos simultáneos","Toques de prueba","Sin asignación","Botones fuera del reto"]
	var values = [str(trial.directions)+" / 8",str(trial.task)+" / "+str(trial.tasks.size()),str(trial.peak),str(trial.presses),str(trial.misses),str(trial.other)]
	for i in range(6):
		var x = 29+297*int(i/3.0)
		var y = 106+41*(i%3)
		v.box(x,y,284,35,NAVY)
		v.label(names[i],x+9,y+17,13,W,-1,207)
		v.label(values[i],x+273,y+17,15,SKY,1,56,1)
	v.label("Se cuenta como extra cada botón que el reto no pedía.",320,250,13,LI,0,575)
	v.label("Interrupciones   "+str(trial.interruptions)+"       /       Los resultados se descartan al salir",320,272,12,W,0,573)
	button(v,g,28,304,165,37,"Repetir","test_pad")
	button(v,g,205,304,222,37,"Editar distribución","edit")
	button(v,g,439,304,169,37,"Volver","back")

static func edit(v, g):
	A.stage(v,g,0,true)
	var pad = g.cfg.pad
	var slot = T.slot(pad,g.control)
	var id = T.IDS[slot]
	v.label("Arrastra un control",17,22,18,W,-1,228,2)
	button(v,g,261,6,119,31,"Siguiente","cycle")
	button(v,g,389,6,111,31,"Restaurar","preset")
	button(v,g,509,6,106,31,"Guardar","save_layout",0,true)
	var title = ["Palanca","Puño","Patada","Especial","Guardia","Súper","Pausa","Puño medio","Patada media","Puño fuerte","Patada fuerte","Agarre y escape","Gesto"][slot]
	v.label(title,320,109,15,GOLD,0,170,2)
	row(v,g,25,124,"Tamaño",str(pad.size.get(id,100))+"%","size")
	row(v,g,330,124,"Opacidad",str(pad.alpha.get(id,pad.opacity))+"%","alpha")
	if g.cfg.pad.profile != 1:
		v.label("G  Guardia    •    X  Súper",305,340,12,W,0,231,2)
	A.draw_touch(v,g,true)

static func bind(v, g):
	header(v,g,"Asignación",PROFILES[g.cfg.pad.profile])
	var pad = g.device >= 2
	var labels = ["Izquierda","Derecha","Saltar","Agacharse","Puño","Patada","Especial","Guardia","Súper","Puño medio","Patada media","Puño fuerte","Patada fuerte","Gesto","Agarre"]
	var list = g.cfg.pads[g.device%2] if pad else g.cfg.keys[g.device%2]
	button(v,g,23,65,232,35,["Teclado J1","Teclado J2","Mando J1","Mando J2"][g.device],"device")
	button(v,g,278,65,137,35,"Página "+str(g.bind_page+1)+"/2","page")
	button(v,g,439,65,167,35,"Restaurar","reset_keys")
	for j in range(8):
		var i = j+g.bind_page*8
		if i >= labels.size():
			break
		var x = 25+int(j/4.0)*302
		var y = 116+(j%4)*44
		v.label(labels[i],x,y+17,14,W,-1,136)
		button(v,g,x+134,y,132,34,("Botón " if pad else "")+str(list[i]),"capture",i)
	button(v,g,488,303,120,35,"Volver","back")
	v.label("Las asignaciones repetidas se intercambian.",25,321,12,LI,-1,419)
	if g.capture >= 0:
		g.hot.clear()
		overlay(v,g,"Pulsa un botón" if pad else "Pulsa una tecla",labels[g.capture]+"   /   Esc para cancelar")
		button(v,g,227,190,180,41,"Cancelar","back")

static func guide(v, g):
	var kit = g.db[g.guide].kit
	header(v,g,"Poderes" if g.guide >= Cast.STARS.size() else "Técnicas",kit.name)
	Cast.showcase(v,g,g.guide,95,240,145,false)
	button(v,g,24,266,67,36,"‹","book",-1)
	button(v,g,104,266,67,36,"›","book",1)
	if g.guide_tab == 2:
		A.slant(v,196,65,413,220,10,INK,0.87)
		v.label(kit.strategy[0],219,87,20,kit.accent,-1,368,1)
		paragraph(v,kit.strategy[1],219,122,371,51,W)
		v.box(219,174,369,1,kit.accent)
		paragraph(v,kit.strategy[2],219,196,371,51,LI)
		v.label("SÚPER    /    "+kit.titles[4],219,263,13,GOLD,-1,369,1)
	else:
		var basic = g.guide_tab == 1
		v.label("CASUAL",205,80,12,SKY,-1,94,1)
		v.label("CLÁSICO",332,80,12,SKY,-1,101,1)
		v.label("MOVIMIENTO",441,80,12,SKY,-1,163,1)
		for i in range(6 if basic else 5):
			var yy = 95+i*(29 if basic else 32)
			var hh = 25 if basic else 28
			var highlight = not basic and hot(g,195,yy-1,423,hh+2,"drill",i)
			v.box(195,yy,423,hh,"#354179" if highlight else NAVY,0.96)
			if not basic:
				var learned = (g.cfg.drills[g.guide] & (1 << i)) != 0
				v.box(195,yy,3,hh,GOLD if learned else (SKY if highlight else "#444879"))
				if learned:
					v.label("OK",311,yy+hh*0.5,10,GOLD,0,21,1)
				v.label("›",609,yy+hh*0.5,15,GOLD if highlight else LI,0,10,1)
			var simple = CASUAL[i] if basic else ["S","Adelante + S","Atrás + S","Abajo + S","X   /   MAX"][i]
			var motion = CLASSIC[i] if basic else ["236 P","214 P","214 K","623 P","236236 P"][i]
			v.label(simple,205,yy+hh*0.5,12,W,-1,121 if basic else 94)
			v.label(motion,332,yy+hh*0.5,12,LI,-1,99 if basic else 68)
			if not basic:
				A.technique(v,g,g.guide,i,418,yy+hh*0.5,24,1)
			if basic and i == 3:
				A.grapple_art(v,g,g.guide,2,416,yy+hh*0.5,26,1)
				v.label(kit.grapple.name,441,yy+hh*0.5,13,kit.light,-1,158,1)
			elif not basic and i == 4 and kit.id == "milei":
				v.label("TORMENTA DE",441,yy+7,11,kit.light,-1,158,1)
				v.label("MOTOSIERRA ENERGÉTICA",441,yy+20,11,kit.light,-1,158,1)
			else:
				v.label(BASIC[i] if basic else kit.titles[i],441,yy+hh*0.5,13,kit.light,-1,158,1)
		if basic:
			v.label(word(g,"G al impacto para bloqueo preciso"),98,251,11,LI,0,177)
			v.label(word(g,"Salto   •   G cubre   /   P y luego K al acertar"),97,74,11,GOLD,0,178)
			for j in range(3):
				var slot = Drill.THROW+j
				var x = 195+j*143
				var done = (g.cfg.drills[g.guide] & (1 << slot)) != 0
				button(v,g,x,272,131,32,["Agarre","Cambio de lado","Escape"][j],"drill",slot)
				if done:
					v.box(x+4,301,122,3,GOLD)
		else:
			v.label("2 abajo   •   4 atrás   •   6 adelante   •   1 y 3 diagonales bajas",198,270,12,LI,-1,415)
			v.label("Elige un poder para ver el ejemplo y ensayarlo.",198,289,12,GOLD,-1,411,1)
	for i in range(3):
		button(v,g,192+i*105,310,97,34,["Poderes","Básicos","Táctica"][i],"guide_tab",i,i == g.guide_tab)
	button(v,g,507,310,99,34,"Volver","back")

static func paragraph(v, text, x, y, width, limit, col):
	var line = ""
	var j = 0
	for word in text.split(" "):
		if line.length()+word.length() > limit:
			v.label(line,x,y+j*17,13,col,-1,width)
			line = ""
			j += 1
		line += word+" "
	v.label(line,x,y+j*17,13,col,-1,width)

static func test_face(v,g,id,x,y,size):
	if g.duel_test:
		v.image(g.atlas[id].get("stance","duel-"+id),g.atlas[id].profile,x,y,size,size,false,1.0)
	else:
		A.portrait(v,g,id,x,y,size,false)

static func blind(v, g):
	var group = "EN COMBATE" if g.body_test else ("PERFIL" if g.duel_test else "RETRATO")
	header(v,g,"¿Quién es?",group+"     0"+str(g.blind+1)+"   /   0"+str(g.order.size()))
	var kit = g.db[g.order[g.blind]].kit
	if g.body_test:
		A.slant(v,12,66,284,268,17,INK)
		A.slant(v,17,70,275,259,17,"#404772")
		A.slant(v,76,70,77,259,115,"#4b5181")
		A.slant(v,166,70,11,259,115,"#525a89")
		Cast.study_draw(v,g)
		v.box(19,330,roundi(273*g.study.s.ticks/float(Cast.STUDY_LENGTH)),3,SKY)
	else:
		v.box(32,71,263,263,INK)
		v.box(36,75,255,255,"#404772")
		test_face(v,g,kit.id,36,75,255)
	if g.duel_test:
		# The same beveled frame hides uniform trim and equipment in every crop.
		v.poly([36,219,36,330,209,330],INK)
		v.edge(38,220,210,330,2,GOLD)
	if not g.revealed:
		v.label("Piensa en el nombre",466,112,18,GOLD,0,269,1)
		v.label("Luego comprueba tu respuesta.",466,140,13,LI,0,269)
		button(v,g,339,174,249,44,"Mostrar nombre","reveal")
		v.label("Tus respuestas se quedan aquí.",466,247,12,LI,0,267)
	else:
		v.label(kit.name,466,108,23,W,0,273,1)
		v.label("¿Lo reconociste antes de verlo?",466,139,14,GOLD,0,264,1)
		button(v,g,339,171,249,41,"Sí, acerté","assess",1)
		button(v,g,339,223,249,41,"No lo reconocí","assess",0)
	if g.body_test:
		button(v,g,323,296,101,41,"Reproducir" if g.study.paused else "Pausar","study_pause")
		button(v,g,433,296,84,41,"+1 cuadro","study_frame")
		button(v,g,526,296,82,41,"Volver","back")
	else:
		button(v,g,488,302,115,33,"Volver","back")

static func recognition(v, g):
	var title = "Cuerpos en combate" if g.body_test else ("Rostros del duelo" if g.duel_test else "Prueba de retratos")
	header(v,g,title,"SOLO EN ESTE DISPOSITIVO")
	v.label("PARTICIPANTE",41,82,12,SKY,-1,185,1)
	v.label("ESTA RONDA",337,82,12,SKY,0,116,1)
	v.label("ACIERTOS / INTENTOS",523,82,12,SKY,0,162,1)
	for j in range(g.order.size()):
		var who = g.order[j]
		var kit = g.db[who].kit
		var y = 98+j*43
		var stat = g.cfg.bodies[who] if g.body_test else (g.cfg.profiles[who] if g.duel_test else g.cfg.recognition[who])
		v.box(30,y,582,39,NAVY)
		test_face(v,g,kit.id,34,y+2,35)
		v.label(kit.name,82,y+19,15,W,-1,170,1)
		v.label("Acierto" if g.answers[who] else "Revisar",337,y+19,14,GOLD if g.answers[who] else LI,0,110,1)
		v.label(str(stat[0])+" / "+str(stat[1]),523,y+19,14,W,0,161,1)
	v.label("Resultados declarados por el jugador.",31,307,12,LI,-1,262)
	if g.body_test:
		for j in range(g.order.size()):
			var id = g.order[j]
			button(v,g,30+294*j,206,285,48,"Jugar con "+g.db[id].kit.short,"challenge_body",id,true)
	button(v,g,313,291,163,38,"Nueva prueba","test_body" if g.body_test else ("test_duel" if g.duel_test else "test_art"))
	button(v,g,488,291,116,38,"Menú","back")

static func historical_name(g, rec, seat):
	var k = [rec.a,rec.b]
	var id = k[seat]
	if id < Cast.STARS.size() or rec.get("presidents",false):
		return g.db[id].kit.name
	var players = rec.get("players",[-1,-1])
	var n = players[seat] if players[seat] >= 0 else Cast.owner(id,seat,k[1-seat])
	return g.db[n].kit.short+" · "+g.db[id].kit.short

static func history(v, g):
	header(v,g,"Historial","32 RESULTADOS  /  3 REPETICIONES")
	var logbook = g.cfg.history
	if logbook.size() == 0:
		v.label("Aún no hay resultados.",320,172,17,W,0,500)
	for j in range(6):
		var idx = logbook.size()-1-g.archive-j
		if idx < 0:
			break
		var rec = logbook[idx]
		var y = 69+j*38
		v.box(25,y,585,33,NAVY)
		v.label(historical_name(g,rec,0),38,y+17,14,GOLD if rec.win == 0 else LI,-1,107,1)
		v.label(str(rec.p[0])+" – "+str(rec.p[1]),159,y+17,15,W,0,40,1)
		v.label(historical_name(g,rec,1),191,y+17,14,GOLD if rec.win == 1 else LI,-1,111,1)
		v.label(word(g,MODES[rec.mode]),315,y+17,12,W,-1,88)
		v.label(A.NAMES[rec.arena],512,y+17,11,SKY,1,101)
		if rec.has("tape"):
			button(v,g,534,y,69,31,"Ver","watch",idx)
	if logbook.size() > 6:
		button(v,g,27,309,144,33,"Más resultados","older")
	button(v,g,492,309,114,33,"Volver","back")

static func replay(v, g):
	A.draw(v,g)
	var r = g.replay
	var tape = r.record.tape
	var origin = r.get("origin",0)
	var duration = maxi(1,tape.ticks-origin)
	var elapsed = g.s.ticks-origin
	var label = "ÚLTIMO K.O." if origin > 0 else "REPETICIÓN"
	if r.ended:
		label = "FIN  /  "+str(g.s.points[0])+" – "+str(g.s.points[1]) if r.ok else "REPETICIÓN INCOMPATIBLE"
	elif r.paused:
		label = "REPETICIÓN EN PAUSA"
	v.box(-g.border,285,640+g.border*2,75+g.below,INK,0.94)
	v.box(0,284,640,4,"#383b5a")
	v.box(0,284,roundi(640*elapsed/float(duration)),4,SKY)
	v.label(label,20,310,13,GOLD,-1,200,1)
	v.label(str(int(elapsed/60.0))+" s  /  "+str(int(duration/60.0))+" s",20,334,13,W,-1,156)
	var first = "Reiniciar" if r.ended else ("Seguir" if r.paused else "Pausa")
	button(v,g,215,304,110,38,first,"playback")
	button(v,g,337,304,74,38,["1×","2×","4×"][r.speed],"play_speed")
	button(v,g,423,304,76,38,"+1 F","play_step")
	button(v,g,511,304,101,38,"Volver","back")

static func lab_strip(v, g):
	var lab = g.lab
	var a = g.s.fighters[0]
	var classic = T.classic(g.cfg.pad) and g.cfg.pad.touch
	var x = 158 if classic else (207 if g.cfg.pad.mirror else 157)
	var width = 194 if classic else 276
	# Place speed controls clear of the pause button and the life meters.
	button(v,g,85,59,90,30,"Ritmo  "+Lab.SPEEDS[lab.rate],"speed")
	button(v,g,184,59,51,30,"-30 F","rewind",30)
	button(v,g,244,59,45,30,"-1 F","rewind",1)
	button(v,g,349,59,63,30,"+1 F","frame")
	button(v,g,422,59,87,30,"Acercar","position")
	if g.s.phase != "fight":
		return
	if g.cfg.pad.mirror and classic:
		x = 288
	var cx = x+width*0.5
	A.slant(v,x-4,289,width+2,67,6,INK,0.95)
	var title = Lab.STATES.get(a.mode,"")
	var phases = "Inicio   /   Activo   /   Recuperación"
	if lab.key != "":
		var m = g.db[a.id].book[lab.key]
		title = Lab.describe(g.db,a,lab.key)+"  "+str(lab.age)+"F"
		phases = "Inicio "+str(m.start)+"   Activo "+str(m.active)+"   Fin "+str(m.recover)
		var frames = m.start+m.active+m.recover
		var bx = x+6
		var first = 0
		for j in range(3):
			var next = first+[m.start,m.active,m.recover][j]
			var part = (width-16)*first/float(frames)
			v.box(bx+part,306,(width-16)*next/float(frames)-part,3,[GOLD,RED,SKY][j])
			first = next
		v.box(bx+(width-16)*lab.age/float(frames)-1,304,2,7,W)
	v.label(title,cx,298,12,GOLD,0,width-16,1)
	v.label(phases,cx,317,11,W,0,width-16)
	v.label(lab.result+" "+lab.gap+"    Daño "+str(lab.total)+"    ×"+str(lab.combo),cx,331,12,SKY,0,width-16,1)
	var inputs = ""
	for word in lab.inputs:
		inputs += word+"  "
	if inputs == "":
		inputs = "Entradas  /  5 es neutro"
	v.label(inputs,cx,346,11,LI,0,width-16)

static func drill(v, g):
	var d = g.drill
	var slot = d.slot
	var key = g.cfg.keys[0]
	var button_id = "S" if g.cfg.pad.touch else key[6]
	var action = ""
	if slot < Drill.THROW:
		action = [button_id,"Adelante + "+button_id,"Atrás + "+button_id,"Abajo + "+button_id,"X" if g.cfg.pad.touch else key[8]][slot]
	else:
		action = ("A" if g.cfg.pad.extras else "P + K") if g.cfg.pad.touch else key[14]
		if slot == Drill.REVERSE:
			action = "Atrás + "+action
	var hint = "Prueba   "+action
	if T.classic(g.cfg.pad) and slot < Drill.THROW:
		hint += "    /    "+["236 P","214 P","214 K","623 P","236236 P"][slot]
	if d.demo:
		hint = "Ejemplo   /   "+action
	elif d.last > 0:
		var now = d.cycle+1 >= d.first and d.cycle+1 <= d.last
		var window_label = "¡Ahora!" if now else ("Espera el golpe" if d.reply else "Espera el salto")
		if slot == Drill.ESCAPE and not now:
			window_label = "Espera el agarre"
		hint = window_label+"    "+action
	if d.success > 0:
		hint = "¡Tu turno!" if d.demo else ("¡Escapaste!" if slot == Drill.ESCAPE else "¡Conectado!")
	A.slant(v,14,59,266,29,7,INK,0.95)
	A.slant(v,354,59,266,29,7,INK,0.95)
	var color = GOLD if d.demo else SKY
	var name = Drill.title(g,slot)
	if slot >= Drill.THROW:
		A.grapple_art(v,g,g.guide,3 if slot == Drill.ESCAPE else 2,37,73,27,1)
	else:
		A.technique(v,g,g.guide,slot,37,73,27,1)
	v.label(name,163,73,14,W,0,217,1)
	v.label(hint,488,72,14,color,0,249,1)
	if not d.demo and d.last > 0 and d.success == 0:
		v.box(366,83,244,4,NAVY)
		var width = 244.0/Drill.CYCLE
		v.box(366+(d.first-1)*width,83,(d.last-d.first+1)*width,4,SKY)
		v.box(364+d.cycle*width,80,4,10,GOLD)

static func mastered(v,g):
	var kit = g.db[g.guide].kit
	overlay(v,g,"¡Técnica dominada!",kit.name)
	var slot = g.drill.slot
	if slot >= Drill.THROW:
		A.grapple_art(v,g,g.guide,3 if slot == Drill.ESCAPE else 2,320,125,68,1)
	else:
		A.technique(v,g,g.guide,slot,320,131,71,1)
	v.label(Drill.title(g,slot),320,178,17,kit.light,0,452,1)
	for i in range(Drill.TOTAL):
		var done = (g.cfg.drills[g.guide] & (1 << i)) != 0
		A.slant(v,189+33*i,202,27,5,3,GOLD if done else NAVY)
	button(v,g,184,227,268,41,"Siguiente técnica" if slot < Drill.ESCAPE else "Otro luchador","next_drill" if slot < Drill.ESCAPE else "next_style",0,true)
	button(v,g,156,283,151,39,"Repetir","practice")
	button(v,g,321,283,157,39,"Técnicas","drill_back")

static func lesson(v, g):
	var i = g.lesson
	var hint = word(g,HINTS[i])
	if not g.cfg.pad.touch:
		var keys = g.cfg.keys[0]
		hint = [keys[0]+" / "+keys[1],keys[2],keys[4]+" / "+keys[5],word(g,"Mantén")+" "+keys[7],keys[4]+" → "+keys[9]+" "+word(g,"al conectar"),keys[6],keys[8]][i]
	elif i == 4 and (g.cfg.pad.profile == 1 or g.cfg.pad.profile == 2 and not g.cfg.pad.assist):
		hint = word(g,"Pulsa P y luego MP al conectar")
	A.slant(v,14,59,266,29,7,INK,0.95)
	A.slant(v,354,59,266,29,7,INK,0.95)
	v.label(str(i+1)+"/7    "+word(g,LESSONS[i]),149,73,15,GOLD,0,249,1)
	v.label(word(g,"¡HECHO!") if g.passed else hint,488,73,14,SKY if g.passed else W,0,251,1)

# Shared residency plan. The standard set contains the first four portrait
# pairs and stages. Keep only the extra sheets visible in the current scene.
static func add_art(g,needed,id,fx):
	var kit = g.db[id].kit
	if g.atlas[kit.id].has("sheet"):
		needed[g.atlas[kit.id].sheet] = true
		if fx:
			needed[A.burst_name(id)] = true

static func add_stance(g, needed, index):
	var entry = g.atlas[g.db[index].kit.id]
	if entry.has("stance"):
		needed[entry.stance] = true

static func extra_art(g):
	var needed = {}
	if g.screen == "books":
		for i in range(4,Campaign.NAMES.size()):
			add_art(g,needed,i,false)
	elif g.screen in ["cover","chapter"]:
		add_art(g,needed,g.book_id,false)
		var in_lesson = g.screen == "chapter" and g.series < 3
		var actor = g.pick[0] if in_lesson else g.book_id
		if actor >= Cast.STARS.size():
			needed["actor-"+g.db[actor].kit.id] = true
		if in_lesson:
			add_art(g,needed,actor,true)
	if g.screen == "stage":
		for i in range(maxi(2,g.stage_page*6),mini(Tour.FIRST,g.stage_page*6+6)):
			needed[A.STAGES[i]] = true
	elif g.stage >= 2 and g.stage < Tour.FIRST and g.screen in ["home","fight","pause","result","replay","story","calibrate","edit","ready"]:
		needed[A.STAGES[g.stage]] = true
	if g.presidents and g.screen in ["ready","fight","pause","result","replay","story","chapter","calibrate"]:
		for id in g.pick:
			add_art(g,needed,id,false)
			if id >= Cast.STARS.size() and g.screen != "chapter":
				needed["actor-"+g.db[id].kit.id] = true
	if g.screen in ["fight","pause","replay","result"]:
		for f in g.s.fighters:
			if f.id >= 4:
				needed[A.burst_name(f.id)] = true
	elif g.screen == "select":
		for i in range(maxi(4,g.region_page*25),mini(g.db.size(),(g.region_page+1)*25)):
			add_art(g,needed,i,false)
		var selected = g.focus if g.focus >= 0 and g.focus < g.db.size() else g.highlight
		if selected >= Cast.STARS.size() and selected < g.db.size():
			needed["actor-"+g.db[selected].kit.id] = true
	elif g.screen in ["guide","mastered"]:
		add_art(g,needed,g.guide,true)
		if g.guide >= Cast.STARS.size():
			needed["actor-"+g.db[g.guide].kit.id] = true
	elif g.screen == "voices":
		add_art(g,needed,g.listen_id,false)
	elif g.screen == "blind" and g.body_test:
		var who = g.order[g.blind]
		if who >= Cast.STARS.size():
			needed["actor-"+g.db[who].kit.id] = true
	elif g.screen in ["blind","recognition"]:
		for i in g.order:
			if g.duel_test:
				add_stance(g,needed,i)
			else:
				add_art(g,needed,i,false)
	return needed.keys()

static func draw(v, g):
	var screen = g.screen
	background(v,g)
	if screen == "home":
		home(v,g)
	elif screen == "events":
		events(v,g)
	elif screen == "fixture":
		fixture(v,g)
	elif screen == "books":
		books(v,g)
	elif screen == "cover":
		cover(v,g)
	elif screen == "chapter":
		chapter(v,g)
	elif screen == "ready":
		ready(v,g)
	elif screen == "select":
		select_screen(v,g)
	elif screen == "stage":
		stage_screen(v,g)
	elif screen in ["fight","pause","result"]:
		A.draw(v,g)
		if screen == "fight":
			if g.mode == "exhibition":
				# Leave the two centre rows for the technique and the speaker.
				button(v,g,9,308,64,41,"Menú","home")
				button(v,g,81,308,63,41,"Pausa","pause")
				button(v,g,494,308,66,41,"Jugar","challenge",0,true)
				button(v,g,568,308,62,41,"Otra","show_next")
				return
			if g.mode == "tutorial":
				lesson(v,g)
			if g.mode == "drill":
				drill(v,g)
			if g.mode == "training" and g.lab.open:
				lab_strip(v,g)
			if g.mode == "campaign" and g.s.phase == "fight" and g.film == 0:
				seal(v,g)
			A.draw_touch(v,g)
			if g.resume > 0:
				v.label(word(g,"LISTOS"),320,176,31,GOLD,0,250,2)
		elif screen == "pause":
			paused(v,g)
		else:
			results(v,g)
	elif screen == "mastered":
		mastered(v,g)
	elif screen == "graduate":
		overlay(v,g,"¡Práctica superada!","7 / 7")
		button(v,g,197,161,242,41,"Jugar contra CPU","mode","cpu")
		button(v,g,197,218,242,41,"Menú principal","home")
	elif screen == "settings":
		settings(v,g)
	elif screen == "credits":
		credits(v,g)
	elif screen == "radio":
		radio(v,g)
	elif screen == "voices":
		recordings(v,g)
	elif screen == "calibrate":
		calibration(v,g)
	elif screen == "pad_report":
		report(v,g)
	elif screen == "edit":
		edit(v,g)
	elif screen == "bind":
		bind(v,g)
	elif screen == "story":
		story(v,g)
	elif screen == "guide":
		guide(v,g)
	elif screen == "blind":
		blind(v,g)
	elif screen == "recognition":
		recognition(v,g)
	elif screen == "replay":
		replay(v,g)
	elif screen == "history":
		history(v,g)

static func print_cover(v,g,id,x,y,size):
	var kit = g.db[id].kit
	v.box(x-3,y-3,size+6,size+6,W)
	if g.covers and id < 4:
		v.image("editions",g.atlas.editions[id],x,y,size,size,false,1.0)
	else:
		v.box(x,y,size,size,kit.accent)
		A.portrait(v,g,kit.id,x,y,size,false)

static func books(v,g):
	var count = 0
	var badges = 0
	for row in g.cfg.books:
		count += 1 if row[0] == 3 else 0
		badges += Campaign.count(row[1])
	var issues = Campaign.ROUTES.size()
	header(v,g,"Elige una biografía",str(count)+" / "+str(issues)+" "+word(g,"ETAPAS")+"    "+str(badges)+" / "+str(issues*3)+" "+word(g,"SELLOS"))
	var id = g.focus if g.focus < Campaign.NAMES.size() else g.book_id
	var subject = g.db[id].kit
	v.poly([0,52,269,52,209,360,0,360],subject.accent,0.2)
	v.label(Campaign.PERIODS[id],127,73,13,SKY,0,222,1)
	v.box(60,89,134,134,subject.light)
	A.portrait(v,g,subject.id,63,92,128,false)
	A.slant(v,18,207,211,24,5,GOLD)
	v.label(subject.name,126,219,16,INK,0,203,1)
	v.label(Campaign.NAMES[id],126,246,16,W,0,224,1)
	var player = g.db[g.hero].kit.short if g.hero >= 0 else subject.short
	v.label(word(g,"JUEGAS CON")+" "+player,126,269,12,GOLD,0,220,1)
	v.label(word(g,"Los combates son ficticios."),126,286,12,LI,0,224)
	for i in range(Campaign.NAMES.size()):
		var x = 264+(i%5)*71
		var y = 62+int(i/5.0)*58
		var kit = g.db[i].kit
		var selected = hot(g,x,y,67,55,"cover",i)
		var tint = GOLD if selected else "#42496e"
		v.box(x,y,67,55,tint)
		v.box(x+2,y+2,63,51,INK)
		print_cover(v,g,i,x+15,y+5,37)
		v.box(x+2,y+42,63,11,tint if selected else INK)
		v.label(kit.short,x+33,y+47,10,INK if selected else W,0,61,1)
		for route in range(Campaign.PARTS[i].size()):
			var row = g.cfg.books[Campaign.issue_id(i,route)]
			for j in range(3):
				var col = GOLD if row[1] & (1<<j) else (SKY if row[0] > j else "#495177")
				A.diamond(v,x+8+route*51,y+11+j*12,3,col)
	button(v,g,34,301,181,39,"Cambiar luchador","back")

# Run the selected fighter's seal move on the same timeline as the bout.
# The book's historical subject may be different from the player.
static func seal_demo(v,g,actor):
	var slot = g.chapter.slot
	var key = B.KEYS[slot]
	var m = g.db[actor].book[key]
	var duration = m.start+m.active+m.recover
	var age = g.motion%(duration+57)-20
	var elapsed = age-m.start
	var phase = clampf(elapsed/float(m.active),0.0,1.0)
	var lift = 0 if g.cfg.calm or slot != 3 else roundi(22*sin(phase*PI))
	var stride = 0 if g.cfg.calm or slot != 1 else roundi(19*sin(PI*clampf(age/float(duration),0.0,1.0)))
	Cast.demonstrate(v,g,actor,key,age,119+stride,291-lift,156,false)
	if not g.cfg.calm and elapsed > 0 and elapsed <= m.active:
		var surge = sin(PI*phase)
		var span = (72 if slot == 4 else 45)+28*surge
		var x = 195+34*phase if slot != 3 else 198
		var y = 201-lift if slot != 3 else 198-70*phase
		A.star(v,x,y,span*0.56,9,phase*0.9,g.db[actor].kit.light,0.32)
		A.technique(v,g,actor,slot,x,y,span,1)

static func book_panel(v,g):
	var id = g.book_id
	var lesson = g.screen == "chapter" and g.series < 3
	var actor = g.pick[0] if lesson else id
	var kit = g.db[actor].kit
	v.poly([-g.border,51,327,51,246,360,-g.border,360],kit.accent,0.25)
	v.box(302,61,319,287,INK,0.91)
	v.box(19,65,276,276,INK)
	v.box(22,68,270,270,kit.accent,0.32)
	A.slant(v,37,68,85,229,98,kit.accent,0.36)
	A.slant(v,128,68,5,229,98,kit.light,0.54)
	v.oval(151,294,115,11,INK,0.84)
	if lesson:
		seal_demo(v,g,actor)
	else:
		Cast.showcase(v,g,actor,139,291,174,false)
	if actor != id:
		A.portrait(v,g,g.db[id].kit.id,27,74,35,false)
		v.label(g.db[id].kit.name,69,91,14,W,-1,209,1)
	A.slant(v,16,305,261,28,6,INK)
	v.label(kit.name,37,319,18,kit.light,-1,203,1)
	v.label(word(g,"J1") if lesson else ("0" if id < 9 else "")+str(id+1),258,319,14,GOLD,0,25,1)

static func cover(v,g):
	var id = g.book_id
	header(v,g,Campaign.NAMES[id],Campaign.PERIODS[id])
	book_panel(v,g)
	v.label(word(g,"Elige una etapa"),317,83,18,GOLD,-1,290,1)
	paragraph(v,Campaign.LEADS[id],317,109,286,38,W)
	for route in range(Campaign.PARTS[id].size()):
		var row = g.cfg.books[Campaign.issue_id(id,route)]
		var y = 181+route*52
		var active = hot(g,314,y,290,44,"read",route)
		A.slant(v,313,y,290,44,5,GOLD if active else NAVY)
		var col = INK if active else W
		v.label(Campaign.PARTS[id][route],328,y+15,17,col,-1,168,1)
		var action = ["Comenzar","Seguir en el capítulo 2","Seguir en el capítulo 3","Volver a leer el final"][row[0]]
		v.label(word(g,action),328,y+33,11,col if active else LI,-1,180)
		v.label(str(Campaign.count(row[1]))+" / 3 "+word(g,"sellos"),546,y+22,12,col if active else SKY,0,76,1)
		v.label("›",590,y+21,23,col,0,15,1)
	button(v,g,315,296,162,38,word(g,"Dificultad")+"   "+word(g,LEVELS[g.cfg.level]),"adjust",["level",1])
	button(v,g,486,296,116,38,"Biografías","back")

const COMBO = ["S","Adelante + S","Atrás + S","Abajo + S","X con MAX"]

static func chapter(v,g):
	var book = g.chapter
	var kit = g.db[g.pick[0]].kit
	var content = Campaign.ROUTES[book.issue]
	var story_line = content[g.series]
	var row = g.cfg.books[book.issue]
	var ending = g.series == 3
	var side = word(g,"FINAL") if ending else word(g,"CAPÍTULO")+" "+str(g.series+1)+" "+word(g,"de").to_upper()+" 3"
	header(v,g,Campaign.NAMES[book.book],["I","II"][book.route]+"    /    "+side)
	book_panel(v,g)
	v.label(story_line[0],317,84,19,GOLD,-1,288,1)
	paragraph(v,story_line[1],317,113,288,38,W)
	if ending:
		var bonus = row[1] == 7
		if book.issue < Campaign.EXTRA.size():
			v.label(Campaign.EXTRA[book.issue],317,167,11,SKY,-1,286)
		v.label(word(g,"EDICIÓN EXTRA" if bonus else "ELIGE UN CAPÍTULO"),317,189,13,SKY,-1,189,1)
		v.label(str(Campaign.count(row[1]))+" / 3 "+word(g,"SELLOS"),606,189,12,GOLD,1,92,1)
		paragraph(v,content[4][1] if bonus else word(g,"Reúne tres sellos para leer el dato extra."),317,211,287,38,LI)
		button(v,g,314,295,160,39,"Otras biografías","books",0,true)
		button(v,g,486,295,117,39,"Portada","back")
		for i in range(3):
			var saved = (row[1] & (1<<i)) != 0
			button(v,g,315+i*98,251,91,34,word(g,"Cap.")+" "+str(i+1),"chapter",i)
			A.diamond(v,328+i*98,268,4,GOLD if saved and g.focus != i+2 else (INK if saved else LI))
		return
	var rival = Cast.fighter(g,1)
	v.box(317,181,288,1,"#46547c")
	v.label(word(g,"SELLO   /   USA ESTE PODER Y GANA"),317,195,12,SKY,-1,288,1)
	v.label(kit.titles[book.slot],317,219,15,W,-1,288,1)
	v.label(word(g,COMBO[book.slot]),317,239,13,GOLD,-1,287,1)
	A.portrait(v,g,rival.id,316,249,35,true)
	v.label(Cast.fighter(g,0).short+"   VS   "+rival.short,360,258,14,W,-1,241,1)
	v.label(word(g,"DUELO FICTICIO")+"   /   "+A.NAMES[g.stage],360,276,11,LI,-1,248,1)
	button(v,g,315,295,161,39,"Combatir","start",0,true)
	button(v,g,486,295,117,39,"Portada","back")

static func seal(v,g):
	var done = g.chapter.seal
	var text = word(g,"PODER EJECUTADO") if done else word(g,"SELLO")+"    /    "+word(g,COMBO[g.chapter.slot]).to_upper()
	var cx = 320
	if g.cfg.pad.touch:
		cx = 290 if not g.cfg.pad.mirror else 350
	if g.cfg.pad.touch and T.classic(g.cfg.pad):
		cx += -20 if not g.cfg.pad.mirror else 20
	var y = 306
	if g.cfg.subtitles:
		for fx in g.fx:
			if fx.kind == "quote" and fx.age >= 0:
				y = 332
	A.slant(v,cx-80,y,157,23,5,INK,0.93)
	A.diamond(v,cx-68,y+11,5,GOLD if done else LI)
	v.label(text,cx+5,y+12,12,GOLD if done else W,0,129,1)
