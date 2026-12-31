extends "res://art.gd"

const CHALK="e4e8da"
const INK="17273d"
const BLUE="2a7488"
const ORANGE="ff642e"
const RESOURCES=["Wood","Clay","Copper","Cobalt","Frost","Prism","Titanium","Opal"]
const UPGRADES=["Jump jets","Power pick","Extended hold"]
const COSTS=[[2,3],[4,5],[6,7]]
var game
var active=false
var cruising=false
var cargo=[0,0,0,0,0,0,0,0]
var installed=[false,false,false]
var hold_open=false
var bench_open=false
var selection=0
var used_jump=false
var feet=Vector3.ZERO
var yaw=0.
var tilt=0.
var pace=0.
var pointer
var orrery
var map_orbs=[]
var lightbars=[]
var console=""
var accent

func setup(g):
	game=g
	hide()
	interior()

func capacity(): return 72 if installed[2] else 24
func total(): return cargo.reduce(func(a,b):return a+b,0)

func sling(deposit,all):
	var a=game.bag if deposit else cargo
	var b=cargo if deposit else game.bag
	var count=a[selection] if all else mini(1,a[selection])
	if deposit: count=mini(count,capacity()-total())
	if count<=0:
		game.say("Locker full" if deposit and total()>=capacity() else "Nothing to move")
		return
	a[selection]-=count
	b[selection]+=count
	game.fx.play("latch",-16.,1.55,"Cabin")
	game.fx.surface("metal",-19.)

func fabricate():
	if installed[selection]: return
	for k in COSTS[selection]:
		if game.bag[k]+cargo[k]<3:
			game.say("Need 3 "+RESOURCES[k]+" in cargo or pack")
			return
	for k in COSTS[selection]:
		var take=mini(cargo[k],3)
		cargo[k]-=take
		game.bag[k]-=3-take
	installed[selection]=true
	game.fx.play("build",-8.)
	game.say(UPGRADES[selection]+" installed")

func cruise():
	var g=game
	if cruising:
		brake("Cruise off")
		return
	if not g.launched or g.altitude()<35:
		g.say("Climb above 35 m to engage cruise")
		return
	cruising=true
	g.speed=-g.frame.z*(76. if g.mods[0] else 52.)*(1.4 if g.fast_relay else 1.)
	g.fx.hull("warp")
	g.say("Heading locked   /   J or X to brake")

func brake(reason):
	cruising=false
	game.speed=Vector3.ZERO
	game.fx.hull("brake",-16.)
	game.say(reason)

func travel(dt):
	var g=game
	# Substeps keep the approach brake reliable on slow frames.
	if dt>.05:
		while dt>0 and cruising:
			travel(minf(dt,.05))
			dt-=.05
		return
	g.speed=g.speed.normalized()*g.deep_speed(76. if g.mods[0] else 52.)*(1.4 if g.fast_relay else 1.)
	var next=g.pos+g.speed*dt
	for w in g.worlds:
		var dist=w.position.distance_to(next)
		if dist<w.radius+32. and dist<w.position.distance_to(g.pos):
			brake("Holding near "+w.theme[0]+"   /   Take the helm")
			return
	for n in g.station:
		if n.position.distance_to(next)<12. and n.position.distance_to(next)<n.position.distance_to(g.pos):
			brake("Holding near station")
			return
	g.pos=next
	g.ship.position=g.pos
	g.ship.basis=g.frame*Basis(Vector3.RIGHT,-PI/2)
	for w in g.worlds:
		if g.pos.distance_to(w.position)-w.radius<g.altitude(): g.world=w

func toggle():
	if game.mode!=1: return
	active=!active
	visible=active
	hold_open=false
	bench_open=false
	game.fx.hull("hatch" if active else "latch",-12.)
	game.timer=0.
	if active:
		if not cruising: game.speed=Vector3.ZERO
		feet=Vector3(0,0,2.16)
		yaw=0.
		tilt=.025
		accent.albedo_color=Color(game.PALETTE[game.trim])
		update_room(0,Vector3.ZERO)
	else: game.render_view()

func button(k):
	if k==KEY_L:
		toggle()
	elif k==KEY_X and cruising: brake("Holding position")
	elif k==KEY_F5: game.save_game()
	elif k in [KEY_ESCAPE,KEY_E] and (bench_open or hold_open):
		bench_open=false
		hold_open=false
	elif hold_open or bench_open:
		var rows=8 if hold_open else 3
		if k in [KEY_W,KEY_UP]: selection=posmod(selection-1,rows)
		if k in [KEY_S,KEY_DOWN]: selection=(selection+1)%rows
		if hold_open and k in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:
			sling(k in [KEY_D,KEY_RIGHT],game.key(KEY_SHIFT))
		if bench_open and k in [KEY_ENTER,KEY_SPACE]: fabricate()
	elif k==KEY_E:
		selection=0
		match console:
			"Locker": hold_open=true
			"Workbench": bench_open=true
			"Helm": toggle()
			"Bunk":
				if game.life>=100: game.say("Already rested")
				elif game.fruit>0:
					game.fruit-=1
					game.life=100
					game.fx.play("fruit")
					game.say("Rested   /   Life restored")
				else: game.say("Bring 1 fruit to rest")
			"Chart":
				game.destination=(game.destination+1)%game.worlds.size()
				game.beacon=-1
				game.fx.play("scan")
			_: game.say("Approach a console")
		if hold_open or bench_open: game.fx.play("panel")

func update_room(dt,move):
	var g=game
	if hold_open or bench_open: move=Vector3.ZERO
	feet+=Basis(Vector3.UP,yaw)*move*dt*2.85
	feet.x=clampf(feet.x,-1.05,1.05)
	feet.z=clampf(feet.z,-2.27,3.05)
	if absf(feet.x)<.62 and feet.z< -1.85: feet.z=-1.85
	pace+=move.length()*dt*8.
	var offset=g.radial()*maxf(.0,1.48-g.altitude()*.14)
	transform=Transform3D(g.frame.scaled(Vector3.ONE*.29),g.pos+offset)
	g.field.restore_sight()
	if g.altitude()<10: g.field.protect_interior(position)
	for tile in g.station:
		if tile.position.distance_to(position)<2.25: g.field.mask_object(tile)
	g.ship.hide()
	g.field.seat.hide()
	g.cam.near=.024
	g.cam.transform=Transform3D(g.frame*Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,tilt),to_global(feet+Vector3.UP*(1.63+.035*sin(pace))))
	var prev=console
	console=""
	if feet.z< -1.1: console="Helm"
	elif feet.x< -.45: console="Locker" if feet.z<1.1 else "Workbench"
	elif feet.x>.45: console="Chart" if feet.z<1.1 else "Bunk"
	if console!=prev and console!="": g.fx.play("click",-23.)
	orrery.rotation.y=g.clock*.21
	for i in range(map_orbs.size()):
		map_orbs[i].material_override=material(g.THEMES[g.destination-g.destination%6+i][3],"light")
		map_orbs[i].scale=Vector3.ONE*(.23 if i==g.destination%6 else .125)
	for i in range(lightbars.size()): lightbars[i].visible=i*capacity()<total()*8
	pointer.rotation.y=g.clock*.55

func arch(z):
	for side in [-1,1]:
		box(self,Vector3(2.28*side,1.4,z),Vector3(.18,2.8,.21),INK)
		box(self,Vector3(2.16*side,1.4,z),Vector3(.045,2.68,.085),ICE,"light")
		box(self,Vector3(1.91*side,3.07,z),Vector3(1.05,.22,.23),INK).rotation.z=-side*.76
		box(self,Vector3(1.84*side,2.97,z),Vector3(.93,.06,.11),ICE,"light").rotation.z=-side*.76
	box(self,Vector3(0,3.39,z),Vector3(3.22,.28,.27),INK)

func stencil(parent,p,txt,side=0):
	lettering(parent,p,txt,.00256).rotation.y=side*PI/2

func interior():
	box(self,Vector3(0,-.16,0),Vector3(5,.3,7.8),INK)
	box(self,Vector3(0,3.65,0),Vector3(5,.29,7.8),BLUE)
	box(self,Vector3(0,1.75,3.75),Vector3(5,3.65,.18),CHALK)
	box(self,Vector3(0,1.5,3.61),Vector3(2.02,3.1,.2),INK)
	var hatch=group(self,Vector3(0,1.61,3.35))
	hatch.rotation.x=-PI/2
	tube(hatch,Vector3.ZERO,Vector3(1.2,.15,1.2),INK)
	rim(hatch,.09,.54,.055,GOLD)
	rim(hatch,.08,.435,.02,ICE,true)
	part(hatch,Vector3.UP*.065,Vector3(.82,.112,.82),"13405a","glass")
	for i in range(11):
		box(self,Vector3(0,0,(i-5)*.68),Vector3(3.28,.035,.66),"486178","alloy")
		for side in [-1,1]:
			box(self,Vector3(side*1.24,.018,(i-5)*.68),Vector3(.11,.009,.31),INK)
	for side in [-1,1]:
		box(self,Vector3(side*2.41,1.8,0),Vector3(.18,3.65,7.68),CHALK)
		box(self,Vector3(side*1.39,.027,0),Vector3(.04,.02,7.37),GOLD,"light")
		box(self,Vector3(side*.83,3.49,0),Vector3(.19,.065,7.42),WHITE,"light")
		box(self,Vector3(side*1.74,3.07,0),Vector3(.16,1.36,7.51),BLUE).rotation.z=side*.76
		box(self,Vector3(side*.44,1.44,3.46),Vector3(.84,2.88,.11),BLUE)
		for z in [-.32,2.17]:
			box(self,Vector3(side*2.19,.47,z),Vector3(1.03,.9,2.18),INK)
			box(self,Vector3(side*2.14,.94,z),Vector3(1.05,.09,2.22),CHALK)
			box(self,Vector3(side*2.015,2.54,z),Vector3(.51,.44,2.17),INK)
			box(self,Vector3(side*1.87,2.308,z),Vector3(.19,.068,2.),GOLD,"light")
		for j in range(6):
			box(self,Vector3(side*1.66,.56+j*.095,1.74),Vector3(.042,.045,.55),"446579")
	for z in [-3.6,-1.58,.9,3.47]: arch(z)
	stencil(self,Vector3(-1.748,2.50,-.32),"01    /    CARGO",1)
	stencil(self,Vector3(-1.748,2.50,2.17),"02    /    FABRICATOR",1)
	stencil(self,Vector3(1.748,2.50,-.32),"03    /    NAV",-1)
	stencil(self,Vector3(1.748,2.50,2.17),"04    /    REST",-1)
	stencil(self,Vector3(0,2.64,3.36),"S T A R L I N G",2)
	for i in range(3):
		for j in range(2):
			var p=Vector3(-2.,1.29+.65*j,-.96+.64*i)
			box(self,p,Vector3(.62,.57,.59),[ORANGE,BLUE,GOLD][(i+j)%3])
			box(self,p+Vector3(.307,-.13,0),Vector3(.038,.058,.22),INK,"alloy")
			box(self,p+Vector3(.32,.04,0),Vector3(.04,.14,.32),INK)
			box(self,p+Vector3(.35,.06,0),Vector3(.02,.038,.21),ICE,"light")
	for i in range(8):
		lightbars.append(box(self,Vector3(-1.65,.6,-1+i*.19),Vector3(.06,.11,.133),ICE,"light"))
	orrery=group(self,Vector3(1.90,1.62,-.32))
	part(orrery,Vector3.ZERO,Vector3.ONE*.32,GOLD,"light")
	for i in range(6):
		var radius=.31+i*.056
		map_orbs.append(part(orrery,Vector3(radius*cos(i*2.4),sin(i*4.)*.24,radius*sin(i*2.4)),Vector3.ONE*.15,game.THEMES[i][3],"light"))
	for j in range(2): rim(orrery,0,.47+j*.15,.009,"4cbecc",true).rotation.x=.37-j*.63
	tube(self,Vector3(2,1.06,-.32),Vector3(.76,.14,.76),INK)
	for i in range(3):
		rim(self,1.132+i*.033,.32-i*.051,.012,ICE,true).position+=Vector3(2,0,-.32)
	pointer=group(self,Vector3(-2,1.54,2.2))
	part(pointer,Vector3.ZERO,Vector3(.37,.76,.37),ICE,"light","gem")
	for h in [1.07,2.22]: tube(self,Vector3(-2,h,2.2),Vector3(.68,.13,.68),DARK)
	part(self,Vector3(2.,1.01,2.21),Vector3(1.,.28,2.03),"56a89d","felt")
	part(self,Vector3(2.,1.21,2.84),Vector3(.95,.23,.67),WHITE,"felt")
	# Forward windows frame the live flight path.
	box(self,Vector3(0,.49,-3.63),Vector3(4.85,.99,.28),BLUE)
	for side in [-1,1]:
		box(self,Vector3(side*1.69,2.14,-3.66),Vector3(.093,2.55,.14),INK).rotation.z=side*.19
		var desk=group(self,Vector3(side*1.38,1.,-3.17))
		desk.rotation.y=side*.29
		box(desk,Vector3.ZERO,Vector3(1.25,.34,.75),DARK)
		box(desk,Vector3(0,.36,-.18),Vector3(1.14,.49,.19),INK)
		dial(desk,Vector3(side*.28,.36,-.078),.19,"O2").rotation.z=-1.4
		for k in range(6):
			var size=.082+.03*((k*5)%7)
			box(desk,Vector3(side*(-.436+.078*k),.2+.5*size,-.079),Vector3(.052,size,.02),ICE if k<4 else GOLD,"light")
		for j in range(6):
			box(desk,Vector3(side*(-.4+j*.16),.194,.12),Vector3(.103,.06,.19),[GOLD,ICE,WHITE][j%3],"light")
	tube(self,Vector3(0,.45,-2.8),Vector3(.47,.86,.47),INK)
	part(self,Vector3(0,.9,-2.78),Vector3(1.08,.32,.99),INK)
	box(self,Vector3(0,1.33,-2.47),Vector3(.91,1.04,.38),INK)
	box(self,Vector3(0,1.85,-2.42),Vector3(.63,.28,.33),CHALK,"felt")
	var cushion=box(self,Vector3(0,1.31,-2.353),Vector3(.81,.87,.29),ORANGE,"felt")
	accent=cushion.material_override.duplicate()
	cushion.material_override=accent
	box(self,Vector3(0,1.23,-2.19),Vector3(.58,.19,.05),INK)
	box(self,Vector3(0,1.23,-2.15),Vector3(.36,.04,.03),ICE,"light")
	game.field.glow(self,Vector3(0,2.91,1.4),"ffdbaf",.34,2.2)
	game.field.glow(self,Vector3(0,2.64,-2.16),"a3edff",.34,1.8)
