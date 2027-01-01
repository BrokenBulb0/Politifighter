extends RefCounted
const Words = preload("res://src/ui/words.gd")
const Tour = preload("res://src/view/tour.gd")
const Campaign = preload("res://src/modes/campaign.gd")
const Body = preload("res://src/view/actors.gd")
const B = preload("res://src/combat/bout.gd")
const T = preload("res://src/input/touch.gd")
const TestPad = preload("res://src/input/calibration.gd")
const Lab = preload("res://src/combat/training.gd")
const INK = "#0d1028"
const W = "#fff8df"
const GOLD = "#ffda44"
const SKY = "#66f4f4"
const RED = "#ff4933"
const STAGES = ["quito","mayo","guayaquil","obelisco","lima","brasilia","santiago","valparaiso","montevideo","colonia","lapaz","sucre","rio","cusco","bogota","cartagena","caracas","maracaibo","asuncion","encarnacion","georgetown","newamsterdam","paramaribo","nickerie","quebec","toronto","newyork","goldengate","zocalo","guadalajara","belize","sanpedro","sanjose","liberia","sansalvador","santaana","antigua","flores","tegucigalpa","laceiba","leon","bluefields","panama","colon","stjohns","englishharbour","nassau","freeport","bridgetown","speightstown","habana","santiagocuba","roseau","portsmouth","santodomingo","santiagord","stgeorges","gouyave","caphaitien","jacmel","kingston","ochorios","basseterre","charlestown","castries","soufriere","kingstown","bequia","portspain","scarborough"]
const GENRES = ["Sanjuanito","Tango","Pasillo","Cumbia villera","Chicha","Bossa nova / Samba","Cueca","Cueca porteña","Candombe","Milonga","Caporales","Bailecito","Bossa nova","Chicha","Vallenato","Cumbia costeña","Joropo","Gaita zuliana","Polca paraguaya","Guarania","Calipso","Chutney soca","Kaseko","Kawina","Reel quebequense","Reel quebequense","Jump blues","Jump blues","Son jalisciense","Son jalisciense","Brukdown","Brukdown","Punto guanacasteco","Punto guanacasteco","Xuc","Xuc","Son de marimba","Son de marimba","Punta","Punta","Palo de mayo","Palo de mayo","Cumbia panameña","Cumbia panameña","Benna","Benna","Junkanoo","Junkanoo","Spouge","Spouge","Son montuno","Son montuno","Bouyon","Bouyon","Merengue","Merengue","Soca","Soca","Konpa","Konpa","Ska","Ska","String band","String band","Kwadril","Kwadril","Ragga soca","Ragga soca","Calipso y soca","Calipso y soca"]
const NAMES = ["PLAZA GRANDE","PLAZA DE MAYO","MALECÓN","OBELISCO","PLAZA MAYOR","CONGRESO NACIONAL","LA MONEDA","CERRO ALEGRE","PLAZA INDEPENDENCIA","EL FARO","EL MIRADOR","PLAZA 25 DE MAYO","COPACABANA","PLAZA DE ARMAS","PLAZA DE BOLÍVAR","TORRE DEL RELOJ","EL SILENCIO","LA CHINITA","PALACIO DE LÓPEZ","COSTANERA","ST. GEORGE","AYUNTAMIENTO","PALACIO PRESIDENCIAL","EL MUELLE","CHÂTEAU FRONTENAC","HARBOURFRONT","EAST RIVER","GOLDEN GATE","EL ZÓCALO","PLAZA DE ARMAS","FORT GEORGE","AMBERGRIS CAYE","TEATRO NACIONAL","PARQUE CENTRAL","PLAZA BARRIOS","PARQUE LIBERTAD","SANTA CATALINA","LAGO PETÉN ITZÁ","PLAZA MORAZÁN","MUELLE HISTÓRICO","LA CATEDRAL","LA BAHÍA","CINTA COSTERA","AGUA CLARA","HERITAGE QUAY","EL ASTILLERO","BAY STREET","PORT LUCAYA","CAREENAGE","ESPLANADE","EL CAPITOLIO","PARQUE CÉSPEDES","OLD MARKET","CABRITS","ALCÁZAR DE COLÓN","EL MONUMENTO","CARENAGE","EL EMBARCADERO","PLACE NOTRE-DAME","PASEO MARÍTIMO","WATERFRONT","TURTLE BEACH","THE CIRCUS","MUELLE DE NEVIS","DEREK WALCOTT SQ.","LOS PITONS","BAY STREET","ADMIRALTY BAY","QUEEN’S PARK","FORT KING GEORGE"]
const CITIES = ["QUITO  /  ECUADOR","BUENOS AIRES  /  ARGENTINA","GUAYAQUIL  /  ECUADOR","BUENOS AIRES  /  ARGENTINA","LIMA  /  PERÚ","BRASILIA  /  BRASIL","SANTIAGO  /  CHILE","VALPARAÍSO  /  CHILE","MONTEVIDEO  /  URUGUAY","COLONIA  /  URUGUAY","LA PAZ  /  BOLIVIA","SUCRE  /  BOLIVIA","RÍO DE JANEIRO  /  BRASIL","CUSCO  /  PERÚ","BOGOTÁ  /  COLOMBIA","CARTAGENA  /  COLOMBIA","CARACAS  /  VENEZUELA","MARACAIBO  /  VENEZUELA","ASUNCIÓN  /  PARAGUAY","ENCARNACIÓN  /  PARAGUAY","GEORGETOWN  /  GUYANA","NEW AMSTERDAM  /  GUYANA","PARAMARIBO  /  SURINAM","NIEUW NICKERIE  /  SURINAM","QUEBEC  /  CANADÁ","TORONTO  /  CANADÁ","NUEVA YORK  /  ESTADOS UNIDOS","SAN FRANCISCO  /  ESTADOS UNIDOS","CIUDAD DE MÉXICO  /  MÉXICO","GUADALAJARA  /  MÉXICO","CIUDAD DE BELICE  /  BELICE","SAN PEDRO  /  BELICE","SAN JOSÉ  /  COSTA RICA","LIBERIA  /  COSTA RICA","SAN SALVADOR  /  EL SALVADOR","SANTA ANA  /  EL SALVADOR","ANTIGUA GUATEMALA  /  GUATEMALA","FLORES  /  GUATEMALA","TEGUCIGALPA  /  HONDURAS","LA CEIBA  /  HONDURAS","LEÓN  /  NICARAGUA","BLUEFIELDS  /  NICARAGUA","PANAMÁ  /  PANAMÁ","COLÓN  /  PANAMÁ","SAINT JOHN’S  /  ANTIGUA Y BARBUDA","ENGLISH HARBOUR  /  ANTIGUA Y BARBUDA","NASÁU  /  BAHAMAS","FREEPORT  /  BAHAMAS","BRIDGETOWN  /  BARBADOS","SPEIGHTSTOWN  /  BARBADOS","LA HABANA  /  CUBA","SANTIAGO DE CUBA  /  CUBA","ROSEAU  /  DOMINICA","PORTSMOUTH  /  DOMINICA","SANTO DOMINGO  /  REPÚBLICA DOMINICANA","SANTIAGO DE LOS CABALLEROS  /  REPÚBLICA DOMINICANA","SAINT GEORGE’S  /  GRANADA","GOUYAVE  /  GRANADA","CAP-HAÏTIEN  /  HAITÍ","JACMEL  /  HAITÍ","KINGSTON  /  JAMAICA","OCHO RÍOS  /  JAMAICA","BASSETERRE  /  SAN CRISTÓBAL Y NIEVES","CHARLESTOWN  /  SAN CRISTÓBAL Y NIEVES","CASTRIES  /  SANTA LUCÍA","SOUFRIÈRE  /  SANTA LUCÍA","KINGSTOWN  /  SAN VICENTE Y LAS GRANADINAS","PORT ELIZABETH  /  SAN VICENTE Y LAS GRANADINAS","PUERTO ESPAÑA  /  TRINIDAD Y TOBAGO","SCARBOROUGH  /  TRINIDAD Y TOBAGO"]

const TRACKS = ["quito","mayo","guayaquil","obelisco","lima","brasilia","cueca","puerto","candombe","milonga","caporales","bailecito","ipanema","selva","vallenato","costena","joropo","gaita","polca","guarania","calypso","chutney","kaseko","kawina","cana","canb","usaa","usab","mexa","mexb","blza","blzb","cria","crib","slva","slvb","gtma","gtmb","hnda","hndb","nica","nicb","pana","panb","atga","atgb","bhsa","bhsb","brba","brbb","cuba","cubb","dmaa","dmab","doma","domb","grda","grdb","htia","htib","jama","jamb","knaa","knab","lcaa","lcab","vcta","vctb","ttoa","ttob"]
const MUSIC = ["menu","vals","title","victory","quito","andes","mayo","arrabal","guayaquil","rio","obelisco","villera","lima","selva","brasilia","samba","cueca","puerto","candombe","milonga","caporales","bailecito","ipanema","vallenato","costena","joropo","gaita","polca","guarania","calypso","chutney","kaseko","kawina","maipo","pacifico","barrio","orilla","cumbre","patio","carioca","piedra","sabana","muralla","llanos","lago","lapacho","parana","demerara","berbice","rivier","nickerie","cana","canb","usaa","usab","mexa","mexb","blza","blzb","cria","crib","slva","slvb","gtma","gtmb","hnda","hndb","nica","nicb","pana","panb","atga","atgb","bhsa","bhsb","brba","brbb","cuba","cubb","dmaa","dmab","doma","domb","grda","grdb","htia","htib","jama","jamb","knaa","knab","lcaa","lcab","vcta","vctb","ttoa","ttob"]
const SECOND = ["andes","arrabal","rio","villera","selva","samba","maipo","pacifico","barrio","orilla","cumbre","patio","carioca","piedra","sabana","muralla","llanos","lago","lapacho","parana","demerara","berbice","rivier","nickerie","canb","cana","usab","usaa","mexb","mexa","blzb","blza","crib","cria","slvb","slva","gtmb","gtma","hndb","hnda","nicb","nica","panb","pana","atgb","atga","bhsb","bhsa","brbb","brba","cubb","cuba","dmab","dmaa","domb","doma","grdb","grda","htib","htia","jamb","jama","knab","knaa","lcab","lcaa","vctb","vcta","ttob","ttoa"]

static func display_type(title, size, style):
	return style > 0 and (size >= 20 or title.to_upper() == title)

static func slant(v, x, y, width, h, lean, color, alpha=1.0):
	v.poly([x+lean,y,x+width+lean,y,x+width,y+h,x,y+h],color,alpha)

static func diamond(v, x, y, r, color, alpha=1.0):
	v.poly([x,y-r,x+r,y,x,y+r,x-r,y],color,alpha)

static func star(v, x, y, radius, n, rot, col, alpha=1.0):
	var pts = []
	for i in range(n*2):
		var angle = rot + i*PI/n
		var r = radius*(0.36 if i%2 == 1 else 1.0)
		pts.append(roundi(x+cos(angle)*r))
		pts.append(roundi(y+sin(angle)*r))
	v.poly(pts,col,alpha)

static func illustration(v, g, id, center, foot, height, flip=false):
	# A still from the editorial gallery. In the arena Actors selects cels.
	if g.atlas[id].has("sheet"):
		var size = mini(height,206)
		var left = roundi(center-size*0.5)
		var top = roundi(foot-height*0.5-size*0.5)
		v.box(left-4,top-4,size+8,size+8,INK,0.86)
		v.box(left-2,top-2,size+4,size+4,GOLD)
		portrait(v,g,id,left,top,size,flip)
		return
	var rect = g.atlas[id].full
	var w = roundi(rect[2]*height/float(rect[3]))
	v.image(id,rect,roundi(center-w*0.5),foot-height,w,height,flip,1.0)

static func portrait(v, g, id, x, y, size, flip):
	v.image(g.atlas[id].get("sheet",id),g.atlas[id].face,x,y,size,size,flip,1.0)

# Still artwork is always registered at a fixed station.
const STANCES = ["bucaram","milei","correa","moreno"]
const HEIGHTS = [179,185,190,167]
const BASELINE = 282
static func stance(v, g, id, center, foot, height, flip=false):
	if not g.atlas[id].has("duel"):
		illustration(v,g,id,center,foot,height,flip)
		return
	var rect = g.atlas[id].duel
	var wide = roundi(height*rect[2]/float(rect[3]))
	var tall = height
	if wide > height*1.15:
		wide = roundi(height*1.15)
		tall = roundi(wide*rect[3]/float(rect[2]))
	v.image(g.atlas[id].get("stance","duel-"+id),rect,center-roundi(wide*0.5),foot-tall,wide,tall,flip,1.0)

static func station(seat):
	return 196 if seat == 0 else 444

static func face_off(v, g):
	for f in g.s.fighters:
		var x = station(f.seat)
		var actor = Body.index(g,f)
		var h = HEIGHTS[actor] if actor < HEIGHTS.size() else 178+clampi(g.db[actor].kit.height-136,-12,16)
		var side = 1-f.seat*2
		v.oval(x,BASELINE,roundi(h*0.56),9,INK,0.41)
		v.oval(x,BASELINE-1,roundi(h*0.48),5,INK,0.42)
		for k in [-1,1]:
			v.oval(x+k*h*0.36,BASELINE-1,24,4,INK,0.6)
		Body.preview(v,g,actor,x,BASELINE,h,side < 0)

# The power field moves independently of the two performers. Its core
# and leading shield are aligned to the same hurtboxes as training mode.
static func podium(g,seat):
	return 320+(2*seat-1)*(174+mini(36,int(g.margin*0.42)))

static func delegates(v,g):
	for seat in range(2):
		var kit = g.db[g.pick[seat]].kit
		var x = podium(g,seat)
		var h = HEIGHTS[g.pick[seat]] if g.pick[seat] < 4 else 178+clampi(kit.height-136,-12,16)
		var foot = 275
		v.oval(x,foot,roundi(h*0.56),8,INK,0.36)
		v.oval(x,foot,roundi(h*0.44),5,INK,0.48)
		var f = g.s.fighters[seat]
		var lift = 0 if g.cfg.calm else mini(40,roundi(f.y/12.0))
		Body.display_cel(v,g,f.id,Body.pose(g,f),x,foot-lift,h,seat == 1)

static func field(v,g,f,pan):
	if f.mode == "ko":
		return
	var kit = g.db[f.id].kit
	var face = f.face
	var x = roundi(f.x/4.0)-64-pan
	var foot = BASELINE-roundi(f.y/4.0)
	var bounds = B.hurt(g.db,f)[0]
	var h = roundi((bounds[3]-f.y)/4.0)
	var y = foot-roundi(h*0.5)
	var start = [podium(g,f.seat)+(1-2*f.seat)*49,190]
	var guarded = f.mode in ["guard","blockstun"] or (f.pad.held & 128) != 0 and f.mode == "crouch"
	var pressured = f.mode in ["active","startup","dash","blockstun"]
	var t = 0 if g.cfg.calm else g.motion
	var radiance = 0.62 if pressured else 0.31
	var hue = GOLD if f.seat == 0 else SKY
	var col = hue if guarded else kit.light
	var charge = 0.0
	if f.move != "" and f.mode == "startup":
		charge = f.age/float(B.move_data(g.db,f).start)
	var core = clampi(roundi(h*0.53),39,68)+roundi(charge*12)
	v.oval(x,BASELINE-1,kit.wide+10,4,INK,0.39)
	v.oval(x,BASELINE-2,kit.wide,2,hue,0.73)
	surge(v,start,x,y,5 if pressured else 3,kit.accent,radiance)
	if g.cfg.quality > 0 and not g.cfg.calm and absi(x-start[0]) > 55:
		for i in range(2+g.cfg.quality):
			var u = ((t*3+i*37)%100)/100.0
			var sx = lerpf(start[0],x,u)
			var sy = lerpf(start[1],y,u)+sin(u*PI)*sin(u*7+i*2)*7
			v.edge(sx,sy,sx+(x-start[0])*0.05,sy+(y-start[1])*0.05,1+i%2,col,0.58)
	if f.mode in ["hitstun","knockdown"]:
		trail(v,g,f.id,3,x-face*12,y,core,-face,0.64)
		core = roundi(core*0.75)
	energy(v,g,f.id,x,y,core+7,0.84)
	if f.id >= 4:
		burst(v,g,f.id,0,x,y,core,face,1.0)
	else:
		technique(v,g,f.id,0,x,y,roundi(core*0.86),face,1.0)
	var front = x+face*(kit.wide+3)
	trail(v,g,f.id,2,front,y,h-2,face,0.98 if guarded else (0.57 if f.inv == 0 else 0.22))
	if guarded:
		trail(v,g,f.id,2,front+face*6,y,h+9,face,0.81)
	if f.move == "":
		return
	var m = B.move_data(g.db,f)
	if f.move in B.KEYS and g.cfg.subtitles and f.mode != "recovery" and f.move != "super":
		var slot = {"s0":0,"s1":1,"s2":2,"s3":3}[f.move]
		var cx = 148 if f.seat == 0 else 492
		slant(v,cx-76,57,149,18,4,INK,0.93)
		v.label(kit.titles[slot],cx,66,12,col,0,142,1)
	if not Body.IMPACT.has(f.move):
		return
	var length = B.reach(f,m)
	var duration = f.age-m.start
	var tip = x+face*length
	var cy = foot-roundi((m.bottom+m.top)*0.5)
	if f.mode == "startup":
		energy(v,g,f.id,x+face*roundi(charge*21),cy,10+charge*17,0.93)
	elif duration <= m.active+4:
		var kick = f.move in ["lk","mk","hk","ck","ak"]
		var fade = clampf((m.active+4-duration)*0.25,0.0,1.0)
		surge(v,[x,y],tip,cy,3+m.power,kit.accent,fade)
		trail(v,g,f.id,1 if kick else 0,tip,cy,length,face,fade)

static func bystander(v, g, first, frame, x, foot, height, flip=false):
	var sheet = g.atlas["plaza-life"]
	var rect = sheet[first+frame]
	var scale = height/float(sheet[first][3])
	var w = roundi(rect[2]*scale)
	var h = roundi(rect[3]*scale)
	var px = roundi(x-w*0.5)
	if px+w < -g.border or px > 640+g.border:
		return
	v.oval(x,foot,w*0.48,2,INK,0.29)
	v.image("plaza-life",rect,px,foot-h,w,h,flip,0.95)

static func plaza_news(v, g, pan, seam):
	var t = 0 if g.cfg.calm else g.motion
	var q = g.cfg.quality
	var sheet = g.atlas.broadcast
	var local = g.stage%2
	var reverse = local == 1
	# The arm and flag sweep across the cell. Anchor at the midpoint
	# between the spectator's shoes instead of the sprite's centre.
	var beat = int((t+local*33)/11.0)%10
	var phase = [0,0,1,2,3,3,2,1,1,0][beat] if q > 0 else 1
	var cut = sheet[local*4+phase]
	var xx = (490 if reverse else 150)-roundi(pan*0.72)
	var pivot = [[181,462,747,1030],[185,470,748,1023]][local][phase]
	var h = roundi(cut[3]*0.195)
	var w = roundi(cut[2]*0.195)
	var ox = roundi((pivot-cut[0])*0.195)
	if g.stage < 4:
		v.oval(xx,seam-2,13,2,INK,0.39)
		v.image("broadcast",cut,xx-ox,seam-h-3,w,h,false,0.96)
	if q < 1:
		return
	var wind = (t+257*local)%571
	var cx = (169 if reverse else 471)-roundi(pan*0.76)
	var report = 0 if wind < 152 or wind > 482 else 1
	if wind >= 256 and wind < 374:
		report = 2 if wind < 287 else 3
	cut = sheet[8+report]
	w = roundi(cut[2]*0.165)
	h = roundi(cut[3]*0.165)
	v.oval(cx,seam-2,26,2,INK,0.34)
	v.image("broadcast",cut,cx-roundi(w*0.5),seam-3-h,w,h,not reverse,0.98)
	if q < 2 or g.cfg.calm or g.film > 0:
		return
	# A drone enters once per broadcast, hovers and exits the same side.
	var window = (t+321*local)%1280
	if window < 351 or window > 737:
		return
	var offset = maxf(0,absf(window-544)-90)
	var dx = roundi(196-0.037*offset*offset+sin(t*0.02)*11)
	if reverse:
		dx = 640-dx
	var dy = roundi(100+sin(t*0.051)*5)
	var rotor = [0,1,3,1][int(t/3.0)%4]
	if window >= 523 and window < 529:
		rotor = 2
	cut = sheet[12+rotor]
	v.image("broadcast",cut,dx-18,dy-10,36,22,reverse,0.87)

static func crowd(v, g, pan, seam):
	var t = 0 if g.cfg.calm else g.motion
	var q = g.cfg.quality
	var inverse = g.stage%2 == 1
	var near = 564 if inverse else 76
	var far = 640-near
	plaza_news(v,g,pan,seam)
	# A courier travels farther behind the front row of spectators.
	if q >= 2 and not g.cfg.calm:
		var courier = (t*2+319*g.stage)%1460-204
		bystander(v,g,12,int(t/7.0)%4,(640-courier if inverse else courier)-pan*0.66,seam-8,34,inverse)
	var snap = (t+g.stage*83)%259
	var frame = 0
	if snap > 120:
		frame = 1 if snap < 150 else (2 if snap < 157 and not g.cfg.calm else 3)
	if snap > 215:
		frame = 0
	bystander(v,g,4,frame if q > 0 else 0,near-roundi(pan*0.8),seam+2,51,inverse)
	if snap == 151 and q > 1 and not g.cfg.calm:
		star(v,near-roundi(pan*0.8)+(-14 if inverse else 14),seam-38,8,5,0,W,0.72)
	var cheer = [0,1,2,2,1,0,3,3][int((t+33*g.stage)/16.0)%8] if q > 0 else 0
	if g.shake > 0 or g.s.phase == "round_end":
		cheer = 2
	bystander(v,g,8,cheer,far-roundi(pan*0.84),seam+1,48,not inverse)
	if q >= 1:
		for i in range(2 if q >= 2 else 1):
			var bird = (t+91*i+140*g.stage)%623
			var travel = maxi(0,bird-479)
			var foot = seam+6+i*7-mini(310,int(travel*travel/32.0))
			var x = (158+306*i)+travel*(2 if i == 1 else -2)-roundi(pan*0.94)
			var step = [0,1,1,0,3,0][int(bird/19.0)%6] if travel == 0 else [2,3][int(t/6.0)%2]
			bystander(v,g,0,step,x,foot,12+4*i,i == 0)

static func stage(v, g, pan, faded=false):
	if g.stage >= Tour.FIRST:
		Tour.paint(v,g,g.stage,pan,0,0,false)
		if faded:
			v.box(-g.border,-g.above,640+2*g.border,360+g.above+g.below,"#090c24",0.55)
		else:
			crowd(v,g,pan,268)
		return
	var scene = STAGES[g.stage]
	var t = 0 if g.cfg.calm else g.motion
	var pad = g.border
	# Far facade, paving and nearest spectators move at three different camera speeds.
	var cutoff = [650,674,683,644,675,615][g.stage] if g.stage < 6 else 660
	var seam = roundi(cutoff*360.0/887.0)
	var sky = seam+g.above
	var street = 360-seam+g.below
	var span = maxi(720+2*pad,roundi(1774.0*sky/cutoff))
	var ground = maxi(768+2*pad,roundi(1774.0*street/(887-cutoff)))
	var bg = 320-roundi(span*0.5)-roundi(pan*0.43)
	var fg = 320-roundi(ground*0.5)-roundi(pan)
	var crop = maxi(0,cutoff-roundi(sky*1774.0/span))
	v.image(scene,[0,crop,1774,cutoff-crop],bg,-g.above,span,sky,false,1.0)
	v.image(scene,[0,cutoff,1774,887-cutoff],fg,seam,ground,street,false,1.0)
	if g.cfg.quality > 0 and not g.cfg.calm:
		for i in range(6):
			var xx = int(t*0.7+i*23)%780-65-pan*0.14
			var y = 61+sin(t*0.028+i)*5+i%3*9
			var flap = 3*sin(t*0.3+i)
			v.edge(xx-4,y-flap,xx,y,1,"#252742",0.78)
			v.edge(xx,y,xx+4,y-flap,1,"#252742",0.78)
		for j in range(6 if g.stage < 2 else 0):
			var lx = bg + [32,55,201,360,533,672][j] if g.stage == 0 else bg + [25,86,190,490,580,660][j]
			lx = bg+(lx-bg)*span/720.0
			var ly = 152 if g.stage == 0 else 181
			v.oval(lx,ly,15,20,"#ffe38b",0.09+0.04*sin(j+t*0.055))
	if g.cfg.quality > 1 and not g.cfg.calm:
		for i in range(14):
			var px = int(t*0.48+i*113)%812-86-pan*0.7
			var py = int(t*0.6+i*66)%300
			py += sin(i+t*0.08)*4
			v.edge(px,py,px+2+2*sin(i+t*0.11),py+1,2,"#ffdd76" if g.stage == 0 else "#ffabec",0.86)
	if not faded:
		crowd(v,g,pan,seam)
	if faded:
		v.box(-pad,-g.above,640+2*pad,360+g.above+g.below,"#090c24",0.55)

# Spark ribbons share a palette. Every participant's signature is a
# separately painted four-cel sequence (last four slots are the first book).
const PALETTE = [0,1,2,3,3,1,0,0,1,3,2,2,0,0,2,2,1,3,0,2,2,1,3,2,0]

static func burst_name(id):
	var row = id-4 if id >= 4 else id+21
	return "ultimas"+str(int(row/4.0))

static func burst(v,g,id,phase,x,y,span,face,opacity):
	var row = id-4 if id >= 4 else id+21
	var sheet = burst_name(id)
	var cell = g.atlas[sheet][(row%4)*4+phase]
	var scale = span/float(maxi(cell[2],cell[3]))
	var w = maxi(1,roundi(scale*cell[2]))
	var h = maxi(1,roundi(scale*cell[3]))
	v.image(sheet,cell,roundi(x-w*0.5),roundi(y-h*0.5),w,h,face < 0,opacity)

static func regional_power(v,g,f,m,x,y,age):
	var ultimate = f.move == "super"
	var face = f.face
	var kit = g.db[f.id].kit
	var point = Body.socket(g,f,roundi(g.pan))
	var start = f.age/float(m.start)
	var cy = y-(m.top+m.bottom)*0.5
	if age <= 0:
		var scale = 27+start*29 if not ultimate else 48+start*49
		if f.armor > 0:
			burst(v,g,f.id,3,x,y-kit.height*0.48,kit.height*1.16,face,0.71)
		burst(v,g,f.id,0,point[0],point[1],scale,face,0.45+0.54*start)
		if ultimate and not g.cfg.calm and g.cfg.quality > 0:
			for j in range(4+g.cfg.quality*3):
				var a = j*2.399+start*1.7
				var rad = 18+(1.0-start)*(65+j*4)
				var px = point[0]+cos(a)*rad
				var py = point[1]+sin(a)*rad
				v.edge(px,py,px+cos(a)*15,py+sin(a)*15,1+j%3,kit.light,0.81)
		return
	if m.has("shot") or age > m.active+8:
		return
	var alpha = clampf(1.0-(age-m.active)*0.125,0.0,1.0)
	if B.counters(m):
		burst(v,g,f.id,3,x+face*6,y-kit.height*0.47,kit.height*1.17,face,alpha)
		return
	var reach = B.reach(f,m)
	var phase = 1
	if f.hit or age*3 >= m.active*2:
		phase = 2
	if age > m.active:
		phase = 3
	var span = clampf(46+reach*0.39,62,110) if not ultimate else clampf(73+reach*0.42,119,183)
	var end = x+face*reach
	var center = end-face*span*0.34
	if m.has("draw"):
		if f.landed:
			var rival = g.s.fighters[1-f.seat]
			center = lerpf(center,rival.x/4.0-64-g.pan,0.67)
		for j in [-1,1]:
			surge(v,point,center,cy+j*12,4.4,kit.accent,alpha)
	elif f.move == "s3":
		cy = y-98+minf(1.0,age/float(m.active))*(-29)
		center = x+face*(reach*0.58)
		span += 16
	elif m.get("both",false):
		burst(v,g,f.id,3,x-face*reach*0.54,cy,span*0.79,-face,alpha*0.61)
	if m.level == "low":
		cy = minf(cy,y-span*0.34)
	if ultimate:
		surge(v,point,center,cy,13.0,kit.accent,alpha*0.94)
		if not g.cfg.calm and g.cfg.quality > 0:
			burst(v,g,f.id,3,center-face*35,cy,span*1.16,face,alpha*0.59)
	else:
		surge(v,point,center,cy,6.0,kit.accent,alpha*0.76)
	burst(v,g,f.id,phase,center,cy,span,face,alpha)

static func energy(v, g, kind, x, y, diameter, alpha=1.0, shift=0):
	var slot = shift%4 if g.cfg.calm else (int(g.motion/3.0)+shift)%4
	var cell = g.atlas.sparks[PALETTE[kind]*4+slot]
	var wide = maxi(1,roundi(diameter))
	var high = roundi(wide*float(cell[3])/cell[2])
	v.image("sparks",cell,roundi(x-wide*0.5),roundi(y-high*0.5),wide,high,false,alpha)

# A narrow taper ties every flash to its caster. The only movable target is
# the leading edge of the aura, shown in the same coordinates as the hitbox.
static func surge(v, start, x, y, thick, color, alpha):
	var dx = x-start[0]
	var dy = y-start[1]
	var span = sqrt(dx*dx+dy*dy)
	if span < 4:
		return
	var nx = -dy*thick/span
	var ny = dx*thick/span
	var ax = start[0]+dx*0.68
	var ay = start[1]+dy*0.68
	v.poly([start[0],start[1],ax+nx,ay+ny,x,y,ax-nx,ay-ny],color,alpha)
	v.edge(start[0],start[1],x,y,maxf(1.0,thick*0.43),W,alpha*0.9)

static func finale(v, g, kind, x, y, width, phase, face, alpha=1.0):
	var cell = g.atlas.finales[kind*4+phase]
	var wide = roundi(width)
	var tall = roundi(width*cell[3]/float(cell[2]))
	v.image("finales",cell,roundi(x-wide*0.5),roundi(y-tall*0.5),wide,tall,face < 0,alpha)

static func technique(v, g, id, slot, x, y, span, face, alpha=1.0):
	if id >= 4:
		burst(v,g,id,[0,1,3,2,2][slot],x,y,span,face,alpha)
		return
	var sheet = "techniques" if slot < 4 else "finales"
	var cell = g.atlas[sheet][id*4+(slot if slot < 4 else 2)]
	var scale = span/float(maxi(cell[2],cell[3]))
	var w = maxi(1,roundi(scale*cell[2]))
	var h = maxi(1,roundi(scale*cell[3]))
	v.image(sheet,cell,roundi(x-w*0.5),roundi(y-h*0.5),w,h,face < 0,alpha)

static func special(v, g, f, m, x, y, age, slot):
	# Match the visual edge to the actual reach. Only the sound wave travels
	# independently. The reflection stances keep a steady, readable silhouette.
	var face = f.face
	var t = 0 if g.cfg.calm else g.motion
	var c = g.db[f.id].kit.light
	var cy = y-(m.top+m.bottom)*0.5
	if age <= 0:
		var charge = f.age/float(m.start)
		technique(v,g,f.id,slot,x+face*(25+charge*12),cy,19+charge*24,face,0.25+0.68*charge)
		return
	if age > m.active+5 or m.tag == "orb":
		return
	var u = minf(1.0,age/float(m.active))
	var alpha = minf(1.0,(m.active+5-age)*0.2)
	var wave = sin(u*PI)
	if slot == 3:
		# The four anti-airs rise vertically along a short arc.
		var height = m.top-m.bottom
		var end_y = y-m.top+30
		var cx = x+face*(m.reach-4 if f.id < 2 else m.reach-21-8*wave)
		v.edge(x+face*10,y-m.bottom,cx,end_y,9,c,alpha*0.4)
		v.edge(x+face*10,y-m.bottom,cx,end_y,2,W,alpha*0.92)
		var span = 47+wave*12 if f.id < 2 else 65+wave*26
		technique(v,g,f.id,slot,cx,end_y+height*0.34*(1.0-u),span,face,alpha)
		energy(v,g,f.id,cx,end_y-8,32+wave*16,alpha*0.64)
	elif slot == 2 and f.id != 1:
		# Bucaram's mirror, Correa's prism and Moreno's shield.
		var cx = x+face*39
		v.ring(cx,cy,33+6*wave,2,c,alpha*0.87)
		technique(v,g,f.id,slot,cx,cy,72+8*wave,face,alpha)
	elif m.tag == "pull":
		var length = m.reach
		var cx = x+face*length
		v.edge(x,cy,cx,cy,6,c,0.47*alpha)
		for i in range(3):
			var distance = length-31-i*57
			var wobble = sin(i*2.09+t*0.24)
			technique(v,g,f.id,slot,x+face*distance,cy+wobble*3,67,face,alpha)
		energy(v,g,f.id,cx,cy,42,alpha*0.88,1)
	elif m.tag == "spin":
		for d in [-1,1]:
			technique(v,g,f.id,slot,x+d*(m.reach-39),cy,84+6*wave,d,alpha)
		v.ring(x,cy,27+wave*14,2,c,alpha)
	elif m.tag == "turbo":
		technique(v,g,f.id,slot,x-face*(46+8*wave),cy,85+20*wave,face,alpha)
		energy(v,g,f.id,x+face*(m.reach-15),cy,58,alpha,2)
	else:
		var span = 58+23*wave
		var cx = x+face*(m.reach-span*0.4)
		var arc = 0.0
		if m.tag == "dance":
			arc = 11*cos(PI*u)
		elif m.tag == "slide":
			arc = -6*wave
		elif m.tag == "vault":
			arc = -20*wave
		elif m.tag == "saw":
			cx = x+face*(m.reach-11)
			span = 47+sin(t*1.1)*4
			energy(v,g,f.id,cx,cy,span*1.6,alpha*0.72)
		if m.tag in ["rush","slide","dance"] and g.cfg.quality > 0 and not g.cfg.calm:
			for i in range(3):
				var sy = cy+arc+(i-1)*11
				var dist = 20+(i*17+age*6)%56
				v.edge(cx-face*dist,sy,cx-face*(dist+31),sy,2,c,0.74*alpha)
		technique(v,g,f.id,slot,cx,cy+arc,span,face,alpha)

static func contact_flash(v, g, fx, x, y, u):
	var row = 3
	if fx.kind == "hit":
		row = 0
	elif fx.kind == "block":
		row = 1
	elif fx.kind in ["parry","tech"]:
		row = 2
	var calm = g.cfg.calm
	if calm and row == 3:
		return
	var phase = 0 if calm else (0 if fx.age < 2 else (1 if fx.age < 6 else (2 if fx.age < 11 else 3)))
	var rect = g.atlas.impact[4*row+phase]
	var scale = (33.0/maxi(rect[2],rect[3])) if calm else fx.span/310.0
	var w = maxi(1,roundi(rect[2]*scale))
	var h = maxi(1,roundi(rect[3]*scale))
	var opacity = 0.8*(1-u) if calm else minf(1.0,(1-u)*2.6)
	var flip = fx.face < 0 if row != 1 else fx.face > 0
	var top = roundi(y-h*0.5)
	if row == 3:
		top = BASELINE+1-h
		opacity *= 0.74
	v.image("impact",rect,roundi(x-w*0.5),top,w,h,flip,opacity)

static func effect(v, g, fx, pan, quality):
	var u = fx.age/float(fx.life)
	var x = fx.x/4.0-64-pan
	var y = BASELINE-fx.y/4.0
	var color = fx.col
	if g.cfg.calm:
		if fx.kind == "discharge":
			finale(v,g,2,x,y,145,2 if u < 0.47 else 3,1,(1.0-u)*0.78)
		else:
			contact_flash(v,g,fx,x,y,u)
		return
	if fx.kind == "discharge":
		energy(v,g,2,x,y,99+90*u,(1.0-u)*0.85)
		finale(v,g,2,x,y,180+104*u,2 if u < 0.47 else 3,1,1.0-u*u)
		v.ring(x,y,27+72*u,4,SKY,1.0-u)
		for j in range(3+quality):
			var theta = j*2.399+0.15*u
			var last_x = x
			var last_y = y
			for seg in range(1,6):
				var d = seg*(14+u*6)
				var sx = x+cos(theta)*d+sin(seg*11+j+fx.age*0.4)*8
				var sy = y+sin(theta)*d+cos(seg*7+j)*8
				v.edge(last_x,last_y,sx,sy,4,"#883bfa",(1.0-u)*0.94)
				v.edge(last_x,last_y,sx,sy,1.5,W,1-u)
				last_x = sx
				last_y = sy
	else:
		contact_flash(v,g,fx,x,y,u)
		if fx.kind in ["land","jump","dash"]:
			return
	for j in range(3+quality*4):
		var a = j*2.399+fx.x*0.3
		var dx = cos(a)*(8+u*(29+j*2))
		var dy = sin(a)*(9+u*(26+j))
		v.edge(x+dx,y+dy+u*u*16,x+dx*1.36,y+dy*1.4+u*u*16,1+j%3,color,1.0-u)

# Draw a segmented ellipse from the same phase as the fighter. The gap
# makes rotation legible, even for an untextured shield or a reflected shot.
static func arc(v,cx,cy,rx,ry,angle,sweep,width,tint,opacity):
	var px = cx+rx*cos(angle)
	var py = cy+ry*sin(angle)
	for i in range(1,9):
		var a = angle+sweep*i/8.0
		var nx = cx+rx*cos(a)
		var ny = cy+ry*sin(a)
		v.edge(px,py,nx,ny,width,tint,opacity*(0.22+0.097*i))
		px = nx
		py = ny
	diamond(v,px,py,width+0.8,tint,opacity)

# The wind-up converges on the moving hand or wheel. On release the
# accent follows the real move, not a second independent animation timer.
static func signature(v,g,f,m,x,y,point):
	if g.cfg.calm or g.cfg.quality == 0 or f.move not in B.KEYS:
		return
	var age = f.age-m.start
	var ultimate = f.move == "super"
	var kit = g.db[f.id].kit
	var light = kit.light
	var ink = kit.accent
	var face = f.face
	var theme = PALETTE[f.id]
	var turn = f.age*face*(0.18+theme*0.038)
	if age <= 0:
		var u = f.age/float(m.start)
		var radius = (13 if ultimate else 8)+(1.0-u)*(54 if ultimate else 28)
		var opacity = minf(1.0,2.4*u)
		for j in range(3 if ultimate else 2):
			var a = turn+j*(2.094 if ultimate else PI)
			arc(v,point[0],point[1],radius,radius*(0.57+theme*0.13),a,face*1.32,2 if ultimate else 1,light if j%2 == 0 else ink,opacity)
		if ultimate:
			var ground = 37+44*u
			v.oval(x,y-2,ground,6,ink,u*0.32)
			for j in range(2):
				arc(v,x,y-2,ground,ground*0.13,j*PI-turn,face*2.52,2,light,opacity*0.86)
		return
	if m.has("shot") or age > m.active+6:
		return
	var fade = minf(1.0,(m.active+7-age)/7.0)
	var progress = minf(1.0,age/float(m.active))
	var reach = B.reach(f,m)
	var mid = y-(m.top+m.bottom)*0.5
	if B.counters(m):
		# Two leaves seal around the guard, then peel away in recovery.
		for j in range(2):
			arc(v,x+face*29,mid,25+8*sin(progress*PI),45,turn+j*PI,face*2.32,2,light,fade)
	elif f.move == "s3":
		for j in range(2):
			arc(v,x+face*7,y-m.bottom,face*maxf(28,reach-9-j*8),m.top-m.bottom,-0.1-progress*1.05,-0.77,2,light if j == 0 else ink,fade)
	elif ultimate:
		var extent = maxf(35,reach)
		for j in range(3):
			var u = (age*6+j*29)%87/87.0
			var px = x+face*(23+(extent-23)*u)
			var radius = (16+u*35)*fade
			if theme == 0:
				# Acoustic waves spread from the release point.
				arc(v,px,mid,face*radius*0.37,radius,-1.37,2.74,2,light,fade*(1-u*0.5))
			elif theme == 1:
				# Sparks scatter tangentially off the cutting edge.
				var a = turn+2.094*j
				var end = x+face*extent*0.78
				var xx = end+cos(a)*radius
				var yy = mid+sin(a)*radius
				v.edge(xx,yy,xx-sin(a)*29,yy+cos(a)*29,2,light,fade)
				v.edge(xx,yy,xx-sin(a)*10,yy+cos(a)*10,1,W,fade)
			elif theme == 2:
				# Counterrotating psychic orbits spiral toward the target.
				arc(v,px,mid,12+radius*0.37,radius,turn+j*2.09,face*3.55,2,light,fade)
			else:
				# Short thrust plumes vent behind the powered chassis.
				var back = x-face*29
				var cy = y-16-j*11
				var jet = 27+u*51
				v.poly([back,cy-6,back-face*jet,cy+5,back,cy+6],ink,fade*0.86)
				v.edge(back,cy,back-face*jet*0.71,cy+2,3,light,fade)
	else:
		# Stagger the two trails along the low or standing strike.
		for j in range(2):
			var t = clampf(progress*1.6-0.26*j,0.0,1.0)
			var tip = x+face*reach*(0.48+0.52*t)
			var cy = mid+(1-j*2)*(7+13*sin(t*PI))
			v.edge(tip-face*reach*0.27,cy+4,tip,cy,2,light,fade*(1-t*0.57))
			diamond(v,tip,cy,2.5,light,fade)

static func power(v, g, f, m, x, y, kit):
	var face = f.face
	var hand = x+face*49
	var mid = y-69
	var age = f.age-m.start
	var t = 0 if g.cfg.calm else g.motion
	var c = kit.light
	var k = kit.accent
	if f.id >= 4 and f.move in B.KEYS:
		regional_power(v,g,f,m,x,y,age)
		return
	if f.move in ["s0","s1","s2","s3"]:
		special(v,g,f,m,x,y,age,{"s0":0,"s1":1,"s2":2,"s3":3}[f.move])
		return
	if age <= 0:
		if m.power >= 4 and m.level != "throw":
			var r = 5+int(15*f.age/float(m.start))
			var cast = Body.socket(g,f,roundi(f.x/4.0)-64-x)
			hand = cast[0]
			mid = cast[1]
			energy(v,g,f.id,hand,mid,2.3*r,0.88)
			if f.move == "super":
				if f.id != 3:
					var buildup = f.age/float(m.start)
					finale(v,g,f.id,hand+face*(3+buildup*16),mid,45+buildup*44,0 if buildup < 0.62 else 1,face,0.45+0.53*buildup)
				for i in range(0 if g.cfg.calm else 10):
					var a = i*0.628+t*0.09
					var rad = 26+(i*31+t*4)%68
					v.edge(hand+cos(a)*rad,mid+sin(a)*rad,hand+cos(a)*(rad-8),mid+sin(a)*(rad-8),2,c)
		return
	if age > m.active+5:
		return
	var u = minf(1.0,age/float(m.active))
	var alpha = clampf((m.active+5-age)*0.2,0.0,1.0)
	if m.tag == "wave":
		var end_x = x+face*m.reach
		var start = Body.socket(g,f,roundi(f.x/4.0)-64-x)
		hand = start[0]
		var mouth = start[1]
		if absf(end_x-hand) < 18:
			hand = end_x-face*18
		var r = 26+sin(t)*4
		# Distinct moving contours keep the hand and the end of the blast legible.
		for layer in range(3):
			var upper = []
			var lower = []
			for section in range(13):
				var w = section/12.0
				var dist = hand+(end_x-hand)*w
				var rad = r*(0.57+1.03*w)*(1.0-0.29*layer)
				var wobble = (2+3*w)*sin((section+layer)*2.11-t*0.64)
				var axis = lerpf(mouth,mid,minf(1.0,w*2))
				upper.append(roundi(dist))
				upper.append(roundi(axis-rad+wobble))
				lower.append(roundi(dist))
				lower.append(roundi(axis+rad+wobble))
			for j in range(lower.size()-2,-1,-2):
				upper.append(lower[j])
				upper.append(lower[j+1])
			v.poly(upper,[RED,GOLD,W][layer],alpha*(0.47 if g.cfg.calm else 0.9))
		energy(v,g,0,hand,mouth,64,alpha)
		energy(v,g,0,end_x,mid,100,alpha,2)
		var fronts = 2 if g.cfg.quality < 2 or g.cfg.calm else 3
		for j in range(fronts):
			var shift = 55+130*j if g.cfg.calm else (age*9+j*106)%298
			var pulse = 2 if j == 0 else (3 if j == 1 else 1)
			var along = (64+shift)/363.0
			var axis = lerpf(mouth,mid,minf(1.0,along*2))
			finale(v,g,0,lerpf(hand,end_x,along),axis+sin(j*2.19+t*0.2)*4,139+j*8,pulse,face,alpha*(0.92 if j == 0 else 0.75))
		for i in range(0 if g.cfg.calm else 4+g.cfg.quality):
			var along = ((t*17+i*61)%335)/363.0
			var px = lerpf(hand,end_x,along)
			var py = lerpf(mouth,mid,minf(1.0,along*2))+sin(t*0.16+i*1.6)*(r+11)
			v.edge(px,py,px+face*25,py-3,3,W,alpha)
			v.edge(px-face*9,py+7,px+face*19,py+5,1,GOLD,alpha)
	elif m.tag == "storm":
		var tip = x+face*119
		v.edge(x+face*15,mid+6,tip,mid-4,21,k,0.62*alpha)
		v.edge(x+face*15,mid+6,tip,mid-4,11,INK,alpha)
		v.edge(x+face*15,mid+6,tip,mid-4,4,c,alpha)
		for i in range(9):
			var tx = x+face*(23+((i*12+t*5)%96))
			for d in [-1,1]:
				var ty = mid+6-(tx-x)*face*0.11+d*7
				v.poly([tx,ty,tx+face*7,ty+d*11,tx+face*9,ty],c,alpha)
		var spin = (2 if u < 0.62 else 3) if g.cfg.calm else [1,2,3,2][int(t/2.0)%4]
		finale(v,g,1,x+face*93,mid+3,99+sin(t*0.4)*8,spin,face,alpha)
		if g.cfg.quality > 0 and not g.cfg.calm:
			for i in range(2):
				var theta = i*PI+t*0.29
				var dx = face*(94+cos(theta)*42)
				finale(v,g,1,x+dx,mid+sin(theta)*45,34,i,face,alpha)
	elif m.tag == "mind":
		if g.s.fighters[1-f.seat].hold > 0:
			return
		var origin = Body.socket(g,f,roundi(g.pan))
		hand = origin[0]
		mid = origin[1]
		for i in range(5):
			var dist = int(u*50+i*0.2*m.reach)%m.reach
			var cx = hand+face*dist
			v.oval(cx,mid,8+i*2,15+i*6,k,0.34*alpha)
			v.ring(cx,mid,10+i*6,2,c,alpha)
		v.edge(hand,mid,x+face*m.reach,mid,11,k,alpha*0.54)
		v.edge(hand,mid,x+face*m.reach,mid,3,W,alpha)
	elif m.tag == "platform":
		for d in [-1,1]:
			var tx = x+face*m.reach
			var ty = y-67+d*(54+sin(t*0.44)*7)
			var near = y-48+d*36
			v.edge(x+face*45,near,tx,ty,15,"#235fff",alpha*0.47)
			v.edge(x+face*45,near,tx,ty,8,SKY,alpha)
			v.edge(x+face*45,near,tx,ty,3,W,alpha)
			energy(v,g,3,tx,ty,36,alpha)
			energy(v,g,3,x+face*58,near,26,alpha)
		v.edge(x+face*50,y-48,x+face*157,y-67,12,SKY,alpha*0.55)
		energy(v,g,3,x+face*148,y-65,83,0.9*alpha)
	elif m.tag in ["spin_low","piston"]:
		var at_x = x+face*(m.reach-16)
		var at_y = y-(m.top+m.bottom)*0.5
		technique(v,g,3,1 if m.tag == "spin_low" else 3,at_x,at_y,44,face,alpha)
	elif m.level != "throw" and m.tag != "taunt" and m.tag != "orb":
		var sy = y-(m.top+m.bottom)*0.5
		var sx = x+face*m.reach
		v.poly([sx-face*37,sy-7,sx+face*4,sy,sx-face*32,sy+4],c,alpha*0.88)

# The front edge lands on the same x as the strike or the guard. All four
# energy textures keep their native aspect ratio including mirrored play.
static func trail(v, g, id, kind, tip, mid, span, face, opacity):
	var cut = g.atlas.strokes[PALETTE[id]*4+kind]
	var scale = span/float(cut[3] if kind == 2 else cut[2])
	var w = maxi(1,roundi(cut[2]*scale))
	var h = maxi(1,roundi(cut[3]*scale))
	var left = roundi(tip)-w if face > 0 else roundi(tip)
	var top = roundi(mid-h*0.5)
	v.image("strokes",cut,left,top,w,h,face < 0,opacity)

static func grapple_art(v,g,id,step,x,y,width,face,opacity=1.0):
	if id >= 4:
		burst(v,g,id,step,x,y,width,face,opacity)
		return
	var tile = g.atlas.grapples[id*4+step]
	var w = maxi(1,roundi(width))
	var h = maxi(1,roundi(w*tile[3]/float(tile[2])))
	v.image("grapples",tile,roundi(x-w*0.5),roundi(y-h*0.5),w,h,face < 0,opacity)

# Opening the lasso is a threat. Only a successful contact can close it.
# On escape, break_throw clears the move before any capture is drawn.
static func grapple(v,g,f,pan):
	var m = B.move_data(g.db,f)
	var age = f.age
	var recovery = age-m.start-m.active
	var x = roundi(f.x/4.0)-64-pan
	var y = BASELINE-55
	var face = f.face
	var step = 0 if age <= 2 else 1
	var width = 27+5*age
	var alpha = 1.0
	var at = x+face*(m.reach-mini(28,roundi(width*0.38)))
	if f.landed:
		if recovery > 10:
			return
		var target = g.s.fighters[1-f.seat]
		at = roundi(target.x/4.0)-64-pan
		y = BASELINE-49-roundi(target.y/4.0)-Body.throw_height(g,target)
		step = 2 if recovery <= 0 else 3
		width = 72 if recovery <= 0 else 81+recovery
		if not Body.duel(g):
			width = roundi(width*0.78)
			alpha = 0.74
		if recovery > 4:
			alpha *= (11-recovery)/7.0
	elif recovery > 0:
		if recovery > 5:
			return
		step = 0
		width = 51-5*recovery
		alpha = (6-recovery)/6.0
		at = x+face*(m.reach-recovery*4)
	if g.cfg.calm:
		width = 42
		if f.landed:
			step = 2
	elif step == 1:
		width = 57+3*mini(age-3,3)
		at = x+face*(m.reach-width*0.42)
	var edge = Body.socket(g,f,pan)
	if f.landed and not Body.duel(g) and recovery > 2:
		edge = [x+face*9,BASELINE-137]
	if recovery < 7:
		surge(v,edge,at-face*width*0.35,y,5,g.db[f.id].kit.accent,alpha*0.69)
	grapple_art(v,g,f.id,step,at,y,width,face,alpha)

static func attack_trail(v,g,f,pan):
	if f.mode != "active" or not Body.IMPACT.has(f.move):
		return
	var length = B.reach(f,B.move_data(g.db,f))
	var x = roundi(f.x/4.0)-64-pan+f.face*length
	var y = BASELINE-roundi(f.y/4.0)-Body.contact_height(g,f)
	var kick = f.move in ["lk","mk","hk","ck","ak"]
	trail(v,g,f.id,1 if kick else 0,x,y,length,f.face,0.72)

static func draw_pressure(v, g, f, pan):
	var kit = g.db[f.id].kit
	var x = roundi(f.x/4.0)-64-pan
	var y = BASELINE-roundi(f.y/4.0)
	var face = f.face
	var t = 0 if g.cfg.calm else g.motion
	var low = f.mode == "crouch" or f.move in ["cp","ck"] or (f.mode == "blockstun" and (f.pad.held & 8) != 0)
	var h = roundi((B.hurt(g.db,f)[0][3]-f.y)/4.0)
	var mid = y-roundi(h*0.5)
	var lead = Body.socket(g,f,pan)
	var foot = Body.socket(g,f,pan,true)
	var direction = f.face
	var color = kit.light
	var glow = kit.accent
	if f.mode == "ko":
		return [x,y]
	var guard = f.mode in ["guard","blockstun"] or low and (f.pad.held & 128) != 0
	var at = x+face*kit.wide
	if f.id >= 4 and f.buff > 0:
		burst(v,g,f.id,3,x,y-58,kit.height*1.14,face,0.37)
	if guard:
		surge(v,lead,at,mid,6,SKY,0.48)
		if not g.cfg.calm:
			trail(v,g,f.id,2,at+face*5,mid,h+6,face,0.29)
	if f.mode == "dash":
		trail(v,g,f.id,3,x+kit.wide*f.dash_x,mid,71+mini(f.dash,10)*2,f.dash_x,0.91)
	if f.move != "":
		var m = B.move_data(g.db,f)
		signature(v,g,f,m,x,y,lead)
		if f.mode in ["startup","active"] and m.level != "throw" and m.power >= 4 and f.move != "super":
			var strength = 1.0 if f.mode == "active" else f.age/float(m.start)
			energy(v,g,f.id,lead[0],lead[1],15+strength*16,0.42+0.29*strength)
		if m.tag == "taunt":
			for j in range(3):
				var theta = t*0.19+j*TAU/3.0
				energy(v,g,f.id,lead[0]+cos(theta)*32,lead[1]+sin(theta)*32,18,0.96,j)
		if m.level != "throw" and not Body.IMPACT.has(f.move) and (Body.duel(g) or not charging(f,m)):
			power(v,g,f,m,x,y,kit)
	if f.id == 3 and f.mode in ["walk","dash","jump"]:
		var nozzle = x-direction*43
		for j in range(2):
			var length = 18+sin(t*1.1+j)*6
			v.poly([nozzle,y-29+j*10,nozzle-direction*length,y-25+j*10,nozzle,y-21+j*10],SKY)
	if f.id == 3 and (f.buff > 0 or f.move == "super" and f.age > 4):
		var deployment = 0 if f.age < 12 else 1
		if f.buff > 0:
			deployment = (2 if f.buff > 350 else 3) if g.cfg.calm else 2+int(t/4.0)%2
		var span = [77,98,153,147][deployment]
		if f.buff > 0 and f.mode != "active":
			span = roundi(span*0.76)
		surge(v,foot,x,mid,7,SKY,0.51)
		finale(v,g,3,x,mid,span,deployment,face,0.91)
	if f.hold > 0:
		# Two bright strands come off the palm, ending below the eyes. The
		# actual psychic vortex is farther back in the plaza than the figures.
		var other = g.s.fighters[1-f.seat]
		var point = Body.socket(g,other,pan)
		var focus = x+f.face*(kit.wide+25)
		var z = clampi(y-39,180,203)
		var segments = 5 if g.cfg.calm else 8+g.cfg.quality*2
		for side in [-1,1]:
			var px = point[0]
			var py = point[1]
			for j in range(1,segments+1):
				var u = j/float(segments)
				var wx = lerpf(point[0],focus,u)
				var wave = sin(u*PI)*sin(u*TAU+t*0.21)
				var wy = lerpf(point[1],z,u)+side*wave*14
				v.edge(px,py,wx,wy,5,"#972bde" if side < 0 else "#2c69d4",0.69)
				v.edge(px,py,wx,wy,1.7,W if side < 0 else SKY,0.91)
				px = wx
				py = wy
		energy(v,g,2,point[0],point[1],40,0.95)
		energy(v,g,2,focus,z,41,0.92)
	return [x,y]

static func label_position(x, y, g, points, previous):
	# The marker follows the current target. Prefer a tiny horizontal nudge
	# before changing height, especially around the thumb on the control side.
	for dy in [0,-33,-58,-83,-111,29,60]:
		var yy = y+dy
		if yy < 157 or yy > 318:
			continue
		for dx in [0,-10,10,-20,20,-34,34]:
			var xx = x+dx
			if xx < 18-g.margin or xx > 622+g.margin:
				continue
			if previous.size() > 0 and absf(xx-previous[0]) < 36 and absf(yy-previous[1]) < 19:
				continue
			var safe = true
			for pt in points:
				var mx = maxi(0,absi(xx-pt[0])-18)
				var my = maxi(0,absi(yy-pt[1])-11)
				var r = pt[2]+3
				if mx*mx+my*my < r*r:
					safe = false
					break
			if safe:
				return [xx,yy]
	return [x,y]

static func player_tag(g,seat):
	if g.mode == "exhibition":
		return "CPU "+str(seat+1)
	return Words.lookup(g.cfg.language,"J1" if seat == 0 else ("J2" if g.mode in ["local","online"] else "CPU"))

static func indicators(v, g, positions, pan):
	var points = T.layout(g.cfg.pad,g.margin) if g.cfg.pad.touch and g.screen == "fight" else []
	var previous = []
	for f in g.s.fighters:
		if f.mode == "ko":
			continue
		var center = positions[f.seat]
		var x = center[0]
		var label_y = maxi(147,center[1]+14)
		var other = positions[1-f.seat]
		var dx = x-other[0]
		if absi(dx) < 38 and absi(center[1]-other[1]) < 23:
			var side = -1 if dx < 0 or dx == 0 and f.seat == 0 else 1
			x += side*int((39-absi(dx))/2.0)
		x = clampi(x,19-g.margin,621+g.margin)
		if g.mode == "training" and g.lab.open and label_y > 280:
			label_y = 266
		previous = label_position(x,label_y,g,points,previous)
		x = previous[0]
		label_y = previous[1]
		var mark = player_tag(g,f.seat)
		var color = GOLD if f.seat == 0 else SKY
		if g.boxes:
			boxes(v,g,f,pan)
		if not (g.mode == "training" and g.lab.open and label_y > 280):
			slant(v,x-15,label_y-8,28,14,4,INK,0.96)
			v.label(mark,x,label_y-1,11,color,0,26,1)
			var lip = -1 if label_y > center[1] else 1
			v.poly([x-4,label_y+lip*7,x+4,label_y+lip*7,x,label_y+lip*11],color)

static func boxes(v,g,f,pan):
	for box in B.hurt(g.db,f):
		debug_box(v,box,pan,SKY)
	var strike_box = B.strike(g.db,f,true)
	if strike_box.size() != 0:
		debug_box(v,strike_box,pan,RED)

static func debug_box(v, rect, pan, col):
	var x = rect[0]/4.0-64-pan
	var y = 282-rect[3]/4.0
	var width = (rect[2]-rect[0])/4.0
	var h = (rect[3]-rect[1])/4.0
	v.box(x,y,width,h,col,0.24)
	v.box(x,y,width,1,col)
	v.box(x,y+h,width,1,col)
	v.box(x,y,1,h,col)
	v.box(x+width,y,1,h,col)

# The frame, text and ornaments share one centre. Mirroring the left
# half avoids a stray white export edge on the lightning ribbon.
static func announcement(v,g,title,index,age):
	var rect = g.atlas.ribbons[index]
	var pulse = 0
	if not g.cfg.calm and age < 12:
		pulse = [-9,-5,0,4,8,7,6,5,4,3,2,1][maxi(age,0)]
	var half = [90,96,90,96][index]+pulse
	var height = roundi(half*[0.42,0.42,0.44,0.42][index])
	var y = 109
	for i in range(2):
		v.image("ribbons",rect,320+(i-1)*half,y-roundi(height/2.0),half,height,i == 1)
	var tint = [GOLD,W,W,SKY][index]
	v.label(title,320,y-1,19 if index != 2 else 22,tint,0,roundi(half*1.13),1)

static func hud(v, g):
	var s = g.s
	for f in s.fighters:
		var i = f.seat
		var kit = g.db[Body.index(g,f)].kit
		var d = 1-2*i
		var origin = 0 if i == 0 else 640
		var left = 9 if i == 0 else 354
		var edge = origin+d*74
		var col = GOLD if i == 0 else SKY
		slant(v,left,7,277,49,-7*d,INK,0.96)
		var pic_x = 9 if i == 0 else 573
		# The two editorial faces stay still at either end of the nameplates.
		v.box(pic_x-3,4,64,64,INK)
		v.box(pic_x-1,6,60,60,col)
		v.box(pic_x,7,58,58,kit.accent)
		portrait(v,g,kit.id,pic_x,7,58,i == 1)
		v.label(kit.name,edge,19,15,W,-d,135,1)
		if not g.presidents and f.id >= Body.STARS.size():
			slant(v,edge if i == 0 else edge-131,53,131,14,4,INK,0.95)
			v.label("Poderes de "+g.db[f.id].kit.short,edge+6*d,60,10,g.db[f.id].kit.light,-d,120,1)
		var tag = player_tag(g,i)
		if g.live and i == g.seat:
			tag = "TÚ "+tag
		v.label(tag,origin+273*d,19,11,col,d,35,1)
		var hp = f.hp/1000.0
		var meter = f.meter/100.0
		var start = 74 if i == 0 else 367
		var length = 199
		v.box(start,29,length,13,"#9e3345")
		v.box(start+(length*(1-hp) if i == 0 else 0),29,length*hp,13,col if hp > 0.27 else RED)
		v.box(start,29,length,3,W,0.39)
		for j in range(1,10):
			v.box(start+roundi(j*19.9),29,1,13,INK,0.3)
		v.box(start,45,length,6,"#323755")
		v.box(start+(length*(1-meter) if i == 0 else 0),45,length*meter,6,W if meter >= 1 and g.motion%20 < 10 and not g.cfg.calm else kit.accent)
		for j in range(2):
			diamond(v,origin+(217+j*12)*d,19,4,col if s.points[i] > j else "#717897")
		if f.meter >= 100 and g.mode not in ["tutorial","drill"]:
			slant(v,pic_x-1,65,60,14,4,INK)
			v.label("MAX",pic_x+29,72,11,GOLD,0,48,1)
		if f.combo > 1 and f.stun > 0 and g.mode not in ["tutorial","drill"] and not (g.mode == "training" and g.lab.open):
			var cx = 640-origin-d*170
			slant(v,cx-34,54,66,22,4,INK,0.91)
			v.label(str(f.combo)+" HIT",cx,65,16,GOLD,0,61,1)
		if f.counter > 0 and g.mode not in ["tutorial","drill"]:
			var cx = origin+d*101
			slant(v,cx-30,56,57,17,4,INK,0.94)
			v.label("CONTRA",cx,64,11,SKY,0,55,1)
	v.poly([281,6,359,6,350,49,320,62,290,49],INK)
	v.poly([286,10,354,10,346,45,320,56,294,45],"#343359")
	var secs = int((s.clock+59)/60.0)
	v.label("--" if s.practice else str(secs),320,29,31,RED if secs <= 10 else W,0,57,2)
	if g.live and (g.room.net.stalled or s.phase == "done"):
		slant(v,216,90,203,22,6,INK,0.97)
		v.label(Words.lookup(g.cfg.language,"Confirmando resultado" if s.phase == "done" else "Esperando conexión…"),320,101,13,GOLD,0,191,1)
	if s.phase == "fight" and g.screen != "replay" and not g.cfg.pad.touch and g.mode not in ["tutorial","drill","training","exhibition"]:
		v.label(NAMES[g.stage]+"   /   R"+str(s.round),320,339,12,W,0,270,2)

# A ring of light behind the last contact separates the two silhouettes.
# It grows on the 60 Hz clock while the final pose and sparks slow down.
static func knockout_light(v,g,pan):
	if not B.knockout(g.s) or g.cfg.calm:
		return
	var age = B.OUTRO-g.s.pause_ticks
	if age >= 64:
		return
	var down = g.s.fighters[0 if g.s.winner == 1 else 1]
	var x = down.x/4.0-64-pan
	var y = 199-down.y/4.0
	var u = age/64.0
	var a = minf(1.0,(1.0-u)*2.0)
	var light = g.db[g.s.fighters[maxi(0,g.s.winner)].id].kit.light
	v.box(-g.border,-g.above,640+2*g.border,360+g.above+g.below,INK,a*0.48)
	energy(v,g,0,x,y,231+137*u,a*0.67)
	if g.cfg.quality > 0:
		for j in range(10+6*g.cfg.quality):
			var theta = 2.399*j
			var r = 72+((j*41)%80)+u*(74+(j%5)*16)
			var dx = cos(theta)
			var dy = sin(theta)
			var length = r+45+13*(j%7)
			v.edge(x+dx*r,y+dy*r,x+dx*length,y+dy*length,1+j%4,light if j%3 else GOLD,0.65*a)
	v.ring(x,y,42+u*(366-118*u),4*(1.0-u)+1,light,0.8*a)
	v.ring(x,y,49+u*(410-121*u),1,W,0.6*a)

# The dissipating aura is drawn behind the fighters. Its colour and sprite
# follow the released technique. It never extends reach or creates a hit.
static func afterglow(v,g,fx,pan):
	if fx.age < fx.delay:
		return
	var kit = g.db[fx.actor].kit
	var x = fx.x/4.0-64-pan
	var y = BASELINE-fx.y/4.0
	var u = (fx.age-fx.delay)/float(fx.life-fx.delay)
	var ultimate = fx.slot == 4
	var opacity = (1-u)*(0.65 if ultimate else 0.44)
	var width = fx.span*(1.38 if ultimate else 0.9)
	if g.cfg.calm:
		technique(v,g,fx.actor,fx.slot,x,y,width,fx.face,opacity*0.56)
		return
	width *= 0.93+u*0.52
	if ultimate:
		var phase = 2 if u < 0.27 else 3
		if fx.actor < 4:
			finale(v,g,fx.actor,x,y,width,phase,fx.face,opacity)
		else:
			burst(v,g,fx.actor,phase,x,y,width,fx.face,opacity)
		v.ring(x,y,25+88*u,2,kit.light,opacity*0.72)
	else:
		technique(v,g,fx.actor,fx.slot,x,y,width,fx.face,opacity)
	for j in range((3 if ultimate else 1)+g.cfg.quality*(4 if ultimate else 2)):
		var angle = j*2.399+fx.slot+u*0.56
		var radius = (0.14+0.08*(j%5)+0.22*u)*width
		var px = x+cos(angle)*radius
		var py = y+sin(angle)*radius*0.66-u*u*48
		var size = 1+(fx.actor+j)%3
		diamond(v,px,py,size,kit.light if j%3 else W,minf(1.0,opacity*1.76))

static func round_banner(v,g):
	var s = g.s
	if s.phase == "intro" or s.phase == "round_end":
		var top = "RONDA "+str(s.round) if s.phase == "intro" else ("K.O." if B.knockout(s) else "TIEMPO")
		if s.phase == "round_end" and s.winner == -1:
			top = "EMPATE"
		if s.phase == "intro" and s.pause_ticks < 27:
			top = "¡ACCIÓN!"
		var index = 2
		var age = B.OUTRO-s.pause_ticks
		var win_start = 44 if B.knockout(s) and not g.cfg.calm else 65
		if B.knockout(s) and not g.cfg.calm:
			age -= 19
			if age < 0:
				return
		if s.phase == "intro":
			index = 0 if s.pause_ticks >= 27 else 1
			age = (90 if s.round == 1 else 80)-s.pause_ticks if index == 0 else 26-s.pause_ticks
		elif s.winner >= 0 and s.pause_ticks <= win_start:
			index = 3
			age = win_start-s.pause_ticks
			top = "GANA "+player_tag(g,s.winner)
		announcement(v,g,top,index,age)
		if s.phase == "intro" and s.round == 1 and s.pause_ticks >= 27:
			slant(v,208,310,218,22,6,INK,0.96)
			var tip = "Avanza, bloquea y busca la apertura"
			var rivals = Campaign.pairing(Body.cast(g,0),Body.cast(g,1))
			if not rivals.is_empty() and g.mode not in ["training","tutorial","drill"]:
				tip = rivals[2].to_upper()
			if g.live:
				tip = "Tu lado es "+("J1  /  Izquierda" if g.seat == 0 else "J2  /  Derecha")
			v.label(tip,320,321,12,W,0,205,1)

static func draw_touch(v, g, editing=false):
	var t = g.touch
	var cfg = g.cfg.pad
	var points = T.layout(cfg,g.margin)
	var checking = g.screen == "calibrate"
	var task = TestPad.target(g.trial) if checking else 0
	for i in range(points.size()):
		if not cfg.touch and not checking and not editing and i != 6:
			continue
		var slot = T.slot(cfg,i)
		var selected = editing and g.control == i
		var active = T.held_by(t,i)
		var demonstrating = not checking and not editing and g.mode == "drill" and g.drill.demo
		if demonstrating:
			active = (g.drill.input & (15 if i == 0 else T.MASK[slot])) != 0
			if g.drill.slot >= 5 and cfg.extras and slot in [1,2,11]:
				active = slot == 11 and (g.drill.input & 48) == 48
		var p = points[i]
		var x = p[0]
		var y = p[1]
		var r = p[2]
		var a = cfg.alpha.get(T.IDS[slot],cfg.opacity)/100.0
		if not checking and not editing and i != 6 and not active:
			for f in g.s.fighters:
				var dx = absf(x-(f.x/4.0-64-g.pan))
				if dx < r+44 and y < 282+r and y > 136-r:
					a *= 0.53
		var ready = i == 5 and g.s.fighters[0].meter == 100
		if checking:
			ready = (task & T.MASK[slot]) != 0 or (i == 6 and g.trial.task == g.trial.tasks.size() and not g.trial.rest)
			if i == 0:
				ready = g.trial.directions < 8 or (task & 15) != 0
		var col = [W,GOLD,SKY,"#ff8afa","#cbd9ef",GOLD,W,GOLD,SKY,GOLD,SKY,"#ff987b","#c4a9ff"][slot]
		if i == 0 and active and not demonstrating:
			x = t.origin[0]
			y = t.origin[1]
		if selected or ready:
			v.ring(x,y,r+4,3,GOLD,0.86 if g.cfg.calm else 0.68+sin(g.motion*0.16)*0.27)
		v.oval(x,y,r+1,r+1,INK,a)
		v.oval(x,y,r-3,r-3,col,0.91 if active else (0.44 if ready else a*0.13))
		v.ring(x,y,r-1,2 if active or selected else 1.5,col,minf(a+0.22,1.0))
		if i == 0:
			for j in range(8):
				var angle = TAU*j/8.0
				var dx = cos(angle)
				var dy = sin(angle)
				if checking:
					var marked = (g.trial.seen & (1 << j)) != 0 if g.trial.directions < 8 else (task & 15) == TestPad.DIRECTIONS[j]
					v.oval(x+dx*(r+8),y+dy*(r+8),4,4,SKY if marked else INK,0.98)
				var xx = x+dx*r*0.77
				var yy = y+dy*r*0.77
				v.poly([xx+dx*5,yy+dy*5,xx-dy*4-dx*3,yy+dx*4-dy*3,xx+dy*4-dx*3,yy-dx*4-dy*3],INK if active else W,a)
			var knob_x = t.knob[0]
			var knob_y = t.knob[1]
			if demonstrating:
				knob_x = r*0.58*(int((g.drill.input & 2) != 0)-int((g.drill.input & 1) != 0))
				knob_y = r*0.58*int((g.drill.input & 8) != 0)
			v.oval(x+knob_x,y+knob_y,r*0.44,r*0.44,INK,0.89)
			v.ring(x+knob_x,y+knob_y,r*0.42,2,W,a)
		elif i == 6:
			for n in [-1,1]:
				v.box(x+n*3-1.5,y-6,3,12,W)
		else:
			var labels = ["","P","K","S","G","X","","MP","MK","HP","HK","A","T"]
			v.label(labels[slot],x,y,r*0.84,INK if active else col,0,r*1.6,1)
		if editing and selected:
			v.label("◆",x,y-r-10,11,GOLD)

static func coach(v,g):
	var a = g.s.fighters[0]
	var b = g.s.fighters[1]
	var pad = g.cfg.pad
	var punch = "P" if pad.touch else g.cfg.keys[0][4]
	var power = "X" if pad.touch else g.cfg.keys[0][8]
	var key = g.cfg.keys[0][1 if a.face > 0 else 0]
	var lead = ("DERECHA" if a.face > 0 else "IZQUIERDA") if pad.touch else key
	var title = Lab.STATES.get(a.mode,"En guardia").to_upper()
	var color = W
	var tip = ""
	if a.move != "":
		title = Lab.describe(g.db,a,a.move).to_upper()
		var m = B.move_data(g.db,a)
		tip = Lab.STATES.get(a.mode,"")+"   /   "+str(a.age)+" F"
		if a.move == "ap" and B.can_cancel(g.db,a,"ak",g.s.rules):
			tip = "Patada aérea   /   "+("K" if pad.touch else g.cfg.keys[0][5])
			color = SKY
		elif a.pad.assisted and a.chain in [1,2] and B.can_cancel(g.db,a,"mp" if a.chain == 1 else "hp",g.s.rules):
			tip = "Repite "+punch+" para encadenar"
			color = SKY
		elif a.hit and g.lab.result in ["Bloqueo","Preciso"]:
			tip = "Bloqueó el golpe"
		elif a.landed and g.lab.damage > 0:
			tip = str(g.lab.total)+" de daño   /   "+str(g.lab.combo)+" HIT"
			color = GOLD
		elif a.mode == "recovery" and not a.hit and m.level != "none" and m.tag != "orb":
			tip = "Sin contacto"
	elif a.mode in ["idle","walk"]:
		var gap = Lab.jab_gap(g.db,a,b)
		if gap > 0:
			title = "AVANZA   /   "+lead
			tip = str(gap)+" px hasta el puño ligero"
			color = GOLD
		elif gap == 0:
			title = "A TU ALCANCE"
			tip = "Suelta y pulsa "+punch if a.mode == "walk" else "Pulsa "+punch+" para golpear"
			color = SKY
		elif b.mode == "crouch" and b.inv == 0:
			title = "GUARDIA BAJA"
			tip = "Acércate y usa un agarre"
			color = SKY
		elif b.stun > 0 and g.lab.combo > 0:
			title = str(g.lab.total)+" DE DAÑO"
			tip = Lab.describe(g.db,a,g.lab.key)
			color = GOLD
	elif a.mode == "crouch":
		tip = "Barrido   /   "+("K" if pad.touch else g.cfg.keys[0][5])
	elif a.mode == "jump":
		tip = "Puño aéreo   /   "+punch
	if tip == "":
		tip = "Súper   /   "+power if a.meter >= 100 else "Guardia   /   "+("G" if pad.touch else g.cfg.keys[0][7])
	var cx = 320
	if T.classic(pad) and pad.touch:
		cx = 375 if pad.mirror else 265
	slant(v,cx-107,309,207,42,7,INK,0.95)
	slant(v,cx-107,309,5,42,7,color)
	v.label(title,cx,322,14,color,0,188,1)
	v.label(tip,cx,339,12,W,0,188)

static func psychic_backdrop(v,g,pan):
	for f in g.s.fighters:
		if f.hold <= 0:
			continue
		var x = roundi(f.x/4.0)-64-pan
		var mid = BASELINE-roundi(f.y/4.0)-54
		var t = 0 if g.cfg.calm else g.motion
		var diameter = 156 if g.cfg.calm else 164+sin(t*0.22)*9
		v.oval(x,mid,87,88,"#8416f3",0.39)
		finale(v,g,2,x,mid,diameter,0 if f.hold > 18 else 1,f.face,0.98)
		for j in range(3):
			var orbit = t*0.13+j*TAU/3
			energy(v,g,2,x+cos(orbit)*77,mid+sin(orbit)*77,21,0.95,j)
	for fx in g.fx:
		if fx.kind == "discharge":
			effect(v,g,fx,pan,g.cfg.quality)

static func charging(f,m):
	return f.move == "super" and f.id < Body.STARS.size() and f.age <= m.start

# Brief animated close-up, registered to startup and active frames. Keep it
# behind the fighters, beside the pause control and clear of the life bars.
static func close_up(v,g,pan):
	if g.film <= 0:
		return
	for f in g.s.fighters:
		if f.move != "super" or f.id >= Body.STARS.size():
			continue
		var m = B.move_data(g.db,f)
		var tail = f.age-m.start
		if tail > 13:
			continue
		var sign_dir = f.face
		var x = roundi(f.x/4.0)-64-pan
		var y = BASELINE-roundi(f.y/4.0)
		if not g.cfg.calm:
			var row = clampi(int((f.age-1)*4.0/m.start),0,3)
			var intro = mini(4,f.age)
			var ratio = minf(intro/4.0,(14-tail)/11.0)
			var h = maxi(1,roundi(62*ratio))
			var left = 31 if sign_dir > 0 else 351
			var mid = 124 if g.mode in ["drill","tutorial"] else 93
			var top = mid-roundi(h*0.5)
			var edge = g.db[f.id].kit.light
			var cell = (f.id*4+row)*128+64-h
			v.box(-g.border,top-2,640+2*g.border,h+4,INK,0.52*ratio)
			slant(v,left-4,top-3,265,h+6,8,INK)
			slant(v,left-3,top-2,262,h+4,7,edge)
			v.image("gritos",[3,cell,506,h*2],left,top,258,h,sign_dir < 0,1.0)
			for j in [0,1,2]:
				var px = left+(251 if sign_dir > 0 else -12)+sign_dir*j*9
				slant(v,px,top-2,6,h+4,9,edge if j == 1 else INK)
		if charging(f,m):
			power(v,g,f,m,x,y,g.db[f.id].kit)

# Only transform the scene. The HUD and buttons stay at their exact tap
# coordinates. Ease out before the winner's banner, including double KOs.
static func final_camera(v,g,pan):
	if g.cfg.calm or not B.knockout(g.s):
		return 0.0
	var age = B.OUTRO-g.s.pause_ticks
	if age < 0 or age >= 68:
		return 0.0
	var u = minf(1.0,(age+1)/10.0)*minf(1.0,(68-age)/31.0)
	u = u*u*(3.0-2.0*u)
	var left = g.s.fighters[0].x/4.0-64-pan
	var right = g.s.fighters[1].x/4.0-64-pan
	var down = left if g.s.winner == 1 else right
	var center = clampf((left+right+down)*0.333333,60,580)
	var scale = 1.0+u*clampf(0.31-absf(left-right)*0.00047,0.06,0.25)
	v.lens(scale,center,207)
	return u

static func draw(v, g):
	var pan = roundi(g.pan)
	if g.shake > 0 and not g.cfg.calm:
		pan += [1,-3,2,-1][g.s.ticks%4]
	var zoom = final_camera(v,g,pan)
	stage(v,g,pan)
	v.box(-g.border,-g.above,640+2*g.border,360+g.above+g.below,"#18112f",0.12)
	var film = g.film
	if film > 0:
		var dim = minf(1.0,film/23.0)
		v.box(-g.border,-g.above,640+g.border*2,360+g.above+g.below,INK,(0.4 if g.cfg.calm else 0.68)*dim)
		for i in range(0 if g.cfg.calm else 10+g.cfg.quality*4):
			var xx = (i*91+g.motion*15)%820-140
			var yy = (i*67)%295+27
			v.edge(xx,yy,xx+48+i*2,yy-7,1+i%3,g.db[g.s.fighters[g.caster].id].kit.accent,0.41*dim)
	psychic_backdrop(v,g,pan)
	knockout_light(v,g,pan)
	for trail_fx in g.fx:
		if trail_fx.kind == "echo":
			afterglow(v,g,trail_fx,pan)
	var duel = Body.duel(g)
	if duel:
		delegates(v,g)
		for f in g.s.fighters:
			field(v,g,f,pan)
		if zoom <= 0.0:
			round_banner(v,g)
	else:
		close_up(v,g,pan)
		if zoom <= 0.0:
			round_banner(v,g)
		for f in g.s.fighters:
			Body.shadow(v,g,f,pan)
		for f in g.s.fighters:
			attack_trail(v,g,f,pan)
		var front = 1 if g.s.fighters[1].mode == "active" or g.s.fighters[1].y > 0 else 0
		if Body.thrown(g,g.s.fighters[0]) in [0,1,2,3,4,5,6]:
			front = 1
		if Body.thrown(g,g.s.fighters[1]) in [0,1,2,3,4,5,6]:
			front = 0
		Body.draw(v,g,g.s.fighters[1-front],pan)
		Body.draw(v,g,g.s.fighters[front],pan)
	var positions = []
	for f in g.s.fighters:
		positions.append(draw_pressure(v,g,f,pan))
	for shot in g.s.shots:
		var x = shot.x/4.0-64-pan
		var y = 282-shot.y/4.0
		var sender = g.s.fighters[shot.owner].id
		if not g.cfg.calm and g.cfg.quality > 0:
			var face = 1 if shot.dx > 0 else -1
			var tint = g.db[sender].kit.light
			for j in range(3):
				var a = j*2.094+g.motion*0.31
				var distance = 25+j*11
				var py = y+sin(a)*9
				v.edge(x-face*distance,py,x-face*9,y+sin(a+0.9)*8,2,tint,0.68-j*0.13)
				diamond(v,x-face*distance,py,2,tint,0.8-j*0.2)
			arc(v,x,y,face*15,20,g.motion*0.27,2.46,2,tint,0.91)
		energy(v,g,sender,x,y,54,0.87)
		technique(v,g,sender,0,x,y,34 if sender == 2 else 44,1 if shot.dx > 0 else -1)
	var quote = -1
	for fx in g.fx:
		if fx.kind == "echo":
			continue
		if fx.kind == "quote":
			if fx.age >= 0:
				quote = fx.actor
		elif fx.kind == "discharge":
			var ratio = fx.age/float(fx.life)
			var xx = fx.x/4.0-64-pan+fx.edge
			var pivot = BASELINE-fx.y/4.0+30
			energy(v,g,2,xx,pivot,55,1-ratio)
		else:
			effect(v,g,fx,pan,g.cfg.quality)
	for f in g.s.fighters:
		if f.move == "throw":
			grapple(v,g,f,pan)
	if zoom > 0.0:
		v.lens(1.0,0,0)
		round_banner(v,g)
		var matte = roundi(zoom*23)
		v.box(-g.border,-g.above,640+2*g.border,matte+g.above,INK,zoom*0.9)
		v.box(-g.border,360-matte,640+2*g.border,matte+g.below,INK,zoom*0.9)
	hud(v,g)
	var caption = film > 0 and g.mode not in ["tutorial","drill"] and g.cfg.subtitles
	indicators(v,g,positions,pan)
	if caption and not (g.mode == "training" and g.lab.open):
		var title = g.db[g.s.fighters[g.caster].id].kit.titles[4]
		var tight = g.mode != "exhibition" and T.classic(g.cfg.pad) and g.cfg.pad.touch
		var cx = (375 if g.cfg.pad.mirror else 265) if tight else 320
		var span = 195 if tight else (230 if g.cfg.pad.touch and g.mode != "exhibition" else 331)
		slant(v,cx-span*0.5-3,306,span,25,7,INK,0.96)
		v.label(title,cx,318,16,GOLD,0,span-10,1)
	var repeated = quote >= 0 and caption and quote == g.s.fighters[g.caster].id and g.db[quote].kit.id == "bucaram"
	if quote >= 0 and not repeated and g.cfg.subtitles and g.mode != "tutorial" and not (g.mode == "training" and g.lab.open):
		var kit = g.db[quote].kit
		var tight = g.mode != "exhibition" and T.classic(g.cfg.pad) and g.cfg.pad.touch
		var cx = (375 if g.cfg.pad.mirror else 265) if tight else 320
		var span = 192 if tight else (323 if g.mode == "exhibition" else 226)
		var top = 332 if caption else 310
		slant(v,cx-span*0.5-3,top,span,19,6,INK,0.94)
		var source = kit.short+"  " if quote >= Body.STARS.size() or quote != g.s.fighters[g.caster].id else ""
		v.label(source+"«"+kit.phrase+"»",cx,top+9,13,"#fff9e4",0,span-13)
	if g.mode == "exhibition" and not caption and (quote < 0 or not g.cfg.subtitles):
		slant(v,154,308,325,41,6,INK,0.9)
		v.label(NAMES[g.stage]+"   /   "+GENRES[g.stage],320,320,14,GOLD,0,303,1)
		v.label(CITIES[g.stage],320,338,11,W,0,303)
	if duel and g.s.phase == "fight" and g.s.ticks < 335 and g.mode in ["cpu","local","arcade"] and not caption and quote < 0:
		slant(v,203,306,228,20,6,INK,0.93)
		v.label("MUEVE TU ENERGÍA   /   S  +  DIRECCIÓN",320,316,12,GOLD,0,216,1)
	if g.mode == "training" and g.s.phase == "fight" and not g.lab.open and not caption and quote < 0:
		coach(v,g)
