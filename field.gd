extends "res://art.gd"

var NAMES=["Pufftail","Sunskip","Snowbell","Moonwing","Cinderhorn","Tidefin"]
const BIOMES=["Orchards","Amber mesas","Frost groves","Bloom fields","Ash gardens","Coral woods"]
var COATS=["ff8936","55d6df","aab9ff","ffc44e","ff7354","d996ff"]
var game
var species=-1
var pack=[]
var records=[]
var deposits=[0,0,0,0,0,0]
var stripe=-1
var territory=Vector3.ZERO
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
var bloom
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

# Pivots sit at the shoulders, wing roots and tail joints.
func creature(animal,id):
	var k=game.world.kind
	var variant=int(id/6)
	var fur=COATS[id]
	var accent=game.world.theme[6]
	var body=group(animal,Vector3.UP*[.49,.71,.31,.0,.66,.0][k])
	var face=group(body,[Vector3(0,.32,-.4),Vector3(0,.53,-.52),Vector3(0,.04,-.59),Vector3(0,.08,-.31),Vector3(0,.03,-.76),Vector3(0,0,-.41)][k])
	var wings=[]
	var legs_anim=[]
	var tail=[]
	var eyes=[]
	match k:
		0: # Orchard hopper
			part(body,Vector3.ZERO,Vector3(.98,.89,1.18),fur,"felt")
			part(body,Vector3(0,.18,.62),Vector3.ONE*.65,WHITE,"felt")
		1: # Two-legged mesa runner
			part(body,Vector3.ZERO,Vector3(.54,.53,1.14),fur,"felt")
			part(body,Vector3(0,.29,-.38),Vector3(.29,.68,.29),WHITE,"felt").rotation.x=-.42
			part(face,Vector3(0,-.04,-.34),Vector3(.23,.57,.23),GOLD,"paint","gem").rotation.x=-PI/2
			for j in [-1,0,1]:
				part(body,Vector3(j*.14,.15,.69),Vector3(.16,.21,1.),accent,"felt").rotation.y=.21*j
		2: # Six-legged glacier grazer
			part(body,Vector3.ZERO,Vector3(1.46,.58,1.32),WHITE,"felt")
			for j in range(7):
				var a=j*TAU/7
				part(body,Vector3(.39*sin(a),.33,.39*cos(a)),Vector3(.43,.78,.43),fur,"glass","gem").rotation.z=-.51*sin(a)
			part(body,Vector3.UP*.51,Vector3(.62,1.,.62),accent,"paint","gem")
		3: # Double-winged pollinator
			part(body,Vector3.ZERO,Vector3(.29,.38,1.22),DARK,"felt")
			for j in range(4):
				part(body,Vector3(0,0,.19*j),Vector3(.32-j*.04,.33-j*.04,.12),GOLD,"light")
		4: # Heavy plated grazer
			part(body,Vector3.ZERO,Vector3(1.32,1.14,1.87),fur,"felt")
			for j in range(4):
				part(body,Vector3(0,.38,.38*j-.57),Vector3(1.19,.59,.64),DARK,"rock","gem")
			part(face,Vector3(0,-.13,-.29),Vector3(.84,.42,.55),DARK,"felt")
		5: # Ribbon ray
			part(body,Vector3.ZERO,Vector3(1.32,.36,1.48),fur,"glass")
			var joint=group(body,Vector3.BACK*.49)
			for j in range(6):
				tail.append(joint)
				part(joint,Vector3.BACK*.14,Vector3(.19-.019*j,.14,.34),accent if j<5 else ICE,"paint" if j<5 else "light")
				joint=group(joint,Vector3.BACK*.27)
	var width=[1.03,.51,.66,.49,1.,.93][k]
	var height=[.87,.47,.34,.44,.82,.29][k]
	part(face,Vector3.ZERO,Vector3(width,height,width*.83),fur,"felt")
	for side in [-1,1]:
		var eye=group(face,Vector3(width*.255*side,.037,-width*.35))
		eyes.append(eye)
		part(eye,Vector3.ZERO,Vector3(.15,.18,.12),DARK,"glass")
		part(eye,Vector3(-.025,.038,-.056),Vector3.ONE*.047,WHITE,"light")
		if k in [0,3,4]:
			var tip=group(face,Vector3(side*width*.32,height*.32,0))
			tip.rotation.z=-side*(.87 if k==4 else .36)
			part(tip,Vector3.UP*.32,Vector3(.046 if k==3 else .27,.75,.2),GOLD if k==4 else fur,"felt","gem" if k==4 else "ball")
			if k==3: part(tip,Vector3.UP*.65,Vector3.ONE*.12,ICE,"light")
		if k in [3,5]:
			var wing=group(body,Vector3(side*.13,0,0))
			wings.append(wing)
			for j in range(2 if k==3 else 5):
				var length=(1.37-.36*j) if k==3 else 1.9-.29*j
				var fin=part(wing,Vector3(side*length*.48,0,-.21+j*(.59 if k==3 else .21)),Vector3(length,.11,.82 if k==3 else .41),accent if j%2 else fur,"felt")
				fin.rotation.y=side*(.32-j*.51 if k==3 else -.23)
				part(fin,Vector3(side*.26,.44,0),Vector3(.21,.37,.39),WHITE,"light")
		for j in range([2,1,3,0,2,0][k]):
			var leg=group(body,Vector3(side*[.28,.16,.59,0,.45,0][k],0,(j-([2,1,3,0,2,0][k]-1)*.5)*(.37 if k==2 else .76)))
			legs_anim.append(leg)
			var h=body.position.y
			var thickness=[.28,.11,.19,0,.34,0][k]
			part(leg,Vector3.DOWN*h*.46,Vector3(thickness,h,thickness),DARK,"felt")
			part(leg,Vector3(0,-h+.075,-.08),Vector3(thickness+.06,.18,.37),GOLD if k==1 else WHITE,"felt")
	# Each sector evolves a different display structure.
	var crest=group(face,Vector3.UP*height*.43)
	match variant:
		1:
			for j in range(-3,4):
				var plume=group(crest)
				plume.rotation.z=j*.43
				part(plume,Vector3.UP*.24,Vector3(.18,.51,.08),accent,"felt")
		2:
			for j in [-1,1]:
				part(crest,Vector3(j*.11,.42,0),Vector3(.16,1.,.16),accent,"glass","gem")
		3:
			for j in range(5):
				part(crest,Vector3(0,.19,.17*j),Vector3(.17,.61,.33),accent,"felt").rotation.x=.74
		4:
			for j in range(-2,3):
				part(body,Vector3(j*.13,.23,.44),Vector3(.16,.18,1.4),accent,"paint","gem").rotation.y=j*.5
		5:
			part(crest,Vector3.UP*.24,Vector3(.052,.54,.052),DARK).rotation.x=-.5
			part(crest,Vector3(0,.49,-.14),Vector3.ONE*.27,accent,"light")
	animal.set_meta("rig",[body,face,crest,legs_anim,eyes,wings,tail])

func wildlife(id):
	for animal in pack: animal.queue_free()
	pack.clear()
	nearby=null
	species=id
	biome=BIOMES[game.world.kind]
	flora(id)
	refresh_territory(id)

func refresh_territory(id):
	var local_sites=[Vector3.UP]
	var count=roundi(game.world.radius*game.world.radius*.012)
	for i in range(count):
		var point=site(i,count)
		if point.distance_to(game.radial())*game.world.radius<75: local_sites.append(point)
	territory=game.pos
	for j in range(4+local_sites.size()):
		var home=local_sites[maxi(0,j-4)]
		var animal
		if j<pack.size():
			animal=pack[j]
			if animal.get_meta("home")==home: continue
			if animal.has_meta("placed"): animal.remove_meta("placed")
		else:
			animal=group(self)
			creature(animal,id)
			pack.append(animal)
		var basis=Basis(Quaternion(Vector3.UP,home))
		animal.set_meta("home",home)
		animal.set_meta("axis",basis.x)
		animal.set_meta("forward",-basis.z)
		animal.set_meta("fed",-10.)
		animal.set_meta("calling",-10.)
		animal.scale=Vector3.ONE*(1. if j==0 else .68+.08*(j%5))
	while pack.size()>4+local_sites.size(): pack.pop_back().queue_free()

func update_animals():
	var g=game
	var active=g.altitude()<26
	if active and (species!=g.worlds.find(g.world) or pack.is_empty()):
		wildlife(g.worlds.find(g.world))
	elif active and territory.distance_to(g.pos)>36.:
		refresh_territory(species)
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
		var k=g.world.kind
		var t=g.clock+j*3.76
		var right=n.get_meta("axis")
		var fwd=n.get_meta("forward")
		var u=t*[.34,1.42,.21,.51,.28,.43][k]
		var offset=right*(1.6*sin(u)+[-1.55,6.,-7.,4.,-5.][j%5])+fwd*(1.25*cos(u)+[1.8,4.,7.,-7.,-4.][j%5])
		if k==4: offset+=fwd*maxf(0.,sin(u*3.))*1.8
		if k==2: offset+=right*sin(t*.18)*1.2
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
		var flying=k in [3,5]
		var hop=maxf(0,sin(t*4.8))
		var fed=g.clock-n.get_meta("fed")<2
		var lift=[.23*hop,.1*absf(sin(t*6)),.02*sin(t*4),1.38+.35*sin(t*3),.035*hop,1.1+.32*sin(t*1.7)][k]
		n.position=anchor+d*lift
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
			if flying:
				var sweep=.3+.8*sin(t*10.) if k==3 else .32*sin(t*2.8)
				rig[5][i].rotation.z=(2*i-1)*sweep
		rig[2].rotation.z=.13*sin(t*2.)
		for i in range(rig[3].size()):
			var gait=[.21,.74,.28,0.,.31,0.][k]
			rig[3][i].rotation.x=gait*sin(t*(12. if k==1 else 4.8)+PI*(i+i/3))
		for i in range(rig[6].size()):
			rig[6][i].rotation.y=.29*sin(t*3-i*.59)
		if dist<best and g.mode==0:
			nearby=n
			best=dist

func has_trait(kind):
	return game.world.kind==kind and game.world.index in records

func specialty(page):
	return int(game.world.index/6)==page and game.world.index in records

func feed():
	if not nearby:
		game.say("Approach a creature within 4.6 m")
		return
	if species in records:
		game.say(NAMES[species]+"   /   "+game.Atlas.benefit(species))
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
	game.say(NAMES[species]+"   /   "+game.Atlas.benefit(species))
	game.fx.play("reply"+str(game.world.kind),-9.,1.,"Wildlife",nearby.position)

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
	bloom=null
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
	return (1.35+.12*(cave_seed%6))*sin(z*(.31+.038*(cave_seed%6)))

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

	bloom=preload("res://bloom.gd").new()
	space.add_child(bloom)
	bloom.plant(self)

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
			var amount=6 if specialty(5) else 4
			game.bag[game.world.kind+2]+=amount
			if id<6 and id not in game.expedition.surveyed: game.expedition.surveyed.append(id)
			game.say("+%d "%amount+game.world.theme[1])
			game.fx.play("shatter"+str(game.world.kind))
			game.burst(n.global_position+space.basis.y,game.world.theme[5])
			return
	if deposits[id]==7:
		game.say("Rest beside the Lantern Bloom" if not bloom.resting else "Lantern Bloom   /   Restoring life")
	else:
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
		local_pos.z=maxf(local_pos.z,bloom.position.z+1.28)
		var was_resting=bloom.resting
		bloom.animate(dt,deposits[cave_seed],local_pos)
		if bloom.resting:
			if not was_resting: game.fx.play("reply"+str(game.world.kind),-14.)
			game.life=minf(100.,game.life+dt*9.)
		else:
			game.life-=dt*(.5 if specialty(3) else 1.)*(.48 if game.mods[1] else .96)*(.5 if game.expedition.finished and not game.fast_relay else 1.)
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

		match game.world.kind:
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
