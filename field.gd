extends "res://art.gd"

const NAMES=["Pufftail","Sunskip","Snowbell","Moonwing","Cinderhorn","Tidefin"]
const BIOMES=["Orchards","Amber mesas","Frost groves","Bloom fields","Ash gardens","Coral woods"]
const COATS=["ff8936","55d6df","aab9ff","ffc44e","ff7354","d996ff"]
var game
var species=-1
var pack=[]
var records=[]
var deposits=[0,0,0,0,0,0]
var stripe=-1
var nearby
var habitat
var obscured=[]
var decor
var cave_seed=0
var one_person=false
var space
var seat
var gauge=[]
var current_room=""
var local_pos=Vector3.ZERO
var yaw=0.
var tilt=0.
var stocks=[]
var crop_time=0.
var crop
var portal=false
var biome
var spring=0.

func setup(g):
	game=g
	seat=group(self)
	cockpit()
	seat.hide()

func wildlife(id):
	for animal in pack: animal.queue_free()
	pack.clear()
	nearby=null
	species=id
	biome=BIOMES[id]
	flora(id)
	for j in range(25):
		var animal=group(self)
		var fur=COATS[id]
		var body=group(animal,Vector3.UP*.47)
		part(body,Vector3.ZERO,Vector3(1.01,.86,1.24),fur,"felt")
		part(body,Vector3(0,.06,.65),Vector3.ONE*.49,WHITE,"felt")
		var face=group(body,Vector3(0,.35,-.39))
		part(face,Vector3.ZERO,Vector3(1.16,.98,.95),fur,"felt")
		part(face,Vector3(0,-.13,-.34),Vector3(.83,.58,.39),WHITE,"felt")
		part(face,Vector3(0,-.1,-.54),Vector3(.16,.1,.1),DARK)
		var eyes=[]
		var wings=[]
		var ears=[]
		var feet=[]
		for side in [-1,1]:
			var eye=group(face,Vector3(.26*side,.04,-.43))
			eyes.append(eye)
			part(eye,Vector3.ZERO,Vector3(.189,.238,.12),"14213b","glass")
			part(eye,Vector3(.012,-.032,-.041),Vector3(.12,.148,.048),"234968","glass")
			part(face,Vector3(.265*side,.203,-.368),Vector3(.145,.045,.061),"6b4042","felt").rotation.z=-side*.26
			part(face,Vector3(.329*side,-.098,-.367),Vector3(.122,.065,.054),"ff9071","felt")
			part(eye,Vector3(-.024,.053,-.056),Vector3.ONE*.052,WHITE,"light")
			var ear=group(face,Vector3(.34*side,.31,0))
			ears.append(ear)
			var length=[.57,.23,.37,.55,.61,.29][id]
			part(ear,Vector3.UP*length*.43,Vector3(.27,length,.21),GOLD if id==4 else fur,"felt","gem" if id==4 else "ball")
			part(ear,Vector3(0,length*.43,-.094),Vector3(.14,.65*length,.055),"ffcaab")
			for z in [-.32,.32]:
				feet.append(part(body,Vector3(.31*side,-.36,z),Vector3(.31,.28,.46),DARK))
			if id in [1,3,5]:
				var wing=part(body,Vector3(.58*side,.14,.03),Vector3(.58,.14,.85),game.THEMES[id][5],"felt")
				wings.append(wing)
				wing.rotation.z=side*.47
		if id==2:
			for i in range(5): part(body,Vector3(sin(i*TAU/5)*.41,.14,cos(i*TAU/5)*.41),Vector3.ONE*.53,WHITE,"felt")
		if id==0:
			part(face,Vector3(.08,.5,0),Vector3(.44,.17,.2),"8cda50","felt").rotation.z=.53
		animal.set_meta("rig",[body,face,ears,feet,eyes,wings])
		var home=Vector3.UP if j<5 else site(j-5,20)
		var basis=Basis(Quaternion(Vector3.UP,home))
		animal.set_meta("home",home)
		animal.set_meta("axis",basis.x)
		animal.set_meta("forward",-basis.z)
		animal.set_meta("fed",-10.)
		animal.set_meta("calling",-10.)
		animal.scale=Vector3.ONE*(1. if j==0 else .68+.08*(j%5))
		pack.append(animal)

func update_animals():
	var g=game
	var active=g.altitude()<26
	if active and (species!=g.worlds.find(g.world) or pack.is_empty()):
		wildlife(g.worlds.find(g.world))
	if decor:
		decor.visible=active
		if active:
			for stem in decor.get_children(): stem.visible=stem.position.distance_squared_to(g.pos)<1024
	nearby=null
	var best=4.6
	for j in range(pack.size()):
		var n=pack[j]
		n.visible=active and n.get_meta("home").distance_to(g.radial())*g.world.radius<35.
		if not n.visible: continue
		var t=g.clock+j*3.76
		var right=n.get_meta("axis")
		var fwd=n.get_meta("forward")
		var u=t*.34
		var offset=right*(1.6*sin(u)+[-1.55,6.,-7.,4.,-5.][j%5])+fwd*(1.25*cos(u)+[1.8,4.,7.,-7.,-4.][j%5])
		if species==4: offset+=fwd*maxf(0.,sin(u*3.))*1.8
		if species==2: offset+=right*sin(t*.18)*1.2
		var d=(n.get_meta("home")*g.world.radius+offset).normalized()
		var anchor=g.world.position+d*g.world.floor_radius(d)
		var dist=anchor.distance_to(g.pos)
		var size=(1. if j==0 else .68+.08*(j%5))*(1.-smoothstep(19.,25.,dist))
		if size<.002:
			n.hide()
			continue
		n.scale=Vector3.ONE*size
		var look=(g.pos-anchor).slide(d)
		if dist>5 or look.length()<.1: look=(right*cos(u)-fwd*sin(u)).slide(d)
		var basis_w=Basis.looking_at(look.normalized(),d)
		var flying=species in [1,3,5]
		var hop=maxf(0,sin(t*4.8))
		var fed=g.clock-n.get_meta("fed")<2
		n.position=anchor+d*((.67+.22*sin(t*3)) if flying else .14*hop)
		var rot=basis_w.get_rotation_quaternion()
		if not n.has_meta("placed"):
			n.quaternion=rot
			n.set_meta("placed",true)
		else: n.quaternion=n.quaternion.slerp(rot,1.-exp(-9*get_process_delta_time()))
		var rig=n.get_meta("rig")
		rig[0].scale=Vector3(1.,.96+.06*hop,1.)
		rig[1].rotation.x=.13*sin(t*2)+(.34*sin(t*11) if fed else 0.)
		rig[1].rotation.z=.15*sin(t*1.1)
		var calling=g.clock-n.get_meta("calling")
		if calling<1.: rig[1].rotation.x+=.28*sin(calling*PI)
		for i in range(2):
			rig[4][i].scale.y=.074+.926*smoothstep(.0,.132,absf(fmod(t+1.37,4.39)-2.19))
			if flying: rig[5][i].rotation.z=(2*i-1)*(.38+.43*sin(t*9.))
			rig[2][i].rotation.z=(1-2*i)*(.38+.13*sin(4*t)+(.38 if fed else 0.))
		for i in range(4): rig[3][i].position.y=-.36+.088*sin(4.8*t+PI*(i%2))
		if dist<best and g.mode==0:
			nearby=n
			best=dist

func feed():
	if not nearby:
		game.say("Approach a creature within 4.6 m")
		return
	if species in records:
		game.say(NAMES[species]+" already recorded")
		return
	if game.fruit<1:
		game.say("Chop a tree to gather fruit")
		return
	game.fruit-=1
	records.append(species)
	stripe=species
	nearby.set_meta("fed",game.clock)
	game.redesign()
	game.burst(nearby.position+game.frame.y,COATS[species])
	game.say(NAMES[species]+"   /   New hull markings")
	game.fx.play("reply"+str(species),-9.,1.,"Wildlife",nearby.position)

func decorate():
	if stripe<0: return
	for i in range(3):
		rim(game.ship,1.88+.098*i,[1.145,1.16,1.164][i],.02,COATS[stripe] if i!=1 else WHITE)

func cycle():
	if not records.size():
		game.say("Feed wildlife to unlock markings")
		return
	var next=records.find(stripe)+1
	stripe=records[next] if next<records.size() else -1

var readout
var shortcuts
func cockpit():
	for side in [-1,1]:
		var bow=group(seat,Vector3(side*.91,0,-1.17))
		bow.rotation.z=side*.18
		box(bow,Vector3.ZERO,Vector3(.12,1.81,.16),DARK,"alloy")
		box(bow,Vector3(-side*.041,0,.081),Vector3(.014,1.8,.017),GOLD)
		for y in [-.23,.27,.42]:
			box(bow,Vector3(0,y,0),Vector3(.147,.052,.19),"345674")
		var pod=group(seat,Vector3(side*.69,-.419,-1.08))
		pod.rotation.z=side*.14
		box(pod,Vector3.ZERO,Vector3(.72,.32,.21),DARK)
		box(pod,Vector3(0,0,.112),Vector3(.59,.24,.04),"324661","alloy")
		for j in range(4):
			var x=side*(.14*j-.21)
			box(pod,Vector3(x,.041,.14),Vector3(.104,.089,.038),"111b32")
			box(pod,Vector3(x,.042,.163),Vector3(.072,.048,.018),[ICE,WHITE,GOLD,RED][j],"light")
			lettering(pod,Vector3(x,-.038,.142),["RCS","AIR","NAV","AUX"][j],.00043)
	box(seat,Vector3(0,-.626,-1.16),Vector3(2.76,.45,.35),"162539")
	box(seat,Vector3(0,.746,-1.23),Vector3(2.5,.25,.31),DARK)
	box(seat,Vector3(0,.63,-1.06),Vector3(1.45,.029,.015),GOLD,"light")
	var dash=group(seat,Vector3(0,-.424,-1.093))
	box(dash,Vector3.ZERO,Vector3(.91,.366,.175),WHITE)
	box(dash,Vector3(0,0,.091),Vector3(.874,.317,.047),"203854")
	gauge.append(dial(dash,Vector3(-.286,.037,.121),.113,"M / S"))
	gauge.append(dial(dash,Vector3(.286,.037,.121),.113,"ALT"))
	box(dash,Vector3(0,.036,.114),Vector3(.294,.168,.027),"081a30")
	lettering(dash,Vector3(0,.084,.133),"S T A R L I N G",.00043,"ffce70")
	readout=lettering(dash,Vector3(0,.025,.134),"",.00084)
	for i in range(21):
		gauge.append(box(dash,Vector3((i-10)*.013,-.024,.133),Vector3(.009,.013,.006),ICE if i<16 else GOLD,"light"))
	shortcuts=lettering(dash,Vector3(0,-.111,.123),"L  CABIN     /     J  CRUISE     /     Z  VIEW     /     H  GUIDE",.000455)

func restore_sight():
	for n in obscured:
		if is_instance_valid(n) and n.get_parent().get_meta("close",1)==1 and not n.get_meta("over_horizon",false): n.show()
	obscured.clear()

func protect_interior(center):
	for n in game.world.nodes:
		var p=n.global_position
		if p.distance_squared_to(center)>49.: continue
		var top=p+n.basis.y*(4. if n.get_meta("tree") else 1.4)
		if Geometry3D.get_closest_point_to_segment(center,p,top).distance_to(center)<(3.28 if n.get_meta("tree") else 2.25):
			mask_object(n)
	for animal in pack:
		if animal.position.distance_to(center)<2.2: mask_object(animal)
	if decor and decor.visible:
		for stem in decor.get_children():
			if stem.global_position.distance_to(center)<2.4: mask_object(stem)

func settle_plants(d):
	if not decor: return
	for stem in decor.get_children():
		var axis=stem.basis.y.normalized()
		if axis.distance_to(d)*game.world.radius<2.55:
			stem.position=game.world.position+axis*game.world.floor_radius(axis)

func update_seat():
	var g=game
	seat.visible=one_person and g.mode==1 and not g.menu
	g.ship.visible=g.built and not seat.visible
	if seat.visible:
		var rise=2.9 if not g.launched else maxf(0.,2.9-g.altitude()*.23)
		g.cam.transform=Transform3D(g.frame,g.pos+g.radial()*rise)
		seat.transform=g.cam.transform
		var size=g.get_viewport().get_visible_rect().size
		seat.scale.x=minf(1.,size.x/size.y*.5625)
		shortcuts.text="DOWN   CABIN     /     UP   CRUISE     /     Y   VIEW" if g.pad.active else "L  CABIN     /     J  CRUISE     /     Z  VIEW     /     H  GUIDE"
		if g.altitude()<9:
			for n in g.world.nodes:
				if not n.get_meta("tree"):
					if n.global_position.distance_to(g.cam.position)<2.15: mask_object(n)
					continue
				var crown=n.global_position+g.world.position.direction_to(n.global_position)*3.1*n.scale.y
				if crown.distance_to(g.cam.position-g.frame.z*1.2)<2.65*n.scale.y:
					n.hide()
					obscured.append(n)
		for animal in pack:
			if animal.position.distance_to(g.cam.position)<2.15: animal.hide()
		for tile in g.station:
			if tile.global_position.distance_to(g.cam.position-g.frame.z)<2.1: mask_object(tile)
		var thrust=clampf(g.speed.length()/200.,0.,1.)
		gauge[0].rotation.z=2.24-thrust*4.48
		gauge[1].rotation.z=2.24-clampf(g.altitude()/180.,0.,1.)*4.48
		readout.text="%03d m/s"%roundi(g.speed.length())
		for i in range(2,gauge.size()): gauge[i].visible=i-2<=thrust*20.

func detect():
	habitat=null
	portal=false
	for n in game.station:
		if n.get_meta("type")==1 and n.position.distance_to(game.pos)<4.5:
			habitat=n
			break
	if game.mode==0:
		for q in game.world.cuts:
			if game.radial().distance_to(q)*game.world.radius<3.2 and game.world.depth(q)>1.9:
				portal=true
				break

func enter():
	if current_room!="":
		leave()
		return
	if game.mode==1:
		one_person=!one_person
		game.fx.hull("panel")
		return
	detect()
	if not habitat and not portal:
		game.say("Dig three times in one spot or approach a habitat")
		return
	space=group(self)
	yaw=0
	tilt=-.1
	game.speed=Vector3.ZERO
	game.swing=0.
	game.jump=0.
	game.actor.hide()
	game.pulse.hide()
	game.fx.play("hatch" if habitat else "stone1")
	if habitat:
		current_room="Habitat"
		space.transform=habitat.transform
		space.scale=Vector3.ONE*.32
		habitat.hide()
		protect_interior(space.position+space.basis.y*1.6)
		local_pos=Vector3(0,0,1.45)
		cabin()
	else:
		current_room="Geode"
		space.transform=Transform3D(game.frame,game.world.position+game.radial()*6)
		local_pos=Vector3(0,0,1)
		cave()
	game.timer=0
	update_room(0.,Vector3.ZERO)

func leave():
	if current_room=="": return
	if current_room=="Habitat": habitat.show()
	current_room=""
	space.queue_free()
	stocks.clear()
	game.fx.play("latch")
	game.render_view()

func glow(parent,at,c,power,radius):
	var l=OmniLight3D.new()
	parent.add_child(l)
	l.position=at
	l.light_color=Color(c)
	l.light_energy=power
	l.omni_range=radius

func cabin():
	tube(space,Vector3(0,-.1,0),Vector3(7.8,.26,7.8),DARK)
	tube(space,Vector3(0,.03,0),Vector3(7.2,.08,7.2),"6688a1")
	tube(space,Vector3(0,3.92,0),Vector3(7.9,.2,7.9),WHITE)
	for k in range(12):
		var wall=group(space)
		wall.rotation.y=k*TAU/12
		box(wall,Vector3(0,.51,-3.64),Vector3(2.03,.99,.28),WHITE)
		box(wall,Vector3(.98,2,-3.62),Vector3(.14,3.9,.26),DARK)
		box(wall,Vector3(0,3.39,-3.62),Vector3(2.05,.92,.3),DARK)
		box(wall,Vector3(0,2.94,-3.46),Vector3(1.9,.059,.071),ICE,"light")
		box(wall,Vector3(0,1.01,-3.61),Vector3(1.96,.103,.39),DARK)
		box(wall,Vector3(0,.56,-3.48),Vector3(1.64,.63,.082),"558792")
		if k%3==0:
			lettering(wall,Vector3(0,.59,-3.43),"HAB    /    %02d"%(k+1),.0032)
		else:
			for j in range(3): box(wall,Vector3(0,.44+.12*j,-3.432),Vector3(.95,.047,.03),DARK)
		if k in [4,5,6,7,8]: box(wall,Vector3(0,2,-3.62),Vector3(2,2,.18),WHITE)
	for k in range(2):
		luminous_ring(space,2.88+k*.39,ICE).position.y=.12
	var planter=group(space,Vector3(-1.55,0,-1.99))
	tube(planter,Vector3(0,.48,0),Vector3(1.52,.95,1.52),WHITE)
	tube(planter,Vector3(0,.88,0),Vector3(1.6,.18,1.6),GOLD)
	rim(planter,.19,.759,.043,DARK)
	tube(planter,Vector3.UP*.975,Vector3(1.48,.046,1.48),"573540","soil")
	box(planter,Vector3(0,.55,.74),Vector3(.8,.31,.085),DARK)
	lettering(planter,Vector3(0,.56,.791),"GROW   01",.00246)
	crop=group(planter,Vector3.UP)
	for i in range(7):
		var a=i*TAU/7
		var leaf=part(planter,Vector3(.41*cos(a),1.33,.41*sin(a)),Vector3(.5,1.1,.47),"51c27e","felt")
		leaf.rotation.z=-cos(a)*.65
		part(crop,Vector3(.36*cos(a),.73+.18*sin(a*2),.36*sin(a)),Vector3.ONE*.35,"ff633e")
	box(space,Vector3(1.95,.42,-1.3),Vector3(1.2,.81,2.47),DARK)
	part(space,Vector3(1.95,.91,-1.3),Vector3(1.41,.42,2.77),WHITE,"felt")
	part(space,Vector3(1.95,1.12,-2.05),Vector3(1.09,.29,.62),GOLD,"felt")
	box(space,Vector3(1.95,1.05,-.78),Vector3(1.26,.15,1.15),"339baa","felt")
	for i in range(3):
		box(space,Vector3(1.32,.47,-2.06+i*.75),Vector3(.09,.51,.69),"396079")
		box(space,Vector3(1.26,.54,-2.06+i*.75),Vector3(.04,.067,.31),ICE,"light")
	glow(space,Vector3(0,2.8,0),"ffd896",.47,2.9)

func bend(z):
	return (1.35+.12*cave_seed)*sin(z*(.31+.038*cave_seed))

func cave():
	var id=game.worlds.find(game.world)
	var c=game.world.theme[5]
	cave_seed=id
	var rng=RandomNumberGenerator.new()
	rng.seed=136+id
	box(space,Vector3(0,-.53,-6),Vector3(14,1,21),"39425c","rock")
	for j in range(20):
		var z=3.-j
		var x=bend(z)
		for side in [-1,1]:
			var stone=part(space,Vector3(x+side*4.3,1.64,z),Vector3(rng.randf_range(3.42,4.03),7,rng.randf_range(2.6,4.2)),["393152","2b3654","50415a"][rng.randi_range(0,2)],"rock")
			stone.rotation.z=side*rng.randf_range(-.28,.28)
			for k in range(4):
				var h=rng.randf_range(.17,.95)
				var shard=part(space,Vector3(x+side*rng.randf_range(1.85,2.61),.4*h,z+rng.randf()),Vector3(.29,h,.34),c,"paint","gem")
				shard.rotation.z=side*rng.randf_range(.15,.55)
				part(shard,Vector3.UP*.475,Vector3(.39,.14,.39),c,"light","gem")
		part(space,Vector3(x,5.3,z),Vector3(8,3.45,3.8),"363452","rock")
		if j%2==0:
			for k in range(4):
				var spike=part(space,Vector3(x+rng.randf_range(-2.15,2.15),3.63,z),Vector3(.38,rng.randf_range(.43,1.62),.46),"4a3d64","rock","gem")
				spike.rotation.z=PI+rng.randf_range(-.26,.26)
			var wall_x=x+(-1.79 if j%4 else 1.79)
			for k in range(3):
				var h=.24+.12*k
				var p=Vector3(wall_x,.5*h,z+.21*k)
				tube(space,p,Vector3(.067,h,.067),WHITE)
				part(space,p+Vector3.UP*h*.5,Vector3(.38,.16,.38),game.world.theme[6],"light")
		if j%3==0:
			glow(space,Vector3(x,2.55,z),c,1.8,5.)
			for i in range(6):
				part(space,Vector3(x+rng.randf_range(-1.66,1.66),rng.randf_range(2.63,3.6),z),Vector3.ONE*.072,ICE,"light")
	for z in [3,-16]: box(space,Vector3(0,2,z),Vector3(13,6,.75),"433a60","rock")
	stocks.clear()
	for i in range(3):
		var z=-2.-5*i
		var n=group(space,Vector3(bend(z)+(1 if i%2 else -1)*1.32,0,z))
		for side in [-1,0,1]:
			var gem=part(n,Vector3(side*.41,.74,0),Vector3(.59,2.25-abs(side)*.74,.6),c,"paint","gem")
			gem.rotation.z=-side*.34
			part(gem,Vector3.UP*.46,Vector3(.49,.18,.49),WHITE,"light","gem")
		glow(n,Vector3.UP*1.45,c,1.3,2.6)
		n.visible=(deposits[id]&(1<<i))==0
		stocks.append(n)

func use_room():
	if current_room=="Habitat":
		if crop_time<=0:
			game.fruit+=2
			crop_time=55.
			game.say("+2 fruit   /   New crop planted")
			game.fx.play("fruit")
		return
	var id=game.worlds.find(game.world)
	for i in range(stocks.size()):
		var n=stocks[i]
		if n.visible and n.position.distance_to(local_pos)<2.8:
			n.hide()
			deposits[id]|=1<<i
			game.bag[id+2]+=4
			if id not in game.expedition.surveyed: game.expedition.surveyed.append(id)
			game.say("+4 "+game.world.theme[1])
			game.fx.play("shatter"+str(id))
			game.burst(n.global_position+space.basis.y,game.world.theme[5])
			return
	game.say("Move closer to a large crystal cluster")

func update_room(dt,move):
	var orientation=Basis(Vector3.UP,yaw)
	local_pos+=orientation*move*dt*3.2
	if current_room=="Habitat":
		local_pos=local_pos.limit_length(2.88)
		if local_pos.z<.3 and local_pos.z> -2.89 and local_pos.x>1.07: local_pos.x=1.07
		var center=Vector3(-1.55,0,-1.99)
		if local_pos.distance_to(center)<1: local_pos=center+center.direction_to(local_pos)
		crop.visible=crop_time<=0
		game.life=minf(100,game.life+dt*15)
	else:
		local_pos.z=clampf(local_pos.z,-14.8,2.1)
		var x=bend(local_pos.z)
		local_pos.x=clampf(local_pos.x,x-1.36,x+1.36)
		for vein in stocks:
			if vein.visible and absf(vein.position.z-local_pos.z)<.57:
				if vein.position.x<x: local_pos.x=maxf(local_pos.x,vein.position.x+.91)
				else: local_pos.x=minf(local_pos.x,vein.position.x-.91)
		game.life-=dt*(.48 if game.mods[1] else .96)*(.5 if game.expedition.finished and not game.fast_relay else 1.)
		if game.life<=0:
			leave()
			game.survive(0)
			return
	spring+=dt*8*move.length()
	var eyes=local_pos+Vector3.UP*(1.64+.045*sin(spring))
	game.cam.near=.025 if current_room=="Habitat" else .065
	game.cam.transform=Transform3D(space.basis.orthonormalized()*orientation*Basis(Vector3.RIGHT,tilt),space.to_global(eyes))

# Fixed Fibonacci sites keep local detail anchored even after a full orbit.
func site(index,count):
	var y=1.-2.*(index+.5)/count
	var ring=sqrt(1.-y*y)
	return Vector3(cos(2.399963*index)*ring,y,sin(2.399963*index)*ring)

func flora(id):
	if decor: decor.queue_free()
	decor=group(self)
	var rng=RandomNumberGenerator.new()
	rng.seed=id+251
	for i in range(130):
		var angle=i*2.4
		var distance=rng.randf_range(3.4,17.)
		var dir=(Vector3.UP*game.world.radius+Vector3(sin(angle),0,cos(angle))*distance).normalized() if i<34 else site(i-34,96)
		var stem=group(decor)
		var scale_factor=rng.randf_range(.6,1.21)
		stem.transform=Transform3D(Basis(Quaternion(Vector3.UP,dir)).scaled(Vector3.ONE*scale_factor),game.world.position+dir*game.world.floor_radius(dir))

		match id:
			0:
				for k in range(3):
					var p=Vector3(k*.19,.21+k*.045,0)
					tube(stem,p,Vector3(.034,p.y*2,.034),"367846","felt")
					part(stem,p*Vector3(1,2,1),Vector3(.22,.18,.23),["ffe060","ff824f",WHITE][k],"felt")
			1:
				for k in range(6):
					var a=k*TAU/6
					var leaf=part(stem,Vector3(cos(a)*.34,.43,sin(a)*.34),Vector3(.25,1.29,.37),"5dabc5","felt")
					leaf.rotation=Vector3(sin(a)*.72,0,-cos(a)*.72)
			2:
				for side in [-1,0,1]:
					var sprout=part(stem,Vector3(side*.29,.29,0),Vector3(.27,1.37-abs(side)*.54,.31),"ddfaff","paint","gem")
					sprout.rotation.z=-side*.4
			3:
				for k in range(3):
					tube(stem,Vector3(k*.44,.32+k*.1,0),Vector3(.15,.74+k*.22,.15),WHITE)
					part(stem,Vector3(k*.44,.72+k*.22,0),Vector3(.69,.37,.66),"fcc6f0","light")
			4:
				for k in range(3):
					var p=Vector3(k*.33,.22+k*.09,0)
					tube(stem,p,Vector3(.48,p.y*2,.48),"563c51","felt")
					tube(stem,p+Vector3.UP*p.y,Vector3(.37,.05,.37),"ff9634","light")
			5:
				for k in range(5):
					var branch=part(stem,Vector3((k-2)*.27,.51,0),Vector3(.21,1.52,.26),"ff8164","felt")
					branch.rotation.z=(2-k)*.33
					part(branch,Vector3.UP*.48,Vector3(.86,.13,.83),"ffddd5","light")

func mask_object(node):
	if node.visible:
		node.hide()
		obscured.append(node)

func blocks(center,r,focus,eye):
	var delta=eye-focus
	var t=(center-focus).dot(delta)/maxf(.001,delta.length_squared())
	return t>.025 and center.distance_squared_to(focus+delta*minf(1.,t))<r*r

func clear_sight(focus,eye):
	var blockers=[]
	var g=game
	if g.altitude()<22 or g.menu:
		for n in g.world.nodes:
			var p=n.global_position
			if p.distance_squared_to(focus)>400: continue
			var axis=n.basis.y
			var tree=n.get_meta("tree")
			if blocks(p+axis*(1.4 if tree else .79),(.66 if tree else 1.02)*axis.length(),focus,eye) or (tree and blocks(p+axis*3.03,2.*axis.length(),focus,eye)):
				if g.mode==0 and not g.menu: blockers.append(n)
				else: mask_object(n)
			elif g.built and (g.menu or g.mode==1) and p.distance_to(g.ship.position)<(3.6 if tree else 2.8):
				if g.mode==0 and not g.menu: blockers.append(n)
				else: mask_object(n)
			elif p.distance_to(eye)<1.1:
				if g.mode==0 and not g.menu: blockers.append(n)
				else: mask_object(n)
	update_fades(blockers)
	if g.built and g.mode!=1 and not g.menu and blocks(g.ship.position+g.ship.basis.y*2.,2.04,focus,eye):
		mask_object(g.ship)
	if g.menu:
		for animal in pack:
			if animal.position.distance_to(g.ship.position)<3.3: animal.hide()
	for tile in g.station:
		if tile.has_meta("hull") and blocks(tile.position,2.49,focus,eye): mask_object(tile)
		elif tile.get_meta("type")!=0 and blocks(tile.position+tile.basis.y*1.19,1.52,focus,eye):
			mask_object(tile)

# Keep the silhouette of obstructions in view instead of hiding an entire
# resource (including its trunk) when the lens crosses the edge of a canopy.
var faded={}
func soften(node,amount):
	var meshes=[]
	for mesh in node.find_children("*","MeshInstance3D",true,false):
		var base=mesh.material_override
		if not base is StandardMaterial3D: continue
		var translucent=base.duplicate()
		translucent.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mesh.material_override=translucent
		meshes.append([mesh,base])
	faded[node]=[meshes,amount]

func update_fades(blockers):
	for n in blockers:
		if not faded.has(n): soften(n,1.)
	for n in faded.keys():
		if not is_instance_valid(n):
			faded.erase(n)
			continue
		var info=faded[n]
		var alpha=move_toward(info[1],.17 if blockers.has(n) else 1.,get_process_delta_time()*5.8)
		info[1]=alpha
		for pair in info[0]:
			if alpha==1.: pair[0].material_override=pair[1]
			else: pair[0].material_override.albedo_color.a=alpha
		if alpha==1.: faded.erase(n)
