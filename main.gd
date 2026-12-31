extends "res://art.gd"
const Atlas=preload("res://atlas.gd")
var THEMES=[
	["Pippin","Copper","269763","c1d749","058463","ff8a42","56c9ff"],
	["Sorbet","Cobalt","d95452","ffa84d","fa7e59","4fcbff","ffa791"],
	["Cirrus","Frost","599fc9","dafff6","507bd1","91ffff","6a9dff"],
	["Lyric","Prism","8249b6","ff8dbc","da4985","ffe94a","c69fff"],
	["Ember","Titanium","713e52","db7344","ffb042","b0bbff","ed7974"],
	["Tide","Opal","176984","49c5c1","643ec2","ff9adf","7ff4ed"]]
const OLD_CENTERS=[Vector3.ZERO,Vector3(33,62,-214),Vector3(-218,97,-87),Vector3(440,320,-2140),Vector3(190,400,-2020),Vector3(513,255,-1880)]
# Compressed navigation coordinates, in metres. Each spiral contains three ports.
var CENTERS=[Vector3.ZERO,Vector3(680,390,-1670),Vector3(-2120,510,-760),
	Vector3(20300,1860,-9300),Vector3(18800,2270,-11340),Vector3(21900,1450,-10800)]
const PALETTE=["fff3da","17babc","ffbb22","fe5941","8969ff","244462"]
const PLANET=preload("res://planet.gd")
var field=preload("res://field.gd").new()
var orbit=preload("res://orbit.gd").new()
var handheld=OS.get_cmdline_user_args().has("deck")
var pad=preload("res://gamepad.gd").new()
var worlds=[]
var galaxies=[]
var fx
var cabin=preload("res://cabin.gd").new()
var world
var actor
var ship
var jet
var cam
var sky_mat
var hud
var pos=Vector3.UP*36
var frame=Basis.IDENTITY
var pitch=-.20
var speed=Vector3.ZERO
var mode=0 # foot, flight, EVA
var launched=false
var built=false
var clock=0.
var step=0.
var swing=0.
var jump=0.
var life=100.
var fruit=2
var bag=[0,0,0,0,0,0,0,0]
var target
var destination=1
var note=""
var timer=0.
var menu=false
var paused=false
var paint=0
var trim=3
var style=0
var mods=[false,false,false]
const Archive=preload("res://archive.gd")
var fast_relay=false
var scanner_target
var scan_time=0.
var pulse
var station=[]
var expedition=preload("res://expedition.gd").new()
var rotor
var relay_deck
var tile=0
var builder=preload("res://builder.gd").new()
var visited=[0]
var beacon=-1
var test=OS.get_cmdline_user_args().has("test")
var shots=OS.get_cmdline_user_args().has("shots")

func _ready():
	get_tree().auto_accept_quit=false
	fx=preload("res://effects.gd").new()
	add_child(fx)
	galaxies=[galaxy(Vector3(-580,-350,-920),"53c9ff"),galaxy(Vector3(20200,1550,-10400),"ce88ff")]
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	sky_mat=ShaderMaterial.new()
	sky_mat.shader=load("res://sky.gdshader")
	sky_mat.set_shader_parameter("cosmos",preload("res://visual/cosmos.png"))
	env.sky.radiance_size=Sky.RADIANCE_SIZE_64
	env.sky.process_mode=Sky.PROCESS_MODE_REALTIME
	env.sky.sky_material=sky_mat
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("c5d9ff")
	env.ambient_light_energy=.37
	env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	get_viewport().world_3d.environment=env
	var sun=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-39,-54,0)
	sun.light_color=Color("fff1d8")
	sun.light_energy=.68
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=62.
	sun.shadow_blur=1.75
	sun.shadow_bias=.045
	sun.shadow_normal_bias=1.2
	sun.directional_shadow_blend_splits=true
	sun.directional_shadow_split_1=.12
	sun.directional_shadow_split_2=.31
	sun.directional_shadow_split_3=.57
	var kicker=DirectionalLight3D.new()
	add_child(kicker)
	kicker.rotation_degrees=Vector3(-26,145,0)
	kicker.light_color=Color("ffdb98")
	kicker.light_energy=.225
	var fill=DirectionalLight3D.new()
	add_child(fill)
	fill.rotation_degrees=Vector3(37,150,0)
	fill.light_color=Color("aedaff")
	fill.light_energy=.22
	Atlas.populate(self)
	for i in range(CENTERS.size()):
		var w=PLANET.new()
		add_child(w)
		w.position=CENTERS[i]
		w.setup(self,THEMES[i],i)
		worlds.append(w)
	world=worlds[0]
	pos=world.surface(Vector3.UP)
	add_child(field)
	field.setup(self)
	add_child(cabin)
	cabin.setup(self)
	add_child(orbit)
	orbit.setup(self)
	pad.setup(self)
	if handheld:
		# Keep presentation evenly spaced on 60 Hz LCD and 90 Hz OLED panels.
		var hz=DisplayServer.screen_get_refresh_rate()
		Engine.max_fps=roundi(hz/ceilf(hz/46.)) if hz>=30 else 40
		sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		sun.directional_shadow_split_1=.31
		get_viewport().msaa_3d=Viewport.MSAA_2X
		sun.directional_shadow_max_distance=32.
	actor=group(self)
	explorer(actor)
	ship=group(self)
	redesign()
	ship.hide()
	cam=Camera3D.new()
	add_child(cam)
	cam.far=34000
	cam.near=.095
	var grade=ColorRect.new()
	add_child(grade)
	grade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	grade.material=ShaderMaterial.new()
	grade.material.shader=preload("res://visual/grade.gdshader")
	cam.fov=61
	hud=preload("res://hud.gd").new()
	add_child(hud)
	pulse=luminous_ring(self,1,ICE)
	pulse.hide()
	builder.setup(self)
	if not test and not shots: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if OS.get_cmdline_user_args().has("voyage"):
		SAVE="user://voyage-test.save"
		check_voyage.call_deferred()
	elif OS.get_cmdline_user_args().has("wild"):
		SAVE="user://wild-test.save"
		check_wild.call_deferred()
	elif OS.get_cmdline_user_args().has("relay"):
		SAVE="user://relay-test.save"
		check_relay.call_deferred()
	elif test or shots: run_checks.call_deferred()

func redesign():
	for n in ship.get_children(): ship.remove_child(n); n.queue_free()
	jet=ship_model(ship,PALETTE[paint],PALETTE[trim],style,mods[0])
	field.decorate()

func say(s):
	note=s
	timer=2.6

func key(k): return Input.is_key_pressed(k) or pad.held(k)
func nearship(): return built and pos.distance_to(ship.position)<6
func altitude(): return pos.distance_to(world.position)-world.radius
func radial(): return world.position.direction_to(pos)
func facing(): return frame*Basis(Vector3.RIGHT,pitch)
func align_up(up):
	frame=(Basis(Quaternion(frame.y,up))*frame).orthonormalized()

func _input(e):
	if pad.event(e): return
	if e is InputEventKey and e.pressed and not e.echo:
		var k=e.keycode
		if paused:
			pad.paused_input(k)
			return
		if builder.state!=builder.OFF:
			builder.command(k)
			return
		if orbit.editing:
			if k==KEY_Y and not orbit.room: builder.removal()
			else: orbit.command(k)
			return
		if k==KEY_M:
			hud.mixer=!hud.mixer
			if not hud.mixer: fx.config.save("user://mix.cfg")
			return
		if hud.mixer:
			if k==KEY_ESCAPE:
				hud.mixer=false
				fx.config.save("user://mix.cfg")
			else: hud.mix_input(k)
			return
		if cabin.active and not paused and k==KEY_ESCAPE and (cabin.hold_open or cabin.bench_open):
			cabin.button(k)
			return
		if k==KEY_ESCAPE:
			if hud.chart or hud.help:
				hud.chart=false
				hud.help=false
				return
			if menu: menu=false
			else:
				pad.selection=0
				paused=true
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
			return
		if hud.help and k==KEY_H:
			hud.help=false
			return
		if not hud.help and not hud.chart and k==KEY_H:
			hud.help=true
			return
		if hud.help: return
		if orbit.room:
			if k==KEY_Z: orbit.leave()
			if k==KEY_B: orbit.start()
			if k==KEY_E: orbit.use()
			return
		if cabin.active:
			cabin.button(k)
			return
		if hud.chart and k in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT]:
			beacon=-1
			var delta={KEY_UP:-6,KEY_DOWN:6,KEY_LEFT:-1,KEY_RIGHT:1}
			destination=posmod(destination+delta[k],worlds.size())
			return
		if (hud.chart or hud.help) and k not in [KEY_G,KEY_TAB,KEY_I,KEY_H]: return
		if field.current_room!="":
			if k==KEY_Z: field.leave()
			if k==KEY_E: field.use_room()
			if k==KEY_Q and fruit>0:
				life=minf(100,life+(55 if field.specialty(4) else 35))
				fruit-=1
				fx.play("fruit")
			return
		if cabin.cruising and k in [KEY_E,KEY_C]: cabin.brake("Holding position")
		if k==KEY_C and built and (nearship() or mode==1):
			menu=!menu
			hud.chart=false
			hud.help=false
			speed=Vector3.ZERO
			return
		if menu:
			customize(k)
			return
		match k:
			KEY_SPACE:
				if mode==0 and jump==0:
					jump=7.4 if field.has_trait(3) else 5.5
					fx.play("jump",-17.)
				elif mode==0 and cabin.installed[0] and not cabin.used_jump:
					jump=7.
					cabin.used_jump=true
					fx.play("jetpack")
			KEY_L:
				if mode==1: cabin.toggle()
			KEY_J:
				if mode==1: cabin.cruise()
			KEY_Z:
				var pod=orbit.nearest(pos) if mode==2 else null
				if pod: orbit.enter(pod)
				else: field.enter()
			KEY_N: field.feed()
			KEY_R: craft()
			KEY_E:
				if mode==0 and builder.planter():
					if field.crop_time<=0:
						fruit+=2
						field.crop_time=90.
						fx.play("fruit")
						say("Picked two fruit")
					else: say("Fruit ready in %d s"%ceili(field.crop_time))
				else: interact()
			KEY_TAB:
				beacon=-1
				destination=(destination+1)%worlds.size()
			KEY_G:
				if station.size():
					if beacon<0 and expedition.ready_decks.size():
						beacon=station.find(expedition.ready_decks[0])
					else: beacon=(beacon+1)%station.size()
				else: say("No stations yet")
			KEY_B:
				if mode==2: orbit.start()
				elif mode==0: builder.catalog()
			KEY_T: transmit()
			KEY_Y,KEY_DELETE:
				if mode!=1: builder.removal()
			KEY_1,KEY_2,KEY_3:
				if mode==2:
					orbit.choice=k-KEY_1
					orbit.start()
					return
				if mode==0:
					builder.choice=k-KEY_1
					builder.catalog()
			KEY_F5: save_game()
			KEY_F9: restore()
			KEY_F8: restore(true)
			KEY_V: scan(key(KEY_SHIFT))
			KEY_P:
				if expedition.finished and mode==1:
					fast_relay=!fast_relay
					say("Power to engines" if fast_relay else "Power to life support")
				else: say("Activate Aurora and board to route power")
			KEY_H:
				hud.help=!hud.help
				hud.chart=false
			KEY_I:
				hud.chart=!hud.chart
				hud.help=false
			KEY_Q:
				if fruit>0:
					fruit-=1
					fx.play("fruit")
					life=minf(100,life+(55 if field.specialty(4) else 35))
					say("Fruit ration   +55" if field.specialty(4) else "Fruit ration   +35")
				else: say("Chop a tree to gather fruit")
	if paused or menu or hud.chart or hud.help or hud.mixer: return
	if builder.state==builder.CATALOG and e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_RIGHT: builder.close()
		if e.button_index==MOUSE_BUTTON_LEFT:
			var start=hud.get_viewport_rect().size*.5-Vector2(312,172)
			for i in 6:
				var corner=start+Vector2(i%3*210,floori(i/3.)*140)
				if Rect2(corner,Vector2(200,130)).has_point(e.position):
					builder.choice=i
					builder.begin()
					break
		return
	if builder.state in [builder.CATALOG,builder.REMOVE]: return
	if e is InputEventMouseButton and e.pressed and builder.state==builder.PLACE:
		if e.button_index==MOUSE_BUTTON_LEFT: builder.command(KEY_ENTER)
		if e.button_index==MOUSE_BUTTON_RIGHT: builder.command(KEY_ESCAPE)
		return
	if e is InputEventMouseMotion:
		if orbit.editing: return
		if orbit.room:
			orbit.yaw-=e.relative.x*.003
			orbit.tilt=clampf(orbit.tilt-e.relative.y*.003,-1.22,1.22)
			return
		if cabin.active:
			if not cabin.hold_open and not cabin.bench_open:
				cabin.yaw-=e.relative.x*.003
				cabin.tilt=clampf(cabin.tilt-e.relative.y*.003,-1.2,1.2)
			return
		if cabin.cruising: return
		if field.current_room!="":
			field.yaw-=e.relative.x*.003
			field.tilt=clampf(field.tilt-e.relative.y*.003,-1.27,1.27)
			return
		frame=frame.rotated(frame.y,-e.relative.x*.003)
		if mode==0 and builder.state==builder.PLACE: pass
		elif mode==0: pitch=clampf(pitch-e.relative.y*.003,-1.14,.69)
		elif mode==2 or launched: frame=frame.rotated(frame.x,-e.relative.y*.003)
		frame=frame.orthonormalized()

func customize(k):
	fx.play("paint" if k in [KEY_1,KEY_2,KEY_7] else "panel")
	match k:
		KEY_1: paint=(paint+1)%6
		KEY_2: trim=(trim+1)%6
		KEY_3: style=1-style
		KEY_7: field.cycle()
		KEY_4,KEY_5,KEY_6:
			var i=k-KEY_4
			if mods[i]: return
			if bag[3+2*i]<3 or bag[2+(2+2*i)%6]<3:
				say("Need 3 of each listed ore")
				return
			bag[3+2*i]-=3
			bag[2+(2+2*i)%6]-=3
			mods[i]=true
			fx.play("build")
			say("Upgrade installed")
	redesign()

func craft():
	if built or mode!=0: return
	if bag[0]<6 or bag[1]<3 or bag[2]<6:
		say("Gather 6 wood, 3 clay and 6 copper")
		return
	bag[0]-=6
	bag[1]-=3
	bag[2]-=6
	built=true
	var d=world.position.direction_to(pos-frame.z*4)
	ship.position=world.surface(d)
	ship.basis=Basis(Quaternion(frame.y,d))*frame
	ship.show()
	fx.play("build")
	say("Rocket ready   /   E board     C customize")

func interact():
	orbit.stop_tool()
	var prior=mode
	if mode==1:
		if not launched:
			mode=0
			pos=ship.position+frame.x*2.6
			align_up(radial())
			pos=world.surface(radial())
			pitch=-.23
		elif altitude()>18:
			mode=2
			pos+=frame.x*3
			say("Spacewalk   /   B build     E reboard nearby")
		else: say("Touch down or climb above 18 m")
		speed=Vector3.ZERO
	elif nearship():
		mode=1
		pos=ship.position
		speed=Vector3.ZERO
		jump=0
		pitch=0
	else: say("Move within 6 m of the rocket")
	if prior!=mode:
		fx.hull("hatch" if mode==1 else "latch")
		if mode==1: fx.hull("startup",-14.)
		if mode==2: fx.hull("vent",-16.)

func select_target():
	target=null
	var best=4.25
	for n in world.nodes:
		var delta=n.global_position-pos
		var dist=delta.length()
		if dist>4.2: continue
		var score=dist+1.4*(1+delta.normalized().dot(frame.z))
		if score<best:
			best=score
			target=n

func scan(tree):
	if mode!=0: return
	var matches=[]
	for n in world.nodes:
		if n.get_meta("tree")==tree: matches.append(n)
	scanner_target=expedition.nearest(pos,world.radius*2.+10.,matches)
	if not scanner_target:
		say("No deposits left here" if not tree else "No trees left here")
		return
	fx.play("scan")
	scan_time=12.
	pulse.transform=Transform3D(frame,pos+frame.y*.35)
	say("Tracking "+("wood and fruit" if tree else world.theme[1]))

func harvest(dig):
	if dig:
		var d=world.position.direction_to(pos-frame.z*1.45)
		if world.height(d)<=world.radius-3.75:
			say("Bedrock")
			return
		fx.play("dirt")
		fx.surface(fx.GROUND[world.kind],-13.)
		world.dig(d)
		field.settle_plants(d)
		for n in world.nodes:
			if n.position.normalized().distance_to(d)*world.radius<2: n.position=n.position.normalized()*world.height(n.position.normalized())
		var clay=2 if field.specialty(2) else 1
		bag[1]+=clay
		say("+%d clay"%clay)
		burst(world.surface(d),"d78e52")
	elif target:
		var tree=target.get_meta("tree")
		var hits=target.get_meta("hits")-1
		fx.impact(tree,hits==0,target.global_position)
		target.set_meta("hits",hits)
		burst(target.global_position+frame.y, GOLD if tree else world.theme[5])
		var tween=create_tween()
		if hits:
			var size=target.scale
			tween.tween_property(target,"scale",size*Vector3(1.09,.84,1.09),.08)
			tween.tween_property(target,"scale",size,.19)
		else:
			var idx=0 if tree else world.kind+2
			var yield_count=4 if (field.specialty(1) if tree else field.has_trait(4)) else 3
			bag[idx]+=yield_count
			if tree: fruit+=2 if field.has_trait(0) else 1
			say("+%d wood & fruit"%yield_count if tree else "+%d "%yield_count+world.theme[1])
			if not tree and worlds.find(world)<6 and idx-2 not in expedition.surveyed:
				expedition.surveyed.append(idx-2)
				say("+%d "%yield_count+world.theme[1]+"    /    Sample %d of 6"%expedition.surveyed.size())
			if target==scanner_target: scan_time=0
			world.nodes.erase(target)
			if tree: tween.tween_property(target,"rotation:z",target.rotation.z+1.4,.39).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tween.tween_property(target,"scale",Vector3.ONE*.001,.23)
			tween.tween_callback(target.queue_free)
			target=null

func burst(p,c,welding=false):
	for i in range(12):
		var bit=part(self,p,Vector3.ONE*randf_range(.054,.143),c,"light" if i%3==0 else "paint","gem" if i%2 else "ball")
		if welding:
			bit.add_to_group("weld_flash")
			bit.scale*=.43
		var tw=create_tween().set_parallel()
		var arc=randf_range(.44,.68)
		var drift=frame*Vector3(randf_range(-1.,1.),0,randf_range(-1.,1.))
		var rise=frame.y*randf_range(.43,1.34)
		tw.tween_property(bit,"position",p+.5*drift+rise,arc*.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(bit,"position",p+drift,arc*.5).from(p+.5*drift+rise).set_delay(arc*.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(bit,"rotation",Vector3(2,4,1),arc)
		tw.tween_property(bit,"scale",Vector3.ONE*.001,arc*.55).set_delay(arc*.45)
		tw.chain().tween_callback(bit.queue_free)

func place_transform():
	var p=pos-frame.z*3.5
	if mode==0:
		var d=world.position.direction_to(p)
		return Transform3D(Basis(Quaternion(frame.y,d))*frame,world.surface(d))
	return expedition.snap(frame,p)

func transmit():
	if expedition.finished: return
	if expedition.surveyed.size()!=6:
		say("Mine a sample on each world first")
		return
	var deck=expedition.nearest(pos,6,expedition.ready_decks)
	if mode!=2 or not deck:
		say("Spacewalk near a connected orbital deck")
		return
	activate(deck)
	fx.play("relay")
	for i in range(6): burst(rotor.global_position,THEMES[i][5])
	say("Aurora online   /   Suit drain halved")
	timer=6

func activate(deck):
	expedition.finished=true
	relay_deck=deck
	rotor=relay_model(deck,THEMES)
	if deck.has_meta("hull"): rotor.get_parent().position.y=1.39
	life=100
	beacon=station.find(deck)

func recycle(selected=null):
	if not selected and mode==2 and orbit.scrap(): return
	if mode==1: return
	var n=selected if selected else expedition.nearest(pos,4.5,station)
	if not n:
		say("Move within 4.5 m of a module")
		return
	if expedition.finished:
		var remaining=station.duplicate()
		remaining.erase(n)
		expedition.refresh(remaining,worlds)
		if relay_deck not in expedition.ready_decks:
			if not selected:
				expedition.refresh(station,worlds)
				say("This module keeps Aurora online")
				return
			if n!=relay_deck: rotor.get_parent().queue_free()
			rotor=null
			relay_deck=null
			expedition.finished=false
			fast_relay=false
	var cost=orbit.COST[n.get_meta("type")] if n.has_meta("hull") else builder.COST[n.get_meta("type")]
	fx.play("latch")
	station.erase(n)
	n.queue_free()
	orbit.refresh()
	beacon=-1
	expedition.refresh(station,worlds)
	bag[0]+=cost
	bag[1]+=cost
	say("Recycled   /   +%d wood and clay"%cost)

func place(t,k):
	var n=group(self)
	n.transform=t
	module(n,k)
	if not expedition.orbital(t.origin,worlds):
		for x in [-1.25,1.25]:
			for z in [-1.25,1.25]:
				box(n,Vector3(x,-.94,z),Vector3(.24,1.94,.24),DARK,"alloy")
	station.append(n)
	n.set_meta("type",k)

func build():
	if mode==1:
		say("Exit the rocket first")
		return
	var t=place_transform()
	for n in station:
		if n.position.distance_to(t.origin)<2.7:
			say("Site occupied")
			return
	var cost=tile+1
	if bag[0]<cost or bag[1]<cost:
		say("Need %d wood and %d clay"%[cost,cost])
		return
	bag[0]-=cost
	bag[1]-=cost
	place(t,tile)
	expedition.refresh(station,worlds)
	fx.play(["build","glass","panel"][tile])
	say(["Deck placed","Habitat online   /   Restores life","Solar array online   /   Reduces drain"][tile])

# Preserve forward progress on glancing hits. Use the previous side of
# contact for head-on approaches so rounding cannot reverse the slide.
var skirt_side=1.
func skirt(center,r,old,travel):
	var delta=(old-center).slide(frame.y)
	if delta.length_squared()>pow(r+travel.length()+.12,2): return
	var offset=(pos-center).slide(frame.y)
	if offset.length_squared()>=r*r: return
	var normal=delta.normalized() if delta.length()>.001 else frame.x
	var tangent=normal.cross(frame.y)
	var side=travel.dot(tangent)
	if absf(side)>travel.length()*.06: skirt_side=signf(side)
	var slide=tangent*skirt_side*maxf(absf(side),travel.length()*.76)
	var corrected=normal*maxf(delta.length(),r)+slide
	pos=old+corrected.normalized()*r-delta

func walk(dt,move):
	var old=pos
	var speed_limit=(9.5 if field.has_trait(1) else 7.) if key(KEY_SHIFT) else 4.
	var travel=frame*move*dt*speed_limit
	pos+=travel
	if travel.length_squared()>.0000001 and pos.distance_to(world.position)-world.height(radial())<1.5:
		for n in world.nodes:
			if pos.distance_squared_to(n.global_position)<4.:
				skirt(n.global_position,(.57 if n.get_meta("tree") else .91)*n.scale.x,old,travel)
		if built and pos.distance_to(ship.position)<2.3: skirt(ship.position,1.53,old,travel)
		for n in station:
			if n.get_meta("type")==1 and pos.distance_to(n.position)<2.3: skirt(n.position,1.55,old,travel)
	var stride=(pos-old).slide(frame.y).length()
	var moving=clampf(stride/maxf(.0001,dt*speed_limit),0.,1.)
	step+=stride*2.5
	var d=radial()
	align_up(d)
	var grounded=jump==0.
	jump-=dt*14
	var h=old.distance_to(world.position)+jump*dt
	var floor_h=world.floor_radius(d)
	for n in station:
		if n.position.distance_to(pos)<3:
			var offset=n.to_local(pos)
			if absf(offset.x)<1.52 and absf(offset.z)<1.52:
				var normal=n.basis.y
				if d.dot(normal)>.7:
					floor_h=maxf(floor_h,((n.position-world.position).dot(normal)+.31)/d.dot(normal))
	if grounded and h-floor_h<.45: h=floor_h
	if h<=floor_h:
		if jump< -3: fx.surface(fx.ground_kind(),-9.,.78)
		jump=0
		cabin.used_jump=false
	pos=world.position+d*maxf(h,floor_h)
	select_target()
	if builder.state==builder.OFF and swing<=0 and (Input.is_mouse_button_pressed(2) or pad.axis(JOY_AXIS_TRIGGER_LEFT)>.4 or (target and (Input.is_mouse_button_pressed(1) or pad.axis(JOY_AXIS_TRIGGER_RIGHT)>.4))):
		swing=.39 if cabin.installed[1] else .51
		digging=Input.is_mouse_button_pressed(2) or pad.axis(JOY_AXIS_TRIGGER_LEFT)>.4
	if swing>.28 and swing-dt<=.28: harvest(digging)
	swing=maxf(0,swing-dt)
	actor.transform=Transform3D(frame,pos+frame.y*(abs(sin(step))*.043*moving+.016))
	for i in range(2): legs[i].rotation.x=sin(step+i*PI)*moving*.66
	actor.rotate_object_local(Vector3.FORWARD,.045*sin(step)*moving)
	actor.rotate_object_local(Vector3.RIGHT,-.12*moving-.18*sin(swing*PI/.51))
	legs[0].rotation.x+=clampf(jump*.13,0,.6)
	legs[1].rotation.x-=clampf(jump*.12,0,.45)
	arm.rotation.x=.32+(.84+1.26*sin((.51-swing)*10-.65) if swing>0 else sin(step)*moving*.21)
	head.rotation.x=.04*sin(clock*2)
var digging=false

func goal():
	return station[beacon].position if beacon>=0 else CENTERS[destination]

# Limit acceleration by free space, including the approach to orbital builds.
func deep_speed(base):
	var clearance=altitude()
	for n in station:
		clearance=minf(clearance,pos.distance_to(n.position))
	for n in orbit.projects:
		clearance=minf(clearance,pos.distance_to(n.position))
	return base+minf(1450.,maxf(0.,clearance-56.)*.88)*(base/46.)

func fly(dt,move):
	if cabin.cruising:
		if move.length()>0 or key(KEY_X) or key(KEY_SPACE) or key(KEY_CTRL): cabin.brake("Manual control")
		else:
			cabin.travel(dt)
			return
	if mode==1 and not launched:
		if not key(KEY_SPACE): return
		align_up(radial())
		launched=true
		fx.hull("ignite",-6.)
		pos+=radial()*.32
	if key(KEY_F):
		var dir=pos.direction_to(goal())
		if absf(dir.dot(frame.y))<.999:
			frame=frame.slerp(Basis.looking_at(dir,frame.y),minf(1,dt*6)).orthonormalized()
		else: frame=frame.rotated(frame.x,dt)
	var vertical=float(key(KEY_SPACE))-float(key(KEY_CTRL))
	move.y=vertical
	var limit=7.
	if mode==1:
		limit=lerpf(12.,(208. if mods[0] else 125.) if key(KEY_SHIFT) else 46.,smoothstep(1,56,altitude()))
		limit=deep_speed(limit)
		if fast_relay: limit*=1.+.40*smoothstep(40,100,altitude())
		if vertical!=0 and altitude()<18: move=frame.inverse()*radial()*vertical+Vector3(move.x,0,move.z)
	if beacon>=0: limit=minf(limit,maxf(3,pos.distance_to(goal())*.95))
	speed=speed.lerp(frame*move.limit_length()*limit,1-exp(-dt*5))
	if mode==1: speed=speed.limit_length(limit*1.18)
	if key(KEY_X): speed=Vector3.ZERO
	var previous=pos
	pos+=speed*dt
	if station.size() or orbit.projects.size():
		orbit.sweep(previous)
	for w in worlds:
		if pos.distance_to(w.position)-w.radius<altitude(): world=w
	var d=radial()
	var h=world.height(d)
	if pos.distance_to(world.position)<h+.15:
		pos=world.position+d*h
		speed=Vector3.ZERO
		if mode==1:
			launched=false
			fx.hull("landing",-7.)
			fx.hull("vent",-14.)
			fx.surface(fx.GROUND[world.kind],-9.)
			align_up(d)
			var i=worlds.find(world)
			if not i in visited: visited.append(i)
			say("Landed on "+world.theme[0]+"   /   E explore")
		else: pos=world.position+d*(h+.3)
	if mode==1:
		ship.position=pos
		var desired=frame
		if launched:
			desired=frame*Basis(Vector3.RIGHT,-PI/2)
			if altitude()<14:
				var upright=Basis(Quaternion(frame.y,d))*frame
				desired=upright.slerp(desired,smoothstep(3,14,altitude()))
		ship.basis=ship.basis.slerp(desired,minf(1,dt*6)).orthonormalized() if launched else frame
	else:
		actor.transform=Transform3D(frame,pos)
		arm.rotation.x=.85
		for i in range(2): legs[i].rotation.x=.25*sin(clock*2+i*PI)

func _process(dt):
	hud.queue_redraw()
	if paused or hud.chart or hud.help or hud.mixer:
		fx.hush(dt)
		return
	dt=minf(.08,dt)
	if builder.state in [builder.CATALOG,builder.REMOVE]:
		fx.hush(dt)
		return
	if orbit.editing:
		orbit.update_plan()
		return
	pad.aim(dt)
	clock+=dt
	timer-=dt
	if not menu:
		var move=Vector3(float(key(KEY_D))-float(key(KEY_A)),0,float(key(KEY_S))-float(key(KEY_W))).limit_length()
		var analog=pad.stick(JOY_AXIS_LEFT_X)
		move=(move+Vector3(analog.x,0,analog.y)).limit_length()
		field.crop_time=maxf(0,field.crop_time-dt*(2. if field.has_trait(5) else 1.))
		if orbit.room:
			orbit.walk(dt,move)
			fx.tick(dt,move.length())
			return
		if cabin.active:
			if cabin.cruising: cabin.travel(dt)
			survive(dt)
			update_environment()
			cabin.update_room(dt,move)
			fx.tick(dt,0. if cabin.hold_open or cabin.bench_open else move.length())
			return
		if field.current_room!="":
			field.update_room(dt,move)
			fx.tick(dt,move.length())
			return
		if mode==0: walk(dt,move)
		else: fly(dt,move)
		survive(dt)
		orbit.tool(dt,Input.is_mouse_button_pressed(1) or pad.axis(JOY_AXIS_TRIGGER_RIGHT)>.42)
		fx.tick(dt,move.length())
	else: fx.tick(dt,0.)
	render_view()

func survive(dt):
	var drain=0. if mode==1 else (.32 if world==worlds[0] and mode==0 else .95)
	if field.has_trait(2): drain*=.65
	if mods[1]: drain*=.5
	if expedition.finished and not fast_relay: drain*=.5
	if mods[2] and mode==1: life=minf(100,life+dt*5)
	for n in station:
		if n.position.distance_to(pos)<7 and n.get_meta("type")==1: life=minf(100,life+dt*12)
		if n.get_meta("type")==2: drain*=.72
	life-=dt*drain
	if life<=0:
		life=100
		speed=Vector3.ZERO
		for i in range(8): bag[i]=int(bag[i]*.5)
		if built:
			mode=1
			pos=ship.position
			for w in worlds:
				if pos.distance_to(w.position)-w.radius<altitude(): world=w
			if not launched: frame=ship.basis
		else: pos=worlds[0].surface(Vector3.UP); frame=Basis.IDENTITY
		say("Rescued   /   Half your supplies were lost")

func render_view():
	field.restore_sight()
	cam.near=.085 if mode==0 or menu else (.041 if field.one_person else .14)
	field.update_animals()
	field.detect()
	if expedition.finished:
		rotor.rotation.y=clock*.87
		rotor.position.y=2.38+sin(clock*2)*.14
	scan_time=maxf(0,scan_time-get_process_delta_time())
	pulse.visible=mode==0 and scan_time>11.15
	if pulse.visible: pulse.scale=Vector3.ONE*(.1+(12.-scan_time)*10)
	update_environment()
	builder.update()
	actor.visible=mode!=1 and not menu
	jet.visible=mode==1 and launched and speed.length()>1 and not menu
	jet.scale.y=.45+minf(.73,speed.length()*.0075)+.044*sin(43*clock)
	var view=facing() if mode==0 else frame
	var back=5.54 if mode!=1 else 12.6
	var focus=pos+frame.y*(1.91 if mode!=1 else (2.7 if not launched else 1.4))
	if builder.state==builder.PLACE:
		focus=pos+frame.y*1.4-frame.z*2.1
		view=frame*Basis(Vector3.RIGHT,-.57)
		back=8.1
	if mode==2:
		focus=pos+frame.y*1.34+frame.x*1.63
		back=4.8
		if orbit.beam.visible:
			var look=orbit.work.position+frame.y*.44
			var offset=look-pos
			if offset.length()>.7 and absf(offset.normalized().dot(frame.y))<.98:
				var direction=Basis.looking_at(offset.normalized(),frame.y)
				var lens=pos+direction.z*3.5+direction.x*3.27+direction.y*1.99
				focus=pos.lerp(look,.49)+direction.y*.61
				view=Basis.looking_at(lens.direction_to(focus),direction.y)
				back=lens.distance_to(focus)
	if mode==1:
		view=frame*Basis(Vector3.RIGHT,-.14 if not launched else -.24)
		if launched: focus+=frame.y*.77-frame.z*1.25
	if menu:
		view=ship.basis*Basis(Vector3.UP,.56+sin(clock*.6)*.4)*Basis(Vector3.RIGHT,-.16)
		focus=ship.position+ship.basis.y*2.44+view.x*1.97
		back=7.1
	var eye=focus+view.z*back
	# Check the full arm. A lip at the far end of a pit can hide the
	# explorer even when the camera itself is above ground.
	if focus.distance_to(world.position)<world.radius+back+2.:
		var clearance=.38
		var steps=ceili(back/.32)
		for i in range(1,steps+1):
			var point=focus.lerp(eye,float(i)/steps)
			var d=world.position.direction_to(point)
			var gap=point.distance_to(world.position)-world.height(d)
			if gap>=clearance: continue
			if i*.32>2.6 and mode==0 and not menu:
				eye=focus.lerp(eye,float(i-1)/steps)
				break
			eye+=d*(clearance-gap)*minf(3.,float(steps)/i)
		var normal=world.position.direction_to(eye)
		var lift=world.height(normal)+clearance-eye.distance_to(world.position)
		if lift>0: eye+=normal*lift
		var forward=eye.direction_to(focus)
		if forward.length_squared()>.9 and absf(forward.dot(view.y))<.999:
			view=Basis.looking_at(forward,view.y)
	cam.transform=Transform3D(view,eye)
	field.update_seat()
	if not field.seat.visible:
		var aim=ship.position+ship.basis.y*2.28 if menu else focus
		field.clear_sight(aim,eye)
func update_environment():
	var air=1.-smoothstep(2.,38.,altitude())
	for mat in galaxies: mat.set_shader_parameter("brightness",.52*(1.-air))
	sky_mat.set_shader_parameter("air",air)
	sky_mat.set_shader_parameter("pole",radial())
	sky_mat.set_shader_parameter("tint",Color(world.theme[6]))
	for w in worlds:
		if w.index>=6 and w!=world and not w.proxy and pos.distance_to(w.position)>w.radius+450:
			w.retire()
		if w.proxy:
			if pos.distance_to(w.position)>w.radius+190: continue
			w.realize()
		w.cloud.rotation.y=clock*.012
		w.halo.material_override.set_shader_parameter("strength",smoothstep(5.,19.,pos.distance_to(w.position)-w.radius))
		w.cull_surface(pos)
		var close=pos.distance_to(w.position)<w.radius+80
		w.cloud.visible=pos.distance_to(w.position)<w.radius+155
		if w.get_meta("close",-1)!=int(close):
			w.set_meta("close",int(close))
			for n in w.nodes: n.visible=close and not n.get_meta("over_horizon",false)

var SAVE="user://checks.save" if test or shots else "user://starling.save"
func save_game():
	var state=[pos,frame,pitch,mode,built,launched,ship.transform,paint,trim,style,mods,bag,visited,life,worlds.find(world),destination,fruit]
	var parts=[]
	for n in station: parts.append([n.transform,n.get_meta("type"),n.has_meta("hull")])
	var plans=[]
	for n in orbit.projects: plans.append([n.transform,n.get_meta("type"),n.get_meta("progress")])
	var terrain=[]
	for w in worlds:
		terrain.append(w.snapshot())
	if not Archive.write_slot(SAVE,[state,parts,terrain,expedition.surveyed,station.find(relay_deck),fast_relay,[field.records,field.stripe,field.deposits,field.crop_time,field.one_person,cabin.cargo,cabin.installed,plans,2]]):
		say("Save failed   /   Check storage")
		return
	fx.play("save")
	say("Expedition saved")
# Translate connected modules together so their ports stay aligned.
func expanded_point(point):
	var id=0
	for i in range(1,6):
		if point.distance_squared_to(OLD_CENTERS[i])<point.distance_squared_to(OLD_CENTERS[id]): id=i
	var offset=point-OLD_CENTERS[id]
	var elevation=offset.length()-[36.,29.,41.,34.,38.,30.][id]
	var w=worlds[id]
	var d=offset.normalized() if offset.length()>.01 else Vector3.UP
	return w.position+d*(w.height(d) if elevation<2. else w.radius+elevation)

func expand_save(data,extra):
	var s=data[0]
	var parts=data[1].duplicate()
	if extra.size()>7: parts.append_array(extra[7])
	var anchors=[]
	while parts.size():
		var first=parts.pop_back()
		var origin=first[0].origin
		var delta=expanded_point(origin)-origin
		var connected=[first]
		while connected.size():
			var item=connected.pop_back()
			var point=item[0].origin
			for other in parts.duplicate():
				if point.distance_to(other[0].origin)<7.:
					connected.append(other)
					parts.erase(other)
			anchors.append([point,delta])
			item[0].origin+=delta
	for idx in [0,6]:
		var old=s[0] if idx==0 else s[6].origin
		var moved=expanded_point(old)
		for anchor in anchors:
			if old.distance_to(anchor[0])<8.:
				moved=old+anchor[1]
				break
		if idx==0: s[0]=moved
		else: s[6].origin=moved

func restore(backup=false):
	var path=SAVE+".bak" if backup else SAVE
	var data=Archive.read_slot(path)
	if data==null:
		say("No valid backup" if backup else "No valid save   /   F8 for backup")
		return
	scan_time=0
	scanner_target=null
	fast_relay=data.size()>5 and data[5] and data[4]>=0
	var extra=data[6] if data.size()>6 else [[],-1,[0,0,0,0,0,0],0.,false]
	field.records=extra[0]
	field.stripe=extra[1]
	field.deposits=extra[2]
	while field.deposits.size()<worlds.size(): field.deposits.append(0)
	field.crop_time=extra[3]
	field.one_person=extra[4]
	cabin.cargo=extra[5] if extra.size()>5 else [0,0,0,0,0,0,0,0]
	cabin.installed=extra[6] if extra.size()>6 else [false,false,false]
	cabin.used_jump=false
	cabin.cruising=false
	field.species=-1
	var s=data[0]
	if extra.size()<9: expand_save(data,extra)
	beacon=-1
	pos=s[0]; frame=s[1]; pitch=s[2]; mode=s[3]; built=s[4]; launched=s[5]; ship.transform=s[6]
	paint=s[7]; trim=s[8]; style=s[9]; mods=s[10]; bag=s[11]; visited=s[12]; life=s[13]; destination=s[15]; fruit=s[16]
	speed=Vector3.ZERO
	jump=0
	swing=0
	target=null
	ship.visible=built
	redesign()
	for n in station: n.queue_free()
	station.clear()
	orbit.stop_tool()
	for n in orbit.projects: n.queue_free()
	orbit.projects.clear()
	if extra.size()>7:
		for info in extra[7]: orbit.project(info[0],info[1],info[2])
	for part_data in data[1]:
		if part_data.size()>2 and part_data[2]: orbit.add_module(part_data[0],part_data[1])
		else: place(part_data[0],part_data[1])
	expedition=preload("res://expedition.gd").new()
	relay_deck=null
	rotor=null
	orbit.refresh()
	if data.size()>=5:
		expedition.surveyed=data[3]
		if data[4]>=0:
			activate(station[data[4]])
			life=s[13]
	else:
		for i in range(6):
			if bag[i+2]>0 or mods[[2,0,0,1,1,2][i]] or (i==0 and built):
				expedition.surveyed.append(i)
	for i in range(worlds.size()):
		var w=worlds[i]
		var saved=data[2][i] if i<data[2].size() else []
		if w.proxy:
			w.pending=saved
		else:
			w.apply_snapshot(saved)
	world=worlds[s[14]]
	if world.proxy: world.realize()
	say("Expedition restored")

func run_checks():
	await get_tree().process_frame
	if shots:
		await capture("meadow")
	scan(true)
	assert(scanner_target.get_meta("tree"))
	scan(false)
	assert(not scanner_target.get_meta("tree"))
	for i in [0,0,3,3]:
		target=world.nodes[i]
		for j in range(3): harvest(false)
	for i in range(3): harvest(true)
	print("Harvest ",bag)
	assert(bag.slice(0,3)==[6,3,6])
	craft()
	assert(built)
	menu=true
	customize(KEY_1)
	customize(KEY_3)
	customize(KEY_6)
	assert(not mods[2])
	for i in range(2,8): bag[i]=3
	for i in range(3): customize(KEY_4+i)
	assert(mods==[true,true,true] and bag.slice(2,8)==[0,0,0,0,0,0])
	if shots:
		timer=0
		await get_tree().create_timer(.65).timeout
		await capture("workshop")
	menu=false
	interact()
	assert(mode==1)
	sim_key(KEY_SPACE,true)
	for i in range(120): fly(.02,Vector3.ZERO)
	sim_key(KEY_SPACE,false)
	assert(altitude()>18)
	interact()
	assert(mode==2)
	bag[0]=6; bag[1]=6
	build()
	assert(station.size()==1)
	interact()
	assert(mode==1)
	speed=Vector3.ZERO
	sim_key(KEY_F,true)
	for index in [1,3]:
		destination=index
		for i in range(1200):
			fly(.05,Vector3.FORWARD)
			if not launched: break
		print("Arrived ",world.theme[0])
		assert(world==worlds[index] and not launched)
		if index==1:
			sim_key(KEY_SPACE,true)
			for j in range(230): fly(.02,Vector3.ZERO)
			sim_key(KEY_SPACE,false)
			if shots:
				timer=0
				frame=Basis.looking_at(pos.direction_to(world.position),frame.x)
				await capture("orbit")
	sim_key(KEY_F,false)
	save_game()
	bag[0]=999
	restore()
	assert(mods==[true,true,true] and bag[0]==5 and station.size()==1 and worlds[0].cuts.size()==3)
	assert(fruit==4)
	var legacy=Archive.read_slot(SAVE).slice(0,3)
	legacy[2].resize(6)
	for saved_world in legacy[2]:
		for node in saved_world[1]: node.resize(3)
	assert(Archive.write_slot(SAVE,legacy))
	restore()
	assert(expedition.surveyed.size()==6)
	assert(Archive.read_slot(SAVE+".bak").size()==7)
	life=1.
	mode=2
	survive(3.)
	assert(mode==1 and life==100)
	set_process(false)
	for player in fx.get_children(): player.stop()
	await get_tree().process_frame
	OS.delay_msec(110)
	print("CHECKS COMPLETE")
	get_tree().quit()
func sim_key(k,pressed):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()
func capture(label):
	if field.current_room=="" and not cabin.active: render_view()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/"+label+".png")

func check_relay():
	await get_tree().process_frame
	for w in worlds.slice(0,6):
		world=w
		for n in w.nodes:
			if not n.get_meta("tree"):
				target=n
				for j in range(3): harvest(false)
				break
	assert(expedition.surveyed.size()==6)
	pos=worlds[0].surface(Vector3.UP)
	world=worlds[0]
	bag[0]=12
	bag[1]=12
	craft()
	assert(not built)
	bag[2]=6
	craft()
	mode=2
	launched=true
	pos=Vector3.UP*(world.radius+48.)
	frame=Basis.IDENTITY
	ship.position=pos+Vector3(5,0,-6)
	ship.basis=Basis(Vector3.UP,-.48)
	build()
	assert(station.size()==1)
	recycle()
	assert(station.is_empty() and bag[0]==6)
	build()
	transmit()
	assert(not expedition.finished)
	for i in [1,2]:
		tile=i
		pos.x=-3 if i==1 else 3
		build()
	assert(station.size()==3 and expedition.ready_decks.size()==1)
	assert(expedition.snap(frame,Vector3(301,84,0)).origin==Vector3(301,84,0))
	pos.x=0
	transmit()
	assert(expedition.finished)
	recycle()
	assert(station.size()==3)
	save_game()
	restore()
	assert(expedition.finished and expedition.surveyed.size()==6)
	assert(relay_deck==station[0])
	fast_relay=true
	save_game()
	restore(true)
	assert(not fast_relay and expedition.finished)
	restore()
	assert(fast_relay)
	fast_relay=false
	print("RELAY CHECKS COMPLETE")
	if shots:
		timer=0
		test=true
		pos=Vector3(1.7,86,2)
		frame=Basis(Vector3.RIGHT,-.20)
		ship.position=Vector3(7.6,83,-6)
		await get_tree().create_timer(.6).timeout
		await capture("aurora")
	set_process(false)
	for player in fx.get_children(): player.stop()
	await get_tree().process_frame
	OS.delay_msec(110)
	get_tree().quit()

func check_wild():
	await get_tree().process_frame
	render_view()
	assert(field.nearby!=null)
	if shots:
		await capture("wildlife")
	field.feed()
	assert(field.records==[0] and field.stripe==0)
	for i in range(3): harvest(true)
	field.enter()
	assert(field.current_room=="Geode")
	if shots: await capture("geode")
	field.update_room(.83,Vector3.FORWARD)
	field.use_room()
	assert(bag[2]==4)
	field.leave()
	bag[0]=8
	bag[1]=5
	bag[2]+=2
	craft()
	assert(built)
	tile=1
	frame=frame.rotated(frame.y,PI/2)
	build()
	field.enter()
	assert(field.current_room=="Habitat")
	field.use_room()
	assert(field.crop_time>0 and fruit==3)
	field.leave()
	interact()
	assert(mode==1)
	field.enter()
	render_view()
	assert(field.seat.visible)

	save_game()
	field.stripe=-1
	restore()
	assert(field.stripe==0 and field.deposits[0]==1 and field.one_person)
	sim_key(KEY_SPACE,true)
	for i in range(200): fly(.02,Vector3.ZERO)
	sim_key(KEY_SPACE,false)
	assert(altitude()>18)
	if shots:
		timer=0
		frame=Basis.looking_at(pos.direction_to(CENTERS[1]),radial())
		await capture("bridge")
	interact()
	render_view()
	assert(not field.seat.visible and ship.visible)
	pos=ship.position+frame.x*3
	place(Transform3D(frame,pos-frame.z*3),1)
	field.enter()
	field.update_room(0,Vector3.ZERO)
	assert(field.current_room=="Habitat")
	if shots: await capture("habitat")
	field.leave()
	for i in range(1,6):
		world=worlds[i]
		frame=Basis.IDENTITY
		mode=0
		pos=world.surface(Vector3.UP)
		fruit=1
		render_view()
		field.feed()
		assert(field.records.has(i))
		for j in range(3): harvest(true)
		field.enter()
		assert(field.current_room=="Geode")
		for j in range(20): field.update_room(.05,Vector3(-.6,0,-.8))
		field.use_room()
		assert(field.deposits[i]==1)
		field.leave()
	print("WILD CHECKS COMPLETE")
	set_process(false)
	for player in fx.get_children(): player.stop()
	await get_tree().process_frame
	OS.delay_msec(110)
	get_tree().quit()

func check_voyage():
	await get_tree().process_frame
	bag=[12,12,12,6,6,6,6,6]
	craft()
	interact()
	sim_key(KEY_SPACE,true)
	for i in range(220): fly(.02,Vector3.ZERO)
	sim_key(KEY_SPACE,false)
	assert(altitude()>35)
	frame=Basis.looking_at(pos.direction_to(CENTERS[1]),radial())
	cabin.cruise()
	assert(cabin.cruising)
	cabin.toggle()
	assert(cabin.active)
	if shots: await capture("voyage")
	cabin.update_room(.58,Vector3.FORWARD)
	cabin.update_room(.35,Vector3.LEFT)
	cabin.button(KEY_E)
	assert(cabin.hold_open)
	cabin.selection=2
	cabin.sling(true,true)
	assert(cabin.cargo[2]==6 and bag[2]==0)
	cabin.sling(false,false)
	assert(cabin.cargo[2]==5 and bag[2]==1)
	if shots:
		await capture("locker")
		hud.mixer=true
		await capture("mixer")
		hud.mixer=false
	cabin.button(KEY_E)
	cabin.update_room(.43,Vector3.BACK)
	cabin.button(KEY_E)
	assert(cabin.bench_open)
	for i in range(3):
		cabin.selection=i
		cabin.fabricate()
	assert(cabin.installed==[true,true,true] and cabin.capacity()==72 and cabin.cargo[2]==2)
	for i in range(500):
		if cabin.cruising: cabin.travel(.02)
	assert(not cabin.cruising and world==worlds[1] and altitude()>31)
	cabin.toggle()
	save_game()
	cabin.cargo[2]=0
	restore()
	assert(cabin.cargo[2]==2 and cabin.installed[0])
	life=0.
	mode=2
	survive(.1)
	assert(cabin.cargo[2]==2)
	for i in range(6):
		for k in ["biome","call","reply","ore","shatter"]:
			assert(fx.sample(k+str(i))!=null)
		for j in range(3): assert(fx.sample(fx.GROUND[i]+str(j))!=null)
	print("VOYAGE CHECKS COMPLETE")
	set_process(false)
	for player in fx.get_children(): player.stop()
	await get_tree().process_frame
	OS.delay_msec(120)
	get_tree().quit()

var closing=false
func shutdown():
	if closing: return
	closing=true
	set_process(false)
	set_process_input(false)
	for player in fx.get_children(): player.stop()
	# Give the audio mixer time to release looping samples before scene teardown.
	await get_tree().create_timer(.16).timeout
	get_tree().quit()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		shutdown()
