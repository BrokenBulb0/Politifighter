extends RefCounted
const B = preload("res://src/combat/bout.gd")
const T = preload("res://src/input/touch.gd")
const INK = "#0d1028"
const W = "#fff8df"
const GOLD = "#ffda44"
const SKY = "#66f4f4"
const RED = "#ff4933"
const STAGES = ["quito","mayo"]
const NAMES = ["PLAZA GRANDE","PLAZA DE MAYO"]
const CITIES = ["QUITO  /  ECUADOR","BUENOS AIRES  /  ARGENTINA"]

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

static func contact_pose(f, m):
	if f.move == "super":
		return 31
	if f.move == "mp":
		return 24
	if f.move == "hp":
		return 25
	if f.move == "cp":
		return 26
	if f.move == "hk":
		return 27
	if m.tag == "saw":
		return 31
	return m.pose

static func pose(g, f):
	if f.mode == "ko":
		return 29 if g.s.pause_ticks < 94 else 28
	if f.mode == "win":
		return 15 if g.s.pause_ticks < 85 else 19
	if g.s.phase == "intro":
		var at = clampi(int((90-g.s.pause_ticks)/18.0),0,4)
		return [[17,19,16,1,0],[21,3,20,19,0],[19,16,17,0,1],[19,1,20,2,0]][f.id][at]
	if f.mode == "knockdown":
		return 28 if f.y > 0 or f.stun > 20 else 29
	if f.mode == "hitstun":
		return 28 if f.spark > 0 else 7
	if f.mode in ["blockstun","guard"]:
		return 18 if (f.pad.held & 8) != 0 else 6
	if f.move != "":
		var m = B.move_data(g.db,f)
		if f.move == "show":
			return [[17,16,15],[16,19,16],[19,17,19],[16,15,19]][f.id][mini(2,int(f.age/14.0))]
		if f.mode == "startup":
			if f.move == "super":
				var prep = mini(3,int(f.age*4.0/m.start))
				return [[17,19,13,30],[8,21,13,30],[19,17,13,30],[18,19,13,30]][f.id][prep]
			if m.tag in ["shield","reflect","reprise"]:
				return 6
			if f.move in ["ck","cp"] or m.tag == "slide":
				return 4
			if m.power > 3 and m.level != "throw":
				return 30 if m.tag == "saw" else (13 if f.age > 3 else 8)
			if f.y > 0:
				return 22
			return 1 if f.age <= 2 else 8
		if f.mode == "recovery":
			if f.age < m.start+m.active+4:
				return contact_pose(f,m)
			if f.y > 0:
				return 23
			if f.move in ["ck","cp"]:
				return 4
			return 8 if f.age < m.start+m.active+int(m.recover*0.7) else 1
		return contact_pose(f,m)
	if f.y > 0:
		return 22 if f.vy > 15 else (23 if f.vy < -16 else 5)
	if f.mode == "dash":
		return 21 if f.dash > 4 else 3
	if f.mode == "walk":
		return [2,0,20,1][int(g.motion/6.0)%4]
	if f.mode == "crouch":
		return 18 if (f.pad.held & 128) != 0 else 4
	return [0,1,1,0,0,19,0,0][int((g.motion+8*f.seat)/11.0)%8]

static func sprite(v, g, id, frame, x, bottom, height, face=1, alpha=1.0):
	var texture = id+"-plus" if frame >= 16 else id
	var ref = g.atlas[texture]
	var rect = ref[frame%16]
	var scale = height / float(ref[0][3])
	var w = roundi(rect[2]*scale)
	var h = roundi(rect[3]*scale)
	var anchor = rect[4] if face == 1 else (1.0-rect[4])
	v.image(texture,rect,roundi(x-w*anchor),roundi(bottom-h),w,h,face < 0,alpha)

static func portrait(v, g, id, x, y, size, flip):
	var cell = g.atlas[id][0]
	var edge = mini(cell[2],roundi(cell[3]*0.54))
	var box = [cell[0]+roundi((cell[2]-edge)*0.55),cell[1],edge,edge]
	v.image(id,box,x,y,size,size,flip,1.0)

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

static func crowd(v, g, pan, seam):
	var t = g.motion
	var q = g.cfg.quality
	var inverse = g.stage == 1
	var near = 564 if inverse else 76
	var far = 640-near
	# A courier travels farther behind the front row of spectators.
	if q >= 2:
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
	var scene = STAGES[g.stage]
	var t = g.motion
	var pad = g.border
	# Far facade, paving and nearest spectators move at three different camera speeds.
	var span = 720+2*pad
	var cutoff = 650 if g.stage == 0 else 674
	var seam = roundi(cutoff*360.0/887.0)
	var bg = -40-pad-roundi(pan*0.43)
	var fg = -64-pad-roundi(pan)
	var crop = roundi(cutoff*(1.0-720.0/span))
	v.image(scene,[0,crop,1774,cutoff-crop],bg,0,span,seam,false,1.0)
	v.image(scene,[0,cutoff,1774,887-cutoff],fg,seam,768+2*pad,360-seam,false,1.0)
	if g.cfg.quality > 0:
		for i in range(6):
			var xx = int(t*0.7+i*23)%780-65-pan*0.14
			var y = 61+sin(t*0.028+i)*5+i%3*9
			var flap = 3*sin(t*0.3+i)
			v.edge(xx-4,y-flap,xx,y,1,"#252742",0.78)
			v.edge(xx,y,xx+4,y-flap,1,"#252742",0.78)
		for j in range(6):
			var lx = bg + [32,55,201,360,533,672][j] if g.stage == 0 else bg + [25,86,190,490,580,660][j]
			lx = bg+(lx-bg)*span/720.0
			var ly = 152 if g.stage == 0 else 181
			v.oval(lx,ly,15,20,"#ffe38b",0.09+0.04*sin(j+t*0.055))
	if g.cfg.quality > 1:
		for i in range(14):
			var px = int(t*0.48+i*113)%812-86-pan*0.7
			var py = int(t*0.6+i*66)%300
			py += sin(i+t*0.08)*4
			v.edge(px,py,px+2+2*sin(i+t*0.11),py+1,2,"#ffdd76" if g.stage == 0 else "#ffabec",0.86)
	if not faded:
		crowd(v,g,pan,seam)
	if faded:
		v.box(-pad,0,640+2*pad,360,"#090c24",0.55)

static func effect(v, fx, pan, quality):
	var u = fx.age/float(fx.life)
	var x = fx.x/4.0-64-pan
	var y = 281-fx.y/4.0
	var r = (1.0-u)*fx.radius
	var color = fx.col
	if fx.kind == "hit":
		star(v,x,y,r*1.4,9,0.5+u*0.3,RED,1.0-u)
		star(v,x,y,r,7,u,GOLD,1.0-u)
		star(v,x,y,r*0.65,5,0.4,W)
	elif fx.kind in ["block","parry","tech"]:
		v.ring(x,y,7+u*29,3,SKY,1.0-u)
		star(v,x,y,r*0.58,4,0.6,W,1.0-u)
	else:
		for i in range(4):
			v.oval(x+(i-1.5)*u*24,y-u*5,r*(0.7+i*0.1),r*0.34,W,0.45*(1.0-u))
		return
	for j in range(3+quality*4):
		var a = j*2.399+fx.x*0.3
		var dx = cos(a)*(8+u*(29+j*2))
		var dy = sin(a)*(9+u*(26+j))
		v.edge(x+dx,y+dy+u*u*16,x+dx*1.36,y+dy*1.4+u*u*16,1+j%3,color,1.0-u)

static func power(v, g, f, m, x, y, kit):
	var face = f.face
	var hand = x+face*49
	var mid = y-69
	var age = f.age-m.start
	var t = g.motion
	var c = kit.light
	var k = kit.accent
	if age <= 0:
		if m.power >= 4 and m.level != "throw":
			var r = 5+int(15*f.age/float(m.start))
			hand = x+face*24
			mid = y-49
			v.oval(hand,mid,r+4,r+4,c,0.24)
			v.ring(hand,mid,r,2,c)
			star(v,hand,mid,r*0.85,5,t*0.13,W)
			if f.move == "super":
				for i in range(10):
					var a = i*0.628+t*0.09
					var rad = 26+(i*31+t*4)%68
					v.edge(hand+cos(a)*rad,mid+sin(a)*rad,hand+cos(a)*(rad-8),mid+sin(a)*(rad-8),2,c)
		return
	if age > m.active+5:
		return
	var u = minf(1.0,age/float(m.active))
	var alpha = clampf((m.active+5-age)*0.2,0.0,1.0)
	if m.tag == "wave":
		var end_x = x+face*425
		var r = 32+sin(t)*5
		v.poly([hand,mid-r*0.6,end_x,mid-r*1.65,end_x,mid+r*1.65,hand,mid+r*0.6],RED,alpha*0.86)
		v.edge(hand,mid,end_x,mid,r*1.6,GOLD,alpha)
		v.edge(hand,mid,end_x,mid,r*0.85,W,alpha)
		for i in range(6):
			var px = hand+face*((t*22+i*63)%380)
			v.oval(px,mid,9,r*1.24,GOLD,alpha*0.37)
			v.edge(px,mid-r,px+face*31,mid-r-7,3,W,alpha)
			v.edge(px,mid+r,px+face*35,mid+r+7,2,W,alpha)
	elif m.tag in ["saw","storm"]:
		var len_x = 113 if m.tag == "storm" else 73
		var tip = x+face*len_x
		v.edge(x+face*15,mid+6,tip,mid-4,21,k,0.62*alpha)
		v.edge(x+face*15,mid+6,tip,mid-4,11,INK,alpha)
		v.edge(x+face*15,mid+6,tip,mid-4,4,c,alpha)
		for i in range(9):
			var tx = x+face*(23+((i*12+t*5)%(len_x-17)))
			for d in [-1,1]:
				var ty = mid+6-(tx-x)*face*0.11+d*7
				v.poly([tx,ty,tx+face*7,ty+d*11,tx+face*9,ty],c,alpha)
		if m.tag == "storm":
			for i in range(3):
				star(v,x+face*(61+i*28),mid+sin(i+t*0.4)*45,40,13,t*0.3+i,c,alpha*0.69)
	elif m.tag in ["mind","pull","megaphone"]:
		for i in range(5):
			var dist = int(u*50+i*0.2*m.reach)%m.reach
			var cy = mid-(dist if m.tag == "megaphone" else 0)
			var cx = hand+face*(dist if m.tag != "megaphone" else 0)
			v.oval(cx,cy,8+i*2,15+i*6,k,0.34*alpha)
			v.ring(cx,cy,10+i*6,2,c,alpha)
		if m.tag == "mind":
			v.edge(hand,mid,x+face*m.reach,mid,11,k,alpha*0.54)
			v.edge(hand,mid,x+face*m.reach,mid,3,W,alpha)
	elif m.tag in ["shield","reprise","reflect"]:
		for i in range(3):
			v.ring(x,y-58,50+i*5,2,k if i == 0 else c,alpha*(0.9-i*0.2))
		v.oval(x,y-58,50,58,c,alpha*0.2)
	elif m.tag in ["platform","spin","spin_low","turbo","piston"]:
		var yy = y-27 if m.tag != "platform" else mid
		v.oval(x+face*14,yy,m.reach,19,c,0.25*alpha)
		if m.tag == "platform":
			for j in range(4):
				v.edge(x+face*23,y-21-26*j,x+face*155,y-7-41*j,8,SKY,alpha)
				v.edge(x+face*23,y-21-26*j,x+face*155,y-7-41*j,3,W,alpha)
		else:
			v.edge(x+face*33,yy,x+face*m.reach,yy,5,SKY,alpha)
	elif m.tag in ["rake","lift","hydro"]:
		v.poly([x,y+31,x+face*59,y-120,x+face*27,y-146],k,0.8*alpha)
		v.edge(x+face*20,y+10,x+face*47,y-122,4,c,alpha)
	elif m.level != "throw" and m.tag != "taunt" and m.tag != "orb":
		var sy = y-(m.top+m.bottom)*0.5
		var sx = x+face*m.reach
		v.poly([sx-face*37,sy-7,sx+face*4,sy,sx-face*32,sy+4],c,alpha*0.88)

static func draw_bot(v, g, f, pan):
	var kit = g.db[f.id].kit
	var x = roundi(f.x/4.0)-64-pan
	var y = 282-roundi(f.y/4.0)
	var face = f.face
	var frame = pose(g,f)
	var t = g.motion
	var r = 46-f.y*0.04
	v.oval(x,282,r+8,8,INK,0.36)
	v.oval(x,282,r*0.76,5,INK,0.46)
	if f.mode == "dash" and g.cfg.quality >= 1:
		sprite(v,g,kit.id,frame,x-31*f.dash_x,y,kit.height,face,0.32)
	if f.buff > 0:
		for side in [-1,1]:
			var mount = x+side*47
			v.edge(x,y-35,mount,y-92,8,INK)
			v.edge(x,y-35,mount,y-92,4,kit.accent)
			v.edge(mount-face*15,y-95,mount+face*21,y-95,14,INK)
			v.edge(mount-face*13,y-96,mount+face*20,y-96,6,SKY)
			v.oval(mount+face*21,y-95,5,7,GOLD)
			v.oval(mount,y-12,17,9,SKY,0.5)
		v.oval(x,y-4,74,9,SKY,0.34)
	if kit.id == "bastion" and (f.y > 0 or f.mode in ["walk","dash"] or f.move in ["s0","s3"]):
		var nozzle = x-43*face
		for j in range(3):
			var size = 26+sin(t*1.7+j)*8-j*6
			v.poly([nozzle,y-47,nozzle-face*size,y-40+(size if f.y > 0 else 0),nozzle,y-32],[SKY,"#037bff",W][j])
	var scale = kit.height
	if f.mode == "ko" and g.s.pause_ticks < 92:
		y += 3
	if f.mode == "idle":
		y -= roundi(1.4*sin((t+f.seat*11)*0.13))
	if f.spark > 0:
		x -= face*3
	sprite(v,g,kit.id,frame,x,y,scale,face,1.0)
	if f.move != "":
		power(v,g,f,B.move_data(g.db,f),x,y,kit)
	if f.hold > 0:
		v.oval(x,y-64,63,76,"#9947ff",0.39)
		v.ring(x,y-64,68,2,"#f5aaff")
		star(v,x,y-62,55-f.hold,8,t*0.13,SKY,0.73)
	if f.mode == "guard" or f.mode == "blockstun":
		v.oval(x+face*36,y-63,11,45,SKY,0.3)
		v.edge(x+face*42,y-88,x+face*42,y-38,2,SKY)
	if g.boxes:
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

static func hud(v, g):
	var s = g.s
	for f in s.fighters:
		var i = f.seat
		var kit = g.db[f.id].kit
		var d = 1-2*i
		var origin = 0 if i == 0 else 640
		var left = 9 if i == 0 else 354
		var edge = origin+d*61
		var col = GOLD if i == 0 else SKY
		slant(v,left,9,277,46,-7*d,INK,0.94)
		var pic_x = 12 if i == 0 else 586
		v.box(pic_x,10,42,42,kit.accent)
		portrait(v,g,kit.id,pic_x,10,42,i == 1)
		v.label(kit.name,edge,20,15,W,-d,151,1)
		var tag = "P1" if i == 0 else ("P2" if g.mode == "local" else "CPU")
		v.label(tag,origin+264*d,20,11,col,d,39,1)
		var hp = f.hp/1000.0
		var meter = f.meter/100.0
		var start = 61 if i == 0 else 368
		v.box(start,30,211,12,"#9e3345")
		v.box(start+(211-211*hp if i == 0 else 0),30,211*hp,12,col if hp > 0.27 else RED)
		v.box(start,30,211,3,W,0.39)
		for j in range(1,10):
			v.box(start+roundi(j*21.1),30,1,12,INK,0.3)
		v.box(start,45,211,5,"#323755")
		v.box(start+(0 if i == 0 else 211-211*meter),45,211*meter,5,W if meter >= 1 and g.motion%20 < 10 and not g.cfg.calm else kit.accent)
		for j in range(2):
			diamond(v,origin+(207+j*13)*d,20,5,col if s.points[i] > j else "#5a5d79")
		if f.meter >= 100 and g.mode != "tutorial":
			slant(v,pic_x,56,54,14,4,kit.accent)
			v.label("MAX",pic_x+28,63,11,INK,0,48,1)
		if f.combo > 1 and f.stun > 0:
			var cx = 640-origin-d*72
			v.label(str(f.combo)+" HIT",cx,109,26,GOLD,0,112,2)
		if f.counter > 0:
			v.label("CONTRA",origin+d*76,132,15,SKY,0,111,2)
	v.poly([281,6,359,6,350,49,320,62,290,49],INK)
	v.poly([286,10,354,10,346,45,320,56,294,45],"#343359")
	var secs = int((s.clock+59)/60.0)
	v.label("--" if s.practice else str(secs),320,29,31,RED if secs <= 10 else W,0,57,2)
	if s.phase == "fight" and not g.cfg.pad.touch and g.mode != "tutorial":
		v.label(NAMES[g.stage]+"   /   R"+str(s.round),320,339,12,W,0,270,2)
	if s.phase == "intro" or s.phase == "round_end":
		var top = "RONDA "+str(s.round) if s.phase == "intro" else ("TIEMPO" if s.clock == 0 else "K.O.")
		if s.phase == "round_end" and s.winner == -1:
			top = "EMPATE"
		if s.phase == "intro" and s.pause_ticks < 27:
			top = "¡ACCIÓN!"
		slant(v,157,110,310,48,16,INK,0.87)
		v.label(top,320,132,36,GOLD,0,284,2)

static func draw_touch(v, g, editing=false):
	var t = g.touch
	var cfg = g.cfg.pad
	var points = T.layout(cfg,g.margin)
	for i in range(points.size()):
		if not cfg.touch and not editing and i != 6:
			continue
		var selected = editing and g.control == i
		var active = T.held_by(t,i)
		var p = points[i]
		var x = p[0]
		var y = p[1]
		var r = p[2]
		var a = cfg.alpha.get(T.IDS[i],cfg.opacity)/100.0
		if not editing and i != 6 and not active:
			for f in g.s.fighters:
				var dx = absf(x-(f.x/4.0-64-g.pan))
				if dx < r+44 and y < 282+r and y > 136-r:
					a *= 0.53
		var ready = i == 5 and g.s.fighters[0].meter == 100
		var col = [W,GOLD,SKY,"#ff8afa","#cbd9ef",GOLD,W,GOLD,SKY,GOLD,SKY][i]
		if i == 0 and active:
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
				var xx = x+dx*r*0.77
				var yy = y+dy*r*0.77
				v.poly([xx+dx*5,yy+dy*5,xx-dy*4-dx*3,yy+dx*4-dy*3,xx+dy*4-dx*3,yy-dx*4-dy*3],INK if active else W,a)
			v.oval(x+t.knob[0],y+t.knob[1],r*0.44,r*0.44,INK,0.89)
			v.ring(x+t.knob[0],y+t.knob[1],r*0.42,2,W,a)
		elif i == 6:
			for n in [-1,1]:
				v.box(x+n*3-1.5,y-6,3,12,W)
		else:
			var labels = ["","P","K","S","G","X","","MP","MK","HP","HK"]
			v.label(labels[i],x,y,r*0.84,INK if active else col,0,r*1.6,1)
		if editing and selected:
			v.label("◆",x,y-r-10,11,GOLD)

static func draw(v, g):
	var pan = roundi(g.pan)
	if g.shake > 0 and not g.cfg.calm:
		pan += [1,-3,2,-1][g.time%4]
	stage(v,g,pan)
	var film = g.film
	if film > 0:
		v.box(-g.border,0,640+g.border*2,360,INK,0.4 if g.cfg.calm else 0.68)
		for i in range(10+g.cfg.quality*4):
			var xx = (i*91+g.time*15)%820-140
			var yy = (i*67)%295+27
			v.edge(xx,yy,xx+48+i*2,yy-7,1+i%3,g.db[g.s.fighters[g.caster].id].kit.accent,0.41)
	for f in g.s.fighters:
		draw_bot(v,g,f,pan)
	for shot in g.s.shots:
		var x = shot.x/4.0-64-pan
		var y = 282-shot.y/4.0
		v.oval(x,y,25,21,"#6523be",0.68)
		v.ring(x,y,16,3,SKY)
		star(v,x,y,18,6,g.motion*0.14,W)
	for fx in g.fx:
		effect(v,fx,pan,g.cfg.quality)
	hud(v,g)
	if film > 0 and g.mode != "tutorial" and g.cfg.subtitles:
		slant(v,102,91,418,28,14,INK,0.9)
		v.label(g.db[g.s.fighters[g.caster].id].kit.titles[4],320,105,19,GOLD,0,390,1)
	if g.mode == "training" and g.s.phase == "fight":
		var a = g.s.fighters[0]
		var name = a.mode.to_upper()
		if a.move != "":
			var m = B.move_data(g.db,a)
			name = a.move.to_upper()+"  "+str(a.age)+"F    "+str(m.start)+" / "+str(m.active)+" / "+str(m.recover)
		slant(v,213,304,209,23,6,INK,0.92)
		v.label(name,320,315,12,W,0,192,1)
