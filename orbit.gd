extends "res://art.gd"
const TYPES=["Airlock","Greenhouse","Power plant","Observatory","Junction","Fabricator"]
const USES=["Enter the station and refill air","Grow fruit for the crew","Reduce suit drain","Track the next planet","Extend the pressure tunnels","Turn wood and clay into copper"]
const COST=[1,2,3,2,1,3]
const ACCENT=["fc593b","50bb86","ffab29","54b6db","7692bd","e77e53"]
const AXES=[Vector3.FORWARD,Vector3.LEFT,Vector3.BACK,Vector3.RIGHT]
var g
var editing=false
var choice=0
var port=0
var preview
var coupling
var torch
var projects=[]
var room
var interior
var feet=Vector3.ZERO
var yaw=0.
var tilt=-.09
var work
var beam
var tip
var spark=0.
var hologram=ShaderMaterial.new()
var invalid=ShaderMaterial.new()
var anchor
func setup(game):
	g=game
	hologram.shader=preload("res://blueprint.gdshader")
	invalid.shader=hologram.shader
	invalid.set_shader_parameter("tint",Color("ff5239"))
	beam=tube(self,Vector3.ZERO,Vector3.ONE,ICE,"light")
	tip=part(self,Vector3.ZERO,Vector3.ONE*.17,WHITE,"light")
	beam.hide()
	tip.hide()

func equip():
	torch=group(g.arm,Vector3(.05,-.48,-.65))
	torch.rotation.x=.91
	box(torch,Vector3.ZERO,Vector3(.29,.44,.43),GOLD)
	box(torch,Vector3(.145,0,0),Vector3(.031,.19,.24),DARK)
	for j in range(3): box(torch,Vector3(.165,0,(j-1)*.061),Vector3(.012,.107,.028),ICE,"light")
	tube(torch,Vector3(0,-.22,0),Vector3(.21,.28,.21),DARK)
	rim(torch,-.32,.11,.023,ICE,true)
	torch.hide()

func modules():
	return g.station.filter(func(n):return n.has_meta("hull"))

func nearest(pos,limit=5.6):
	return g.expedition.nearest(pos,limit,modules())

func linked(n,i):
	return nearest(n.transform*(AXES[i]*6.),.09)

func collar(parent,z,r,color):
	var ring=group(parent,Vector3(0,0,-z))
	ring.rotation.x=-PI/2
	rim(ring,0,r,.073,color)
	return ring

func exterior(n,k):
	var color=ACCENT[k]
	var radius=[1.93,2.14,1.78,2.08,1.47,2.][k]
	var pod=group(n)
	pod.set_meta("stage",1)
	shell(pod,[[-1.94,0],[-1.91,.98],[-1.66,radius*.88],[-1.34,radius],[.84,radius],[1.22,radius*.94],[1.45,radius*.76],[1.5,0]],WHITE)
	tube(pod,Vector3(0,-.7,0),Vector3(radius*2+.025,.5,radius*2+.025),color)
	for y in [-1.32,-.98,.83]:
		rim(pod,y,radius,.066,DARK)
	for i in range(4):
		var side=group(pod)
		side.rotation.y=i*PI/2
		var pane=group(side)
		pane.rotation.y=PI/4
		box(pane,Vector3(0,.19,-radius+.05),Vector3(.97,.86,.19),DARK)
		box(pane,Vector3(0,.19,-radius-.051),Vector3(.81,.69,.078),"2184ac","glass")
		box(pane,Vector3(0,.41,-radius-.094),Vector3(.53,.035,.016),ICE,"light")
		var lock=collar(side,radius+.095,.74,WHITE)
		tube(lock,Vector3.ZERO,Vector3(1.64,.28,1.64),DARK)
		rim(lock,.15,.657,.043,color)
		rim(lock,.166,.53,.021,ICE,true)
		tube(lock,Vector3.UP*.148,Vector3(.88,.056,.88),"336088","alloy")
		box(lock,Vector3(0,.19,0),Vector3(.38,.044,.068),GOLD)
	var roof=group(n)
	roof.set_meta("stage",2)
	rim(roof,1.35,radius*.84,.107,color)
	if k in [1,3]:
		part(roof,Vector3.UP*1.34,Vector3(radius*1.58,2.59,radius*1.58),"48c6b4" if k==1 else "3390c8","glass")
		for i in range(3):
			var bow=rim(roof,1.38,1.31,.047,WHITE)
			bow.scale.x=radius*.8/1.31
			bow.rotation=Vector3(PI/2,i*PI/3,0)
		tube(roof,Vector3.UP*2.64,Vector3(.55,.12,.55),color)
	else:
		tube(roof,Vector3.UP*1.53,Vector3(radius*1.37,.28,radius*1.37),DARK)
		rim(roof,1.65,radius*.58,.047,ICE,true)
		if k==2:
			tube(roof,Vector3.UP*2.05,Vector3(.28,1.18,.28),GOLD)
			for side in [-1,1]:
				var wing=group(roof,Vector3(side*1.36,2.55,0))
				wing.rotation.x=.38
				box(wing,Vector3.ZERO,Vector3(2.54,.15,3.96),WHITE)
				for j in range(6):
					for x in [-1,1]:
						box(wing,Vector3(.588*x,.098,(j-2.5)*.617),Vector3(1.125,.065,.559),"4459ae","glass")
				box(wing,Vector3(0,-.103,0),Vector3(2.36,.066,3.69),"324c93","glass")
		else:
			for i in [-1,1]:
				tube(roof,Vector3(.64*i,1.97,0),Vector3(.069,.89,.069),DARK)
				part(roof,Vector3(.64*i,2.42,0),Vector3.ONE*.15,RED,"light")
	var frame=group(n)
	frame.set_meta("stage",0)
	for y in [-1.19,.73]: rim(frame,y,radius,.049,GOLD)
	for i in range(8):
		var a=i*PI/4+.39
		tube(frame,Vector3(radius*cos(a),-.22,radius*sin(a)),Vector3(.11,2.07,.11),color)

func refresh():
	for n in modules():
		if n.has_meta("pipes"): n.get_meta("pipes").queue_free()
		var pipes=group(n)
		n.set_meta("pipes",pipes)
		for i in [0,1]:
			if not linked(n,i): continue
			var port_node=group(pipes)
			port_node.rotation.y=i*PI/2
			var barrel=collar(port_node,3.,1.11,GOLD)
			tube(barrel,Vector3.ZERO,Vector3(2.18,3.4,2.18),WHITE)
			for y in [-.69,-.5,.5,.69]: rim(barrel,y,1.09,.085,DARK)
			for y in [-.34,.34]: rim(barrel,y,1.11,.038,ICE,true)
	g.expedition.refresh(g.station,g.worlds)

func add_module(t,k):
	var n=group(g)
	n.transform=t
	n.set_meta("hull",true)
	n.set_meta("type",k)
	g.station.append(n)
	exterior(n,k)
	return n

func tint(n,mat):
	for mesh in n.find_children("*","MeshInstance3D",true,false):
		if not mesh.has_meta("base"): mesh.set_meta("base",mesh.material_override)
		mesh.material_override=mat if mat else mesh.get_meta("base")
		mesh.cast_shadow=0 if mat else 1

func project(t,k,value=0.):
	var n=group(self)
	n.transform=t
	n.set_meta("type",k)
	n.set_meta("progress",value)
	exterior(n,k)
	for stage in n.get_children():
		tint(stage,null if value>=(stage.get_meta("stage")+1)*.33 else hologram)
	projects.append(n)
	return n

func location():
	if anchor: return Transform3D(anchor.basis,anchor.transform*(AXES[port]*6.))
	return Transform3D(g.frame,g.pos-g.frame.z*7.)

func blocked(t):
	if not g.expedition.orbital(t.origin,g.worlds): return "Move higher into orbit"
	if g.built and Geometry3D.get_closest_point_to_segment(t.origin,g.ship.position,g.ship.position+g.ship.basis.y*4.).distance_to(t.origin)<4.: return "Move clear of the ship"
	if g.expedition.nearest(t.origin,5.95,g.station+projects): return "Port occupied"
	return ""

func cycle(step):
	choice=posmod(choice+step,TYPES.size())
	if preview: preview.queue_free()
	preview=group(self)
	exterior(preview,choice)
	if anchor:
		coupling=group(preview)
		var pipe=collar(coupling,3.,1.09,WHITE)
		tube(pipe,Vector3.ZERO,Vector3(2.12,3.45,2.12),WHITE)
		for y in [-.61,.61]: rim(pipe,y,1.11,.084,WHITE)
	g.fx.play("panel")
	update_plan()

func update_plan():
	preview.transform=location()
	if anchor: coupling.rotation.y=PI+port*PI/2
	var mat=invalid if blocked(preview.transform)!="" else hologram
	if preview.get_meta("shade",0)!=mat.get_instance_id():
		tint(preview,mat)
		preview.set_meta("shade",mat.get_instance_id())
	var focus=preview.position
	if anchor: focus=focus.lerp(anchor.position,.42)
	var b=preview.basis
	var eye=focus+b*Vector3(7,9,13)
	g.cam.transform=Transform3D(Basis.looking_at(eye.direction_to(focus),b.y),eye)
	g.cam.near=.11

func start():
	if editing or g.mode!=2: return
	if not g.expedition.orbital(g.pos,g.worlds):
		g.say("Climb above 18 m first")
		return
	stop_tool()
	g.speed=Vector3.ZERO
	g.field.restore_sight()
	clear_sparks()
	anchor=room if room else nearest(g.pos,10.)
	port=0
	if anchor:
		for i in range(4):
			port=i
			if blocked(location())=="": break
	if room:
		interior.hide()
		for n in modules()+projects: n.show()
	editing=true
	g.timer=0
	cycle(0)

func close():
	editing=false
	if preview: preview.queue_free()
	preview=null
	if room:
		for n in modules()+projects: n.hide()
		interior.show()
		walk(0,Vector3.ZERO)
	else: g.render_view()

func command(k):
	match k:
		KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6: cycle(k-KEY_1-choice)
		KEY_LEFT,KEY_A: cycle(-1)
		KEY_RIGHT,KEY_D: cycle(1)
		KEY_UP,KEY_W,KEY_DOWN,KEY_S:
			port=posmod(port+(1 if k in [KEY_UP,KEY_W] else -1),4)
			update_plan()
		KEY_B,KEY_ENTER:
			if blocked(location())!="": return
			project(location(),choice)
			g.fx.play("scan")
			close()
			g.say("Exit to weld the hull" if room else "Fly to the hologram to weld")
		KEY_ESCAPE: close()

func clear_sparks():
	for bit in get_tree().get_nodes_in_group("weld_flash"): bit.queue_free()

func stop_tool():
	if torch: torch.hide()
	beam.hide()
	tip.hide()
	work=null

func tool(dt,held):
	stop_tool()
	if g.mode!=2 or g.menu: return
	work=g.expedition.nearest(g.pos,5.45,projects)
	if not work or not held: return
	var k=work.get_meta("type")
	var p=work.get_meta("progress")
	var cost=COST[k]
	if p==0.:
		if g.bag[0]<cost or g.bag[1]<cost:
			g.say("Need %d wood and %d clay"%[cost,cost])
			return
		g.bag[0]-=cost
		g.bag[1]-=cost
	if not torch: equip()
	torch.show()
	var aim=g.pos.direction_to(work.position)
	if absf(aim.dot(g.frame.y))<.98: g.actor.basis=Basis.looking_at(aim,g.frame.y)
	g.arm.rotation.x=.59
	var a=torch.to_global(Vector3.DOWN*.34)
	var b=work.position+work.position.direction_to(a)*1.86+work.basis.y*.28*sin(g.clock*9.)
	var axis=b-a
	beam.position=(a+b)*.5
	beam.quaternion=Quaternion(Vector3.UP,axis.normalized())
	beam.scale=Vector3(.043,axis.length(),.043)
	tip.position=b
	beam.show()
	tip.show()
	spark-=dt
	if spark<=0:
		g.burst(b,GOLD,true)
		g.fx.play("plating1",-18.,randf_range(1.,1.5))
		spark=.26
	var next=p+dt*.29
	for stage in work.get_children():
		var cut=(stage.get_meta("stage")+1)*.33
		if p<cut and next>=cut: tint(stage,null)
	work.set_meta("progress",next)
	if next>=1:
		add_module(work.transform,k)
		projects.erase(work)
		work.queue_free()
		stop_tool()
		refresh()
		g.fx.play("build")
		g.say(TYPES[k]+" sealed")

func scrap(selected=null):
	var n=selected if selected else g.expedition.nearest(g.pos,5.5,projects)
	if not n: return false
	if n.get_meta("progress")>0:
		var cost=COST[n.get_meta("type")]
		g.bag[0]+=cost
		g.bag[1]+=cost
	projects.erase(n)
	n.queue_free()
	stop_tool()
	g.say("Plan removed")
	return true

func furnish(n):
	var k=n.get_meta("type")
	var shell_root=group(interior)
	shell_root.transform=n.transform
	var color=ACCENT[k]
	tube(shell_root,Vector3.DOWN*.106,Vector3(5.67,.21,5.67),DARK)
	tube(shell_root,Vector3.UP*.006,Vector3(5.36,.025,5.36),"557588","alloy")
	for r in [1.91,2.15]: rim(shell_root,.026,r,.022,color,true)
	if k in [1,3]:
		for j in range(3):
			var brace=group(shell_root,Vector3.UP*3.15)
			brace.rotation.y=j*PI/3
			var arc=group(brace)
			for segment in range(10):
				var angle=PI*(segment+.5)/10
				box(arc,Vector3(cos(angle)*2.29,sin(angle)*2.29,0),Vector3(.76,.095,.11),WHITE).rotation.z=angle+PI/2
		part(shell_root,Vector3.UP*5.42,Vector3(.79,.15,.79),GOLD)
	else:
		tube(shell_root,Vector3.UP*3.37,Vector3(5.75,.24,5.75),DARK)
		tube(shell_root,Vector3.UP*3.24,Vector3(2.17,.06,2.17),WHITE,"light")
	rim(shell_root,3.18,2.28,.094,WHITE)
	rim(shell_root,3.12,2.12,.024,ICE,true)
	g.field.glow(shell_root,Vector3(0,2.87,0),"ffe0b4",.54,4.6)
	for i in range(4):
		var wall=group(shell_root)
		wall.rotation.y=i*PI/2
		var neighbor=linked(n,i)
		var bay=group(wall)
		bay.rotation.y=PI/4
		box(bay,Vector3(0,.43,-2.34),Vector3(2.23,.88,.25),WHITE)
		box(bay,Vector3(0,.87,-2.27),Vector3(2.19,.12,.39),color)
		box(bay,Vector3(0,2.99,-2.35),Vector3(2.17,.62,.26),DARK)
		box(bay,Vector3(0,2.69,-2.21),Vector3(1.87,.041,.048),ICE,"light")
		if k==1:
			for j in range(4):
				var x=(j-1.5)*.39
				tube(bay,Vector3(x,1.06,-2.18),Vector3(.35,.31,.35),"c56a44")
				for d in [-1,1]:
					part(bay,Vector3(x+.094*d,1.31,-2.17),Vector3(.2,.56,.18),"5bc176","felt").rotation.z=-d*.53
				part(bay,Vector3(x,1.53,-2.17),Vector3.ONE*.23,RED)
		elif k!=3:
			box(bay,Vector3(0,1.15,-2.19),Vector3(1.52,.51,.22),DARK)
			dial(bay,Vector3(.46,1.15,-2.068),.193,"AIR").rotation.z=-1.6
			for j in range(9):
				box(bay,Vector3(-.56+j*.078,1.14,-2.069),Vector3(.049,.09+(j*7%5)*.056,.033),GOLD if j>6 else ICE,"light")
		for side in [-1,1]:
			box(wall,Vector3(side*.966,1.58,-2.38),Vector3(.27,3.32,.37),DARK)
			box(wall,Vector3(side*.946,1.51,-2.178),Vector3(.069,2.58,.042),color,"light")
		box(wall,Vector3(0,2.91,-2.39),Vector3(1.92,.73,.41),DARK)
		var nameplate=TYPES[neighbor.get_meta("type")] if neighbor else "EVA"
		lettering(wall,Vector3(0,2.87,-2.168),nameplate.to_upper(),.00328)
		if neighbor:
			box(wall,Vector3(0,-.038,-2.57),Vector3(1.85,.14,.86),"617d92")
			box(wall,Vector3(0,2.69,-2.7),Vector3(1.93,.24,.6),WHITE)
			for side in [-1,1]:
				box(wall,Vector3(.94*side,1.28,-2.72),Vector3(.24,2.72,.56),WHITE)
				box(wall,Vector3(.69*side,.048,-2.56),Vector3(.049,.021,.83),GOLD,"light")
		else:
			box(wall,Vector3(0,1.3,-2.4),Vector3(1.79,2.68,.17),WHITE)
			box(wall,Vector3(0,1.27,-2.28),Vector3(1.46,2.36,.13),color)
			var window=collar(wall,2.18,.47,DARK)
			window.position.y=1.53
			part(window,Vector3.ZERO,Vector3(.86,.18,.86),"1b526e","glass")
			box(wall,Vector3(0,.69,-2.18),Vector3(.5,.11,.11),DARK)

func enter(n):
	if not n: return
	stop_tool()
	g.field.restore_sight()
	clear_sparks()
	g.actor.hide()
	g.ship.visible=g.ship.position.distance_to(n.position)>4.6
	g.speed=Vector3.ZERO
	g.timer=0
	room=n
	interior=group(self)
	feet=n.position
	yaw=0.
	for node in modules():
		node.hide()
		furnish(node)
	for node in projects: node.hide()
	g.fx.play("hatch")
	walk(0.,Vector3.ZERO)

func walk(dt,move):
	var b=room.basis*Basis(Vector3.UP,yaw)
	var point=feet+b*move*dt*3.72
	var v=room.to_local(point)
	v.y=0
	var passable=false
	for i in range(4):
		var along=v.dot(AXES[i])
		if along>1.68 and absf(v.dot(AXES[(i+1)%4]))<.56:
			var next=linked(room,i)
			if next:
				passable=true
				if along>3.: room=next
				break
	feet=point if passable else room.transform*v.limit_length(1.82)
	g.life=minf(100.,g.life+dt*10.)
	g.cam.near=.045
	g.cam.transform=Transform3D(b*Basis(Vector3.RIGHT,tilt),feet+room.basis.y*1.59)

func use():
	match room.get_meta("type"):
		1:
			if g.field.crop_time<=0:
				g.fruit+=2
				g.field.crop_time=90.
				g.say("Picked two fruit")
				g.fx.play("fruit")
			else: g.say("Fruit ready in %d s"%ceili(g.field.crop_time))
		3:
			g.destination=(g.destination+1)%g.worlds.size()
			g.beacon=-1
			g.say("Tracking "+g.THEMES[g.destination][0])
		5:
			if g.bag[0]>0 and g.bag[1]>0:
				g.bag[0]-=1
				g.bag[1]-=1
				g.bag[2]+=1
				g.fx.play("build")
				g.say("Fabricated copper")
			else: g.say("Bring one wood and one clay")
		_: start()

func leave():
	if not room: return
	interior.queue_free()
	for node in modules()+projects: node.show()
	var exit_axis=Vector3.DOWN
	var best=-2.
	for i in range(4):
		if linked(room,i): continue
		var score=AXES[i].dot(Vector3.FORWARD.rotated(Vector3.UP,yaw))
		if score>best:
			exit_axis=AXES[i]
			best=score
	g.pos=room.transform*(exit_axis*4.)
	g.frame=room.basis*Basis.looking_at(-exit_axis,Vector3.BACK if exit_axis==Vector3.DOWN else Vector3.UP)
	room=null
	g.fx.play("hatch")
	g.render_view()

# Check the swept segment so even boosted ships stop before a pressure hull.
func sweep(previous):
	var suit=g.mode==2
	var offset=g.frame.y*.82 if suit else -g.frame.z*1.88
	var p0=previous+offset
	var p1=g.pos+offset
	if p0.is_equal_approx(p1): return
	for n in g.station+projects:
		if not (n.has_meta("hull") or n.has_meta("progress")): continue
		var radius=2.91 if suit else 5.18
		if n.get_meta("type")==2 and n.to_local(p1).y>1.65: radius+=.91
		var delta=p0-n.position
		if delta.length()>radius+(p1-p0).length(): continue
		if delta.dot(p1-p0)>=0.: continue
		var closest=Geometry3D.get_closest_point_to_segment(n.position,p0,p1)
		if closest.distance_to(n.position)<radius:
			var normal=delta.normalized()
			g.speed=g.speed.slide(normal) if suit else Vector3.ZERO
			g.pos=previous+(p1-p0).slide(normal) if suit else previous
			return
