extends RefCounted
## Per-layer pixel camera. Units are half the 640 × 360 combat viewport.
## Nothing here reads or writes simulation randomness or collision state.
const FIRST = 24
const PLACES = [
	["castle",0,2],
	["needle",1,1],
	["spire",2,1],
	["bridge",3,1],
	["bells",4,0],
	["spirebells",5,0],
	["beacon",6,1],
	["palms",3,1],
	["hall",7,0],
	["garden",4,0],
	["dome",3,0],
	["spirebells",7,0],
	["arch",5,0],
	["bells",6,1],
	["bells",0,0],
	["jetty",4,1],
	["dome",4,0],
	["jetty",1,1],
	["city",1,1],
	["locks",6,1],
	["bells",5,1],
	["fort",7,1],
	["house",2,1],
	["beacon",4,1],
	["clock",6,1],
	["jetty",5,1],
	["dome",2,0],
	["bells",3,0],
	["garden",6,0],
	["fort",0,1],
	["arcade",5,0],
	["column",1,0],
	["fort",3,1],
	["palms",7,1],
	["bells",6,0],
	["arcade",3,1],
	["city",7,1],
	["palms",6,1],
	["clock",4,0],
	["house",3,1],
	["garden",5,0],
	["peaks",4,1],
	["arcade",7,1],
	["jetty",3,1],
	["castle",7,0],
	["fort",2,1]
]
# Zenith, sky, haze, horizon, mountains, water, shaded wall, sunlit wall,
# roof, glints. Each palette also colours the street, the sky and their reflections.
const LIGHT = [
	["#182853","#3e5688","#927cb1","#ffbc9b","#635981","#314378","#574971","#e8acc0","#39506b","#fff7bc"],
	["#121331","#24285e","#4c5393","#bf72a9","#444482","#242b5f","#393656","#837bb7","#253455","#74f9fa"],
	["#21113f","#493470","#ab4075","#ff845f","#713560","#311d4d","#52294d","#c67b88","#562747","#ffc46d"],
	["#473470","#9564a4","#ff908d","#ffdb91","#ab6685","#734976","#6c385f","#ffb68c","#ca594b","#fff6b1"],
	["#184584","#3374ac","#639bd4","#ffecd0","#708ab5","#235a87","#735972","#ffd18c","#ac4a46","#fff8d2"],
	["#354b88","#8a6caa","#f2ab9c","#ffdf97","#875f87","#524d83","#774568","#ffc07f","#ce5540","#fff1bd"],
	["#16568a","#228fb6","#6acbbf","#ffefb2","#508790","#105f78","#265676","#ffda9f","#cf5749","#fffcce"],
	["#192954","#376293","#7488ac","#ffad81","#5e597b","#323d66","#4d415b","#eba990","#a5484a","#fff5aa"]
]
const INK = "#16162e"
const NIGHT = "#30203d"

static func tile(c,x,y,w,h,col,a=1.0):
	var left = maxi(c.left,roundi(x*c.k))
	var right = mini(c.right,roundi((x+w)*c.k))
	var top = maxi(c.top,roundi(y*c.k))
	var bottom = mini(c.bottom,roundi((y+h)*c.k))
	if right > left and bottom > top:
		c.v.box(c.x+left,c.y+top,right-left,bottom-top,col,a)

static func shape(c,points,col,a=1.0):
	var polygon = []
	for i in range(0,points.size(),2):
		polygon.append(c.x+roundi(points[i]*c.k))
		polygon.append(c.y+roundi(points[i+1]*c.k))
	c.v.poly(polygon,col,a)

static func disc(c,x,y,r,col,a=1.0):
	c.v.oval(c.x+roundi(x*c.k),c.y+roundi(y*c.k),r*c.k,r*c.k,col,a)

static func sky(c):
	var p = c.p
	tile(c,-420,-300,1160,470,p[0])
	for i in range(3):
		var y = [0,28,61][i]
		var step = 5 if i == 0 else 6
		for j in range(6):
			tile(c,-420,y+j*step,1160,step,p[i])
			tile(c,-420,y+j*step,1160,step,p[i+1],(j+1)/6.0)
	tile(c,-420,97,1160,40,p[3])
	var sun = 51+(c.id*53)%211-roundi(c.pan*0.1)
	var sy = 38+c.id%6*5
	disc(c,sun,sy,28,p[9],0.08)
	disc(c,sun,sy,21,p[9],0.18)
	disc(c,sun,sy,15,p[9],0.93)
	for i in range(4):
		tile(c,sun-16,sy+3+i*3,32,1,p[2],0.6)
	if c.dim:
		for i in range(14 if c.detail else 5):
			tile(c,(i*73+c.id*11)%317,6+(i*i*13)%44,1,1,p[9],0.7+0.25*sin(i+c.t*0.04))
	for i in range(8 if c.detail else 4):
		var x = int(c.t*(0.085+0.038*(i%3))+73*i+c.id*62)%482-85-roundi(c.pan*0.18)
		var y = 19+(i*17+c.id*13)%52
		var l = 16+(i*13)%50
		tile(c,x,y,l,3,p[3],0.32)
		tile(c,x+6,y-2,l*0.43,2,p[3],0.32)
		tile(c,x+15,y+4,l-9,1,p[9],0.5)
	# A distant ridge and its moving near plane.
	for j in range(2):
		var ridge = [0 if c.small else -376,110]
		for i in range(19 if c.small else 53):
			var x = mini(i*18,320) if c.small else i*18-292-roundi(c.pan*(0.19+j*0.11))
			var y = 79+10*j+roundi(sin(i*0.85+c.id)*8+sin(i*2.65+c.id*2)*4)
			ridge.append(x)
			ridge.append(y)
		ridge.append(320 if c.small else 696)
		ridge.append(110)
		shape(c,ridge,p[4] if j == 0 else p[5],0.64)
	if c.detail:
		for i in range(4):
			var x = 385-int(0.43*c.t+11*i+c.id*39)%456
			var y = 43+i%3*3+roundi(3*sin(i+c.t*0.05))
			var flap = roundi(2*sin(i+c.t*0.21))
			tile(c,x-2,y+flap,2,1,INK)
			tile(c,x+2,y+flap,2,1,INK)
			tile(c,x,y,2,1,INK)

static func facade(c,x,y,w,h,kind):
	var p = c.p
	var sun = p[7] if kind%4 != 1 else p[3]
	tile(c,x,y,w,h,p[6])
	tile(c,x+1,y+1,w-6,h-1,sun,0.86)
	tile(c,x-1,y,w+2,2,p[8])
	tile(c,x,y+2,w,1,INK,0.6)
	tile(c,x+1,y,w-5,1,p[9],0.48)
	if kind%3 == 1:
		tile(c,x+2,y-3,w-5,3,p[8])
		tile(c,x+5,y-6,w-11,3,p[8])
	if kind%3 == 2:
		tile(c,x+4,y-5,4,5,p[6])
		tile(c,x+3,y-6,6,1,p[7])
	if c.small:
		return
	for j in range(0,mini(3,int((h-1)/7.0))):
		var yy = y+4+j*7
		tile(c,x+1,yy+4,w-5,1,p[6],0.5)
		for k in range(0,int((w-5)/6.0)):
			var xx = x+3+k*6
			tile(c,xx,yy,3,4,INK,0.87)
			if (kind+j*7+k)%4 == 0 or c.dim:
				tile(c,xx,yy+1,2,2,p[9],0.8 if (kind+j+k)%2 == 1 else 0.4)

static func turret(c,x,y,h,needle):
	var p = c.p
	tile(c,x-7,y,14,h,p[6])
	tile(c,x-6,y,9,h,p[7])
	tile(c,x-2,y+3,4,8,INK)
	tile(c,x-2,y+8,3,2,p[9])
	tile(c,x-8,y+12,16,2,p[8])
	tile(c,x-8,y+12,10,1,p[3])
	tile(c,x-8,y-1,16,2,p[6])
	if needle:
		shape(c,[x-8,y-1,x,y-21,x+8,y-1],p[8])
		shape(c,[x-6,y-1,x,y-21,x-1,y-1],p[7],0.6)
	else:
		disc(c,x,y-2,6,p[8])
		tile(c,x-7,y-2,14,2,p[8])
	tile(c,x,y-(24 if needle else 11),1,5,p[9])

static func masonry(c,x,base):
	var p = c.p
	var kind = c.land
	var y = base-26
	if kind == "castle":
		facade(c,x-32,y-12,64,38,3)
		for i in range(3):
			var h = [42,57,37][i]
			turret(c,x+i*24-24,base-h,h,true)
		facade(c,x-13,y+6,26,20,1)
	elif kind == "bells" or kind == "spirebells":
		facade(c,x-27,y,54,26,0)
		shape(c,[x-23,y,x,y-12,x+23,y],p[7])
		turret(c,x-24,y-16,42,kind == "spirebells")
		turret(c,x+24,y-16,42,kind == "spirebells")
		disc(c,x,y,4,p[8])
		disc(c,x,y,2,p[9])
	elif kind == "dome" or kind == "hall":
		if kind == "dome":
			tile(c,x-11,y-19,22,20,p[6])
			disc(c,x,y-19,11,p[8])
			tile(c,x-3,y-33,6,7,p[7])
			tile(c,x,y-39,1,7,p[9])
			for i in range(5):
				tile(c,x-10+4*i,y-18,2,12,p[7])
		facade(c,x-44,y+6,88,20,0)
		tile(c,x-22,y,44,26,p[6])
		for i in range(6):
			tile(c,x-19+7*i,y+3,4,18,p[7])
			tile(c,x-19+7*i,y+3,1,18,p[9])
		shape(c,[x-25,y+2,x,y-11,x+25,y+2],p[7])
		shape(c,[x-19,y,x,y-8,x+19,y],p[8])
		for i in range(3):
			tile(c,x-22-i*2,base-5+i*2,44+i*4,1,p[7])
		return
	elif kind == "arch":
		facade(c,x-44,y,31,26,0)
		facade(c,x+13,y,31,26,0)
		tile(c,x-16,y-8,32,17,p[7])
		tile(c,x-16,y-9,32,2,p[8])
		turret(c,x,y-21,13,false)
		disc(c,x,y-15,4,INK)
		disc(c,x,y-15,3,p[9])
		for j in range(5):
			tile(c,x-14,y+8+j*2,6-j,2,p[7])
			tile(c,x+8+j,y+8+j*2,6-j,2,p[7])
		return
	elif kind == "arcade":
		facade(c,x-38,y,76,26,0)
		for j in range(2):
			for i in range(7):
				disc(c,x-30+i*10,y+7+j*11,3,p[6])
				tile(c,x-33+i*10,y+7+j*11,6,6,INK,0.78)
			tile(c,x-37,y+13+j*11,71,1,p[9])
		return
	else:
		facade(c,x-29,y,58,26,1)
		turret(c,x,y-13,39,kind == "clock")
		disc(c,x,y-6,5,p[6])
		disc(c,x,y-6,4,p[9])
		tile(c,x,y-9,1,4,INK)
		tile(c,x,y-6,3,1,INK)
	disc(c,x,base-11,5,p[6])
	tile(c,x-5,base-11,10,11,INK)
	tile(c,x,base-11,1,11,p[8])

static func trees(c,x,y,palm):
	var p = c.p
	var wave = roundi(2*sin(c.t*0.046+x))
	if not palm:
		tile(c,x-2,y-22,5,22,NIGHT)
		for i in range(4):
			var xx = x+(i-2)*6+wave
			var yy = y-20-(i%3)*3
			disc(c,xx,yy,9,p[5])
			disc(c,xx-1,yy-2,7,p[4],0.8)
			tile(c,xx-4,yy-7,7,1,p[3],0.61)
		return
	var h = 30+(c.id*11+absi(x))%13
	shape(c,[x-2,y,x+4,y-h,x+6,y-h,x+2,y],NIGHT)
	for i in range(6):
		var dir = 1 if i%2 == 0 else -1
		var w = dir*(20-int(i/2.0)*4)
		var h1 = y-h+(i%3-1)*6
		var bend = wave*dir
		shape(c,[x+5,y-h,x+4+int(w*0.48),h1-7,x+5+w,h1+3+bend,x+5+int(w*0.54),h1-2,x+6,y-h+2],p[5] if i%3 == 1 else NIGHT)

static func port(c,x,y):
	var p = c.p
	if c.land == "fort":
		shape(c,[x-77,y,x-34,y-17,x+38,y-17,x+77,y],p[5])
		tile(c,x-34,y-27,69,17,p[6])
		tile(c,x-34,y-28,69,3,p[7])
		for i in range(8):
			tile(c,x-34+i*9,y-31,6,4,p[7])
			tile(c,x-32+i*9,y-20,4,4,INK)
		tile(c,x,y-46,1,19,INK)
		tile(c,x+1,y-46,8,5,p[8])
		tile(c,x+9,y-46+roundi(sin(c.t*0.1)),4,5,p[8])
	elif c.land == "peaks":
		for i in range(2):
			var h = 78-i*18
			var xx = x-42+i*72
			shape(c,[xx-45,y,xx-8,y-h+6,xx,y-h,xx+22,y-30,xx+48,y],p[5])
			shape(c,[xx-45,y,xx-8,y-h+6,xx,y-h,xx-19,y-21],p[4])
			shape(c,[xx-8,y-h+6,xx,y-h,xx+5,y-h+9],p[7])
	elif c.land == "beacon":
		shape(c,[x-10,y,x-5,y-44,x+5,y-44,x+10,y],p[7])
		tile(c,x-7,y-30,14,7,p[8])
		tile(c,x-8,y-45,16,3,INK)
		tile(c,x-4,y-52,8,7,p[9])
		shape(c,[x-7,y-52,x,y-59,x+7,y-52],p[8])
		var sweep = roundi(86*sin(c.t*0.025))
		shape(c,[x,y-48,x+sweep,y-61,x+sweep,y-36],p[9],0.17)
		disc(c,x,y-48,7,p[9],0.36)
	elif c.land == "locks":
		for i in range(2):
			var xx = x-42+i*85
			tile(c,xx-4,y-27,9,27,p[6])
			tile(c,xx-6,y-28,13,5,p[7])
			tile(c,xx,y-56,2,28,p[8])
			tile(c,xx-18,y-52,46,2,p[8])
			var pos = xx+int(10*sin(i+c.t*0.018))
			var lift = int(4*cos(i+c.t*0.035))
			tile(c,pos,y-50,1,11+lift,INK)
			tile(c,pos-4,y-40+lift,9,5,p[9])
		tile(c,x-42,y-11,86,11,p[6])
	elif c.land == "jetty":
		for i in range(11):
			tile(c,x-50+i*10,y-4,3,7,INK)
		tile(c,x-53,y-6,109,2,p[8])
		facade(c,x-12,y-22,24,16,1)
	else:
		for i in range(4):
			trees(c,x-47+i*33,y,c.land == "palms")
		if c.land == "garden":
			facade(c,x-15,y-17,30,17,1)
			shape(c,[x-18,y-20,x,y-31,x+18,y-20],p[8])

static func skyline(c,x,y):
	var p = c.p
	for i in range(19):
		var h = 15+(41*i+c.id*13)%36
		var xx = x+i*16-148
		tile(c,xx,y-h,15,h,p[6])
		tile(c,xx,y-h,4,h,p[7],0.56)
		if c.detail:
			for j in range(int(h/6.0)):
				tile(c,xx+5,y-h+2+j*6,7,1,p[9],0.33+0.13*((i+j)%4))
	if c.land == "bridge":
		tile(c,-84,y-12,488,4,p[8])
		for xx in [x-63,x+63]:
			for sign in [-1,1]:
				tile(c,xx+sign*5-2,y-66,5,69,p[8])
				tile(c,xx+sign*5-2,y-66,1,69,p[3])
			for i in range(4):
				tile(c,xx-5,y-61+i*13,10,3,p[8])
		for i in range(-12,13):
			var drop = roundi(i*i*0.28)
			tile(c,x+i*5,y-22-drop,1,10+drop,p[8])
			tile(c,x+i*5-2,y-22-drop,5,2,p[8])
		for i in range(6):
			var car = int(c.t*0.63+i*63)%378-31
			tile(c,car,y-15,9,3,p[9] if i%2 == 0 else INK)
	elif c.land == "spire":
		for i in range(4):
			tile(c,x-15+4*i,y-34-i*12,30-i*8,35+12*i,p[6])
			tile(c,x-15+4*i,y-34-i*12,3,33+12*i,p[7])
		tile(c,x,y-82,1,16,p[9])
		for i in range(10):
			tile(c,x-2,y-61+6*i,5,2,p[9],0.8)
	elif c.land == "needle":
		shape(c,[x-5,y,x-1,y-79,x+1,y-79,x+5,y],p[7])
		tile(c,x-9,y-62,18,6,p[6])
		tile(c,x-11,y-60,22,2,p[9])
		tile(c,x,y-88,1,14,p[9])
		disc(c,x,y-88,2,p[3],0.7+0.27*sin(c.t*0.08))
	else:
		for i in range(3):
			var xx = x-32+i*30
			var h = [54,71,58][i]
			shape(c,[xx-12,y,xx-6,y-h+9,xx+10,y-h,xx+10,y],p[5])
			tile(c,xx+7,y-h,2,h,p[7])
			for j in range(9):
				tile(c,xx-5,y-h+10+j*5,11,1,p[9],0.54)

static func bay(c,y):
	var p = c.p
	tile(c,-420,y,1160,130-y,p[5])
	tile(c,-420,y,1160,1,p[3])
	for j in range(46 if c.detail else 16):
		var x = (j*139+c.id*29)%495-88+roundi(4*sin(j+c.t*0.036))-roundi(c.pan*0.58)
		var depth = j%17
		tile(c,x,y+1+depth,3+(j*7)%25,1,p[9] if j%4 == 0 else p[2],0.39+0.2*sin(j+c.t*0.049))
	# The ferry rolls with the tide. Its wake trails behind the hull.
	var xx = int(c.t*0.32+c.id*113)%550-117-roundi(c.pan*0.63)
	var yy = y+10+roundi(1.1*sin(c.t*0.094))
	tile(c,xx-32,yy+2,49,1,p[9],0.52)
	tile(c,xx-20,yy,40,2,NIGHT)
	tile(c,xx-23,yy-3,46,3,p[8])
	tile(c,xx-17,yy-9,31,6,p[7])
	tile(c,xx-8,yy-13,15,4,p[6])
	tile(c,xx,yy-19,1,7,NIGHT)
	for i in range(6):
		tile(c,xx-15+5*i,yy-8,3,2,p[5])
	tile(c,xx-18,yy-10,34,1,p[9])

static func street(c):
	var p = c.p
	var off = int(c.pan*0.9)
	tile(c,-420,126,1160,7,p[6])
	tile(c,-420,129,1160,3,INK)
	tile(c,-420,132,1160,415,p[6])
	tile(c,-420,132,1160,1,p[9])
	for j in range(8):
		var y = 134+3*j+j*j
		var depth = 3+2*j
		tile(c,-420,y,1160,depth,p[7],0.42-0.05*j)
		tile(c,-420,y+depth,1160,1,INK,0.48)
		tile(c,-420,y,1160,1,p[3],0.35)
		for i in range(-10,11):
			var x = 160+(29+j*6)*i-off
			var xx = x+5*i
			shape(c,[x,y,x+1,y,xx+1,y+depth,xx,y+depth],p[6],0.62)
			if c.detail and (j+i)%3 == 0:
				tile(c,x+4,y+2,10+absi(i),1,p[3],0.32)
				tile(c,x+9,y+3,5,1,INK,0.21)
	for i in range(6):
		var x = 45+i*83-82-int(c.pan*0.78)
		tile(c,x-1,103,2,26,INK)
		tile(c,x-2,122,4,8,INK)
		tile(c,x-3,101,6,6,p[9])
		tile(c,x-4,100,8,2,NIGHT)
		tile(c,x-3,107,6,1,NIGHT)
		disc(c,x,104,9,p[9],0.15+sin(i+c.t*0.058)*0.05)

static func paint(v,g,id,pan,x,y,small):
	var place = PLACES[id-FIRST]
	var p = LIGHT[place[1]]
	var c = {"v":v,"x":x,"y":y,"k":0.602 if small else 2.0,"id":id,"land":place[0],"p":p,"dim":place[1] in [0,1,2],"pan":pan*0.5,"small":small,"detail":not small and g.cfg.quality >= 1,"t":0 if g.cfg.calm else g.motion,"left":0 if small else -g.border,"right":193 if small else 640+g.border,"top":0 if small else -g.above,"bottom":100 if small else 360+g.below}
	sky(c)
	var water = place[2] != 0
	var base = 108 if water else 119
	if not water:
		tile(c,-420,118,1160,11,p[6])
		tile(c,-420,120,1160,1,p[9],0.48)
	var cx = 160+(id*37)%73-37-roundi(c.pan*0.47)
	for i in range(19):
		var xx = 26*i-83-roundi(c.pan*0.33)
		var h = 9+(i*41+id*13)%(15 if water else 24)
		if not (c.land == "peaks" and absi(xx-cx) < 78):
			facade(c,xx,base-h,26,h,i+id)
	if c.land in ["needle","city","spire","bridge"]:
		skyline(c,cx,base)
	elif c.land in ["palms","garden","jetty","fort","locks","peaks","beacon"]:
		port(c,cx,base)
	elif c.land == "column":
		tile(c,cx-7,base-60,14,60,p[7])
		tile(c,cx-2,base-65,4,65,p[9])
		for i in range(4):
			tile(c,cx-12-i*5,base-21+i*5,24+10*i,6,p[7] if i%2 == 0 else p[6])
	else:
		masonry(c,cx,base)
	if water:
		bay(c,base)
	if small:
		return
	if c.detail:
		for i in range(2):
			trees(c,27+260*i-roundi(c.pan*0.73),128,id >= 30 and water)
		if not water:
			var car = 440-int(c.t*0.71+id*81)%560-roundi(c.pan*0.62)
			tile(c,car,111,52,13,p[8])
			tile(c,car+1,112,50,6,NIGHT)
			for i in range(7):
				tile(c,car+2+i*7,113,4,4,p[3])
			tile(c,car,119,52,1,p[9])
			disc(c,car+9,124,3,INK)
			disc(c,car+44,124,3,INK)
	street(c)
	if c.detail and place[2] == 2:
		for i in range(27):
			tile(c,int(c.t*0.23+27*i)%412-45,int(c.t*0.44+i*43)%174,1,1,"#fff8ea",0.84)
