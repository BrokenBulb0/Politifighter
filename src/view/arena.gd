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
	# Each editorial portrait is a fixed illustration. The combat timeline
	# belongs to the independent energy fields, never to a person's artwork.
	var rect = g.atlas[id].full
	var w = roundi(rect[2]*height/float(rect[3]))
	v.image(id,rect,roundi(center-w*0.5),foot-height,w,height,flip,1.0)

static func portrait(v, g, id, x, y, size, flip):
	v.image(id,g.atlas[id].face,x,y,size,size,flip,1.0)

static func sidelines(v, g):
	for i in range(2):
		var kit = g.db[g.pick[i]].kit
		var tall = 173 if kit.id == "moreno" else (188 if kit.id == "correa" else 181)
		var x = (84 if i == 0 else 556)+(i*2-1)*g.margin
		var baseline = 257 if g.cfg.pad.touch else 269
		v.oval(x,baseline,59,7,INK,0.38)
		illustration(v,g,kit.id,x,baseline,tall,i == 1)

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
	var local = g.stage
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
	var inverse = g.stage == 1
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
	var scene = STAGES[g.stage]
	var t = 0 if g.cfg.calm else g.motion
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
	if g.cfg.quality > 1 and not g.cfg.calm:
		for i in range(14):
			var px = int(t*0.48+i*113)%812-86-pan*0.7
			var py = int(t*0.6+i*66)%300
			py += sin(i+t*0.08)*4
			v.edge(px,py,px+2+2*sin(i+t*0.11),py+1,2,"#ffdd76" if g.stage == 0 else "#ffabec",0.86)
	if not faded:
		crowd(v,g,pan,seam)
	if faded:
		v.box(-pad,0,640+2*pad,360,"#090c24",0.55)

static func energy(v, g, kind, x, y, diameter, alpha=1.0, shift=0):
	var slot = shift%4 if g.cfg.calm else (int(g.motion/3.0)+shift)%4
	var cell = g.atlas.sparks[kind*4+slot]
	var wide = maxi(1,roundi(diameter))
	var high = roundi(wide*float(cell[3])/cell[2])
	v.image("sparks",cell,roundi(x-wide*0.5),roundi(y-high*0.5),wide,high,false,alpha)

static func emblem(v, g, kind, x, y, width, face, frame, alpha=1.0):
	# Anchor to the housing of the object. The luminous edge can change
	# width with each drawing without making the casing wobble.
	var cell = g.atlas.relics[kind*4+frame]
	var pivot_x = [140,115,119,181][kind]+[0,310,621,934][frame]
	var pivot_y = [172,467,774,1080][kind]
	var scale = width/313.0
	var w = roundi(cell[2]*scale)
	var h = roundi(cell[3]*scale)
	var local_x = roundi((pivot_x-cell[0])*scale)
	var left = x-local_x if face == 1 else x-w+local_x
	v.image("relics",cell,roundi(left),roundi(y-(pivot_y-cell[1])*scale),w,h,face < 0,alpha)

static func finale(v, g, kind, x, y, width, phase, face, alpha=1.0):
	var cell = g.atlas.finales[kind*4+phase]
	var wide = roundi(width)
	var tall = roundi(width*cell[3]/float(cell[2]))
	v.image("finales",cell,roundi(x-wide*0.5),roundi(y-tall*0.5),wide,tall,face < 0,alpha)

static func technique(v, g, id, slot, x, y, span, face, alpha=1.0):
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
		var cx = x+face*(m.reach-21-8*wave)
		v.edge(x+face*10,y-m.bottom,cx,end_y,9,c,alpha*0.4)
		v.edge(x+face*10,y-m.bottom,cx,end_y,2,W,alpha*0.92)
		var span = 65+wave*26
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
			span = 55+sin(t*1.1)*4
			energy(v,g,f.id,cx,cy,span*1.6,alpha*0.72)
		if m.tag in ["rush","slide","dance"] and g.cfg.quality > 0 and not g.cfg.calm:
			for i in range(3):
				var sy = cy+arc+(i-1)*11
				var dist = 20+(i*17+age*6)%56
				v.edge(cx-face*dist,sy,cx-face*(dist+31),sy,2,c,0.74*alpha)
		technique(v,g,f.id,slot,cx,cy+arc,span,face,alpha)

static func effect(v, g, fx, pan, quality):
	var u = fx.age/float(fx.life)
	var x = fx.x/4.0-64-pan
	var y = 281-fx.y/4.0
	var r = (1.0-u)*fx.radius
	var color = fx.col
	if g.cfg.calm:
		# The hit still has a visible point of contact. Avoid screen-wide rays,
		# strobing sparks, rapid size changes and shooting particles.
		if fx.kind == "discharge":
			finale(v,g,2,x,y,104,2 if u < 0.47 else 3,1,(1.0-u)*0.78)
		elif fx.kind == "hit":
			star(v,x,y,16,6,0.4,color,(1.0-u)*0.87)
		elif fx.kind in ["block","parry","tech"]:
			v.ring(x,y,19,3,SKY,1.0-u)
		return
	if fx.kind == "discharge":
		energy(v,g,2,x,y,99+90*u,(1.0-u)*0.85)
		finale(v,g,2,x,y,146+108*u,2 if u < 0.47 else 3,1,1.0-u*u)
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
	elif fx.kind == "hit":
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
	var t = 0 if g.cfg.calm else g.motion
	var c = kit.light
	var k = kit.accent
	if f.move in ["s0","s1","s2","s3"]:
		special(v,g,f,m,x,y,age,{"s0":0,"s1":1,"s2":2,"s3":3}[f.move])
		return
	if age <= 0:
		if m.power >= 4 and m.level != "throw":
			var r = 5+int(15*f.age/float(m.start))
			hand = x+face*24
			mid = y-49
			energy(v,g,f.id,hand,mid,2.3*r,0.88)
			if f.move == "super":
				if f.id != 3:
					var buildup = f.age/float(m.start)
					finale(v,g,f.id,x+face*(27+buildup*16),mid-10,45+buildup*44,0 if buildup < 0.62 else 1,face,0.45+0.53*buildup)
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
		hand = x+face*62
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
				upper.append(roundi(dist))
				upper.append(roundi(mid-rad+wobble))
				lower.append(roundi(dist))
				lower.append(roundi(mid+rad+wobble))
			for j in range(lower.size()-2,-1,-2):
				upper.append(lower[j])
				upper.append(lower[j+1])
			v.poly(upper,[RED,GOLD,W][layer],alpha*(0.47 if g.cfg.calm else 0.9))
		energy(v,g,0,hand,mid,64,alpha)
		energy(v,g,0,end_x,mid,100,alpha,2)
		var fronts = 2 if g.cfg.quality < 2 or g.cfg.calm else 3
		for j in range(fronts):
			var shift = 55+130*j if g.cfg.calm else (age*9+j*106)%298
			var pulse = 2 if j == 0 else (3 if j == 1 else 1)
			finale(v,g,0,hand+face*(64+shift),mid+sin(j*2.19+t*0.2)*4,139+j*8,pulse,face,alpha*(0.92 if j == 0 else 0.75))
		for i in range(0 if g.cfg.calm else 4+g.cfg.quality):
			var px = hand+face*((t*17+i*61)%335)
			var py = mid+sin(t*0.16+i*1.6)*(r+11)
			v.edge(px,py,px+face*25,py-3,3,W,alpha)
			v.edge(px-face*9,py+7,px+face*19,py+5,1,GOLD,alpha)
	elif m.tag == "storm":
		var tip = x+face*113
		v.edge(x+face*15,mid+6,tip,mid-4,21,k,0.62*alpha)
		v.edge(x+face*15,mid+6,tip,mid-4,11,INK,alpha)
		v.edge(x+face*15,mid+6,tip,mid-4,4,c,alpha)
		for i in range(9):
			var tx = x+face*(23+((i*12+t*5)%96))
			for d in [-1,1]:
				var ty = mid+6-(tx-x)*face*0.11+d*7
				v.poly([tx,ty,tx+face*7,ty+d*11,tx+face*9,ty],c,alpha)
		var spin = (2 if u < 0.62 else 3) if g.cfg.calm else [1,2,3,2][int(t/2.0)%4]
		finale(v,g,1,x+face*70,mid,136+sin(t*0.4)*9,spin,face,alpha)
		if g.cfg.quality > 0 and not g.cfg.calm:
			for i in range(2):
				var theta = i*PI+t*0.29
				var dx = face*(71+cos(theta)*55)
				finale(v,g,1,x+dx,mid+sin(theta)*47,41,i,face,alpha)
	elif m.tag == "mind":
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

static func draw_energy(v, g, f, pan):
	var kit = g.db[f.id].kit
	var x = roundi(f.x/4.0)-64-pan
	var y = 282-roundi(f.y/4.0)
	var face = f.face
	var t = 0 if g.cfg.calm else g.motion
	var low = f.mode == "crouch" or f.move in ["cp","ck"] or (f.mode == "blockstun" and (f.pad.held & 8) != 0)
	var middle = y-(31 if low else (48 if f.id == 3 else 59))
	var radius = 26 if low else 31
	if f.mode == "startup":
		radius = 25
	elif f.mode == "active":
		radius = 35
	elif f.mode == "ko":
		radius = 14
		middle = y-14
	elif f.mode == "win":
		radius = 42
	if f.buff > 0:
		radius += 5
	var r = 41-f.y*0.04
	v.oval(x,282,r+5,7,INK,0.35)
	v.oval(x,282,r*0.72,4,kit.accent,0.66)
	if g.cfg.quality > 0 and not g.cfg.calm and f.mode != "ko":
		# The trailing motes show movement and the low edge of the field.
		for j in range(4+2*g.cfg.quality):
			var rise = (j*13+t*2)%48
			var dist = sin(t*0.08+j*7)*19
			var sy = y-(y-middle)*rise/48.0
			v.edge(x+dist,sy,x+dist*0.81,sy-6,1+j%2,kit.light,0.8)
	if f.mode == "dash" and g.cfg.quality > 0 and not g.cfg.calm:
		energy(v,g,f.id,x-32*f.dash_x,middle,41,0.42,1)
		energy(v,g,f.id,x-53*f.dash_x,middle,31,0.21,2)
	if f.buff > 0:
		energy(v,g,3,x,middle,109,0.62,1)
		for j in [-1,1]:
			v.edge(x+j*29,middle+18,x+j*19,y,4,SKY,0.64)
			energy(v,g,3,x+j*34,middle+14,22,1.0,2)
	if f.id == 3 and (f.y > 0 or f.mode in ["walk","dash"] or f.move in ["s0","s3"]):
		for j in range(3):
			var size = 28+sin(t*1.7+j)*8-j*6
			v.poly([x-face*17,middle-11,x-face*(22+size),middle+6+(size if f.y > 0 else 0),x-face*11,middle+13],[SKY,"#037bff",W][j])
	if f.move != "":
		var m = B.move_data(g.db,f)
		if m.power <= 3 and m.power != 0 and f.mode in ["startup","active"]:
			var sy = y-(m.top+m.bottom)*0.5
			var dist = m.reach if f.mode == "active" else 19
			v.edge(x,middle,x+face*dist,sy,10,kit.accent,0.63)
			v.edge(x,middle,x+face*dist,sy,3,W,0.86)
			energy(v,g,f.id,x+face*dist,sy,15+m.power*6,0.92,1)
		if m.level == "throw" and f.mode == "active":
			v.ring(x+face*39,middle,28,4,kit.light)
			v.ring(x+face*39,middle,22,2,W)
		if m.tag == "taunt":
			for j in range(3):
				var theta = t*0.19+j*TAU/3.0
				energy(v,g,f.id,x+cos(theta)*43,middle+sin(theta)*43,19,0.96,j)
		power(v,g,f,m,x,y,kit)
	var flaring = f.mode == "active" or f.buff > 0
	var phase = 0 if g.cfg.calm else [0,0,1,2,1,0][int(t/6.0)%6]
	if flaring:
		phase = 3
	elif f.mode in ["dash","startup","win"]:
		phase = 2
	elif f.mode in ["hitstun","knockdown","ko","blockstun"]:
		phase = 0
	v.oval(x,middle,radius-3,radius-3,INK,0.66)
	energy(v,g,f.id,x,middle,radius*2.85,0.58 if flaring else 0.37)
	if f.id == 3 and f.mode != "ko" and (f.buff > 0 or f.move == "super" and f.age > 4):
		var deployment = 0 if f.age < 12 else 1
		if f.buff > 0:
			deployment = (2 if f.buff > 350 else 3) if g.cfg.calm else 2+int(t/4.0)%2
		var span = [77,98,137,124][deployment]
		if f.buff > 0 and f.mode != "active":
			span = roundi(span*0.76)
		finale(v,g,3,x,middle,span,deployment,face,0.73 if f.inv > 0 else 1.0)
	else:
		emblem(v,g,f.id,x,middle,radius*2.7,face,phase,0.65 if f.inv > 0 else 1.0)
	if f.hold > 0:
		v.oval(x,middle,49,53,"#9947ff",0.39)
		v.ring(x,middle,51,2,"#f5aaff")
		finale(v,g,2,x,middle,133+sin(t*0.22)*6,0 if f.hold > 18 else 1,face,0.89)
		for j in range(3):
			var orbit = t*0.13+j*TAU/3
			energy(v,g,2,x+cos(orbit)*47,middle+sin(orbit)*47,17,0.91,j)
	if f.mode == "guard" or f.mode == "blockstun" or (low and (f.pad.held & 128) != 0):
		var block_r = 26 if low else 42
		v.oval(x+face*30,middle,10,block_r,SKY,0.55)
		v.edge(x+face*36,middle-block_r*0.74,x+face*36,middle+block_r*0.74,2,SKY)
	return [x,middle,radius]

static func indicators(v, g, positions, pan, caption):
	# Draw last so neither a travelling pulse nor the discharge can hide its target.
	for f in g.s.fighters:
		if f.mode == "ko":
			continue
		var center = positions[f.seat]
		var x = center[0]
		var lower = 150 if g.mode in ["drill","tutorial"] else (131 if caption else 85)
		var pointer = 1
		var label_y = center[1]-center[2]-16
		if label_y < lower:
			if center[1] < lower+16:
				label_y = maxi(lower,center[1]+center[2]+16)
				pointer = -1
			else:
				label_y = lower
		var other = positions[1-f.seat]
		var dx = x-other[0]
		if absi(dx) < 36 and absi(center[1]-other[1]) < 23:
			var side = -1 if dx < 0 or dx == 0 and f.seat == 0 else 1
			x += side*int((37-absi(dx))/2.0)
		x = clampi(x,19-g.border,621+g.border)
		var mark = "J1" if f.seat == 0 else ("J2" if g.mode == "local" else "CPU")
		var color = GOLD if f.seat == 0 else SKY
		slant(v,x-15,label_y-8,28,14,4,INK,0.98)
		v.label(mark,x,label_y-1,11,color,0,26,1)
		var lip = label_y+(6 if pointer == 1 else -8)
		v.poly([x-4,lip,x+4,lip,x,lip+4*pointer],color)
		if g.boxes:
			boxes(v,g,f,pan)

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
		v.label(kit.name,edge,20,15,W,-d,137,1)
		var tag = "J1" if i == 0 else ("J2" if g.mode == "local" else "CPU")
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
		if f.meter >= 100 and g.mode not in ["tutorial","drill"]:
			slant(v,pic_x,56,54,14,4,kit.accent)
			v.label("MAX",pic_x+28,63,11,INK,0,48,1)
		if f.combo > 1 and f.stun > 0 and not (g.mode == "training" and g.lab.open):
			var cx = 640-origin-d*170
			slant(v,cx-34,54,66,22,4,INK,0.91)
			v.label(str(f.combo)+" HIT",cx,65,16,GOLD,0,61,1)
		if f.counter > 0:
			var cx = origin+d*101
			slant(v,cx-30,56,57,17,4,INK,0.94)
			v.label("CONTRA",cx,64,11,SKY,0,55,1)
	v.poly([281,6,359,6,350,49,320,62,290,49],INK)
	v.poly([286,10,354,10,346,45,320,56,294,45],"#343359")
	var secs = int((s.clock+59)/60.0)
	v.label("--" if s.practice else str(secs),320,29,31,RED if secs <= 10 else W,0,57,2)
	if s.phase == "fight" and g.screen != "replay" and not g.cfg.pad.touch and g.mode != "tutorial":
		v.label(NAMES[g.stage]+"   /   R"+str(s.round),320,339,12,W,0,270,2)
	if s.phase == "intro" or s.phase == "round_end":
		var top = "RONDA "+str(s.round) if s.phase == "intro" else ("TIEMPO" if s.clock == 0 else "K.O.")
		if s.phase == "round_end" and s.winner == -1:
			top = "EMPATE"
		if s.phase == "intro" and s.pause_ticks < 27:
			top = "¡ACCIÓN!"
		slant(v,157,110,310,48,16,INK,0.87)
		v.label(top,320,132,36,GOLD,0,284,2)
		if s.phase == "intro" and s.round == 1 and s.pause_ticks >= 27:
			slant(v,187,160,266,22,6,INK,0.96)
			v.label("Mueve tu energía y golpea la del rival",322,171,12,W,0,255,1)

static func draw_touch(v, g, editing=false):
	var t = g.touch
	var cfg = g.cfg.pad
	var points = T.layout(cfg,g.margin)
	for i in range(points.size()):
		if not cfg.touch and not editing and i != 6:
			continue
		var selected = editing and g.control == i
		var active = T.held_by(t,i)
		var demonstrating = not editing and g.mode == "drill" and g.drill.demo
		if demonstrating:
			active = (g.drill.input & (15 if i == 0 else T.MASK[i])) != 0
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
			var labels = ["","P","K","S","G","X","","MP","MK","HP","HK"]
			v.label(labels[i],x,y,r*0.84,INK if active else col,0,r*1.6,1)
		if editing and selected:
			v.label("◆",x,y-r-10,11,GOLD)

static func draw(v, g):
	var pan = roundi(g.pan)
	if g.shake > 0 and not g.cfg.calm:
		pan += [1,-3,2,-1][g.time%4]
	stage(v,g,pan)
	sidelines(v,g)
	var film = g.film
	if film > 0:
		v.box(-g.border,0,640+g.border*2,360,INK,0.4 if g.cfg.calm else 0.68)
		for i in range(0 if g.cfg.calm else 10+g.cfg.quality*4):
			var xx = (i*91+g.time*15)%820-140
			var yy = (i*67)%295+27
			v.edge(xx,yy,xx+48+i*2,yy-7,1+i%3,g.db[g.s.fighters[g.caster].id].kit.accent,0.41)
	var positions = []
	for f in g.s.fighters:
		positions.append(draw_energy(v,g,f,pan))
	for shot in g.s.shots:
		var x = shot.x/4.0-64-pan
		var y = 282-shot.y/4.0
		energy(v,g,2,x,y,54,0.87)
		technique(v,g,2,0,x,y,34,1 if shot.dx > 0 else -1)
	for fx in g.fx:
		effect(v,g,fx,pan,g.cfg.quality)
	hud(v,g)
	var caption = film > 0 and g.mode not in ["tutorial","drill"] and g.cfg.subtitles
	indicators(v,g,positions,pan,caption)
	if caption:
		slant(v,102,91,418,28,14,INK,0.9)
		v.label(g.db[g.s.fighters[g.caster].id].kit.titles[4],320,105,19,GOLD,0,390,1)
	if g.mode == "training" and g.s.phase == "fight" and not g.lab.open:
		var a = g.s.fighters[0]
		var name = a.mode.to_upper()
		if a.move != "":
			var m = B.move_data(g.db,a)
			name = a.move.to_upper()+"  "+str(a.age)+"F    "+str(m.start)+" / "+str(m.active)+" / "+str(m.recover)
		slant(v,213,304,209,23,6,INK,0.92)
		v.label(name,320,315,12,W,0,192,1)
