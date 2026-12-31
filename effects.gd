extends Node
const GROUND=["grass","sand","snow","moss","ash","coral"]
const PLANTS=["foliage","suitcloth","ice","bubble","ventpop","glass"]
const BUSES=["Ship","World","Wildlife","Actions","Cabin"]
var gains=[85,80,84,88,80]
var loops={}
var samples={}
var previous={}
var step_left=0.
var animal_in=1.6
var plant_in=1.
var alarm_in=0.
var was_boost=false
var old_speed=0.
var levels={}
var accents_in=0.
var crossing=false
var bump_in=0.
var config=ConfigFile.new()
var game

func _ready():
	game=get_parent()
	config.load("user://mix.cfg")
	for i in range(BUSES.size()):
		var bus=BUSES[i]
		if AudioServer.get_bus_index(bus)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,bus)
		set_gain(i,config.get_value("mix",bus,gains[i]))
	if AudioServer.get_bus_index("Grotto")<0:
		AudioServer.add_bus()
		var idx=AudioServer.bus_count-1
		AudioServer.set_bus_name(idx,"Grotto")
		AudioServer.set_bus_send(idx,"Actions")
		var echo=AudioEffectReverb.new()
		echo.room_size=.73
		echo.damping=.51
		echo.wet=.32
		echo.dry=.92
		AudioServer.add_bus_effect(idx,echo)
	if AudioServer.get_bus_effect_count(0)==0:
		var limiter=AudioEffectLimiter.new()
		limiter.ceiling_db=-1.7
		AudioServer.add_bus_effect(0,limiter)
	# Prime walking effects before taking control. Ambient calls and the first
	# footstep on a new surface should never read resources mid-stride.
	for kind in GROUND+["bark","soil","metal","plating","rubber","stone"]:
		for variant in 3: sample(kind+str(variant))
	for id in PLANTS+["suitcloth"]: sample(id)
	for i in 6:
		for prefix in ["call","brush","ore"]: sample(prefix+str(i))
	for id in ["idle","jet","muffled","wind","drive","booster","air","cave","suit","biome0","biome1","biome2","biome3","biome4","biome5"]:
		var player=AudioStreamPlayer.new()
		add_child(player)
		player.stream=sample(id)
		player.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		player.stream.loop_end=roundi(player.stream.get_length()*player.stream.mix_rate)
		player.bus="World" if id.begins_with("biome") or id=="cave" else ("Cabin" if id in ["air","suit"] else "Ship")
		player.volume_db=-80
		loops[id]=player
		levels[id]=0.

func set_gain(i,percent):
	gains[i]=clampi(percent,0,100)
	var idx=AudioServer.get_bus_index(BUSES[i])
	AudioServer.set_bus_mute(idx,gains[i]==0)
	AudioServer.set_bus_volume_db(idx,linear_to_db(maxf(.001,gains[i]*.01)))
	config.set_value("mix",BUSES[i],gains[i])

func sample(id):
	if not samples.has(id): samples[id]=load("res://audio/"+id+".wav")
	return samples[id]

func play(id,db=-11.,pitch=1.,bus="Actions",point=null):
	if bus=="Actions" and game.field.current_room=="Geode": bus="Grotto"
	var player
	if point!=null:
		player=AudioStreamPlayer3D.new()
		player.unit_size=5.5
		player.max_distance=26.
		player.max_db=-5.
		player.attenuation_filter_cutoff_hz=6300
		player.panning_strength=1.4
	else: player=AudioStreamPlayer.new()
	add_child(player)
	if point!=null: player.global_position=point
	player.bus=bus
	player.stream=sample(id)
	player.pitch_scale=pitch*randf_range(.965,1.035)
	player.volume_db=db
	player.finished.connect(player.queue_free)
	player.play()

func hull(id,db=-11.,pitch=1.):
	play(id,db,pitch,"Ship")

func surface(kind,db=-13.,pitch=1.):
	var pick=(previous.get(kind,randi()%3)+randi_range(1,2))%3
	previous[kind]=pick
	play(kind+str(pick),db,pitch)

func impact(tree,last,point):
	var i=game.worlds.find(game.world)
	if tree:
		play("timber"+str(i),-8.,1.,"Actions",point)
		play("wood",-17.,[1.,.8,1.24,1.38,.68,1.1][i],"Actions",point)
		surface("bark",-16.)
		if last:
			play("foliage",-12.,.78,"World",point)
			play("brush"+str(i),-11.,1.,"World",point)
	else:
		play(("shatter" if last else "ore")+str(i),-10.,1.,"Actions",point)
		surface("stone",-17.)
	play("suitcloth",-21.)

func ground_kind():
	var g=game
	for n in g.station:
		if n.position.distance_to(g.pos)<2.15:
			var p=n.to_local(g.pos)
			if absf(p.x)<1.55 and absf(p.z)<1.55: return "metal"
	if g.world.depth(g.radial())>.12: return "soil"
	return GROUND[g.worlds.find(g.world)]

func steps(dt,motion):
	var g=game
	if motion<.1 or (g.mode==0 and g.field.current_room=="" and g.jump!=0): return
	var kind=""
	if g.cabin.active or g.orbit.room: kind="plating"
	elif g.field.current_room=="Geode": kind="stone"
	elif g.field.current_room=="Habitat": kind="rubber"
	elif g.mode==0: kind=ground_kind()
	if kind=="" or g.menu: return
	step_left-=dt
	if step_left>0: return
	var run=Input.is_key_pressed(KEY_SHIFT) and g.mode==0 and g.field.current_room==""
	step_left=.235 if run else .327
	surface(kind,-15 if run else -19,1.07 if run else 1.)
	play("suitcloth",-25.,1.14 if run else .92)

func ambient(dt,i):
	var g=game
	animal_in-=dt
	plant_in-=dt
	if animal_in<=0 and g.field.pack.size():
		var nearby=g.field.pack.filter(func(a): return a.visible and a.position.distance_to(g.pos)<14)
		if nearby.size():
			var animal=nearby.pick_random()
			animal.set_meta("calling",g.clock)
			play("call"+str(i),-14.,1.,"Wildlife",animal.position)
		animal_in=randf_range(3.1,7.4)
	if plant_in<=0 and g.field.decor:
		var plant=g.expedition.nearest(g.pos,7,g.field.decor.get_children())
		if plant:
			play("brush"+str(i),-19.,randf_range(.82,1.14),"World",plant.global_position)
			play(PLANTS[i],-24.,randf_range(.78,1.19),"World",plant.global_position)
		plant_in=randf_range(2.4,5.5)

# Fade in linear amplitude. Idle layers stop consuming decoder time below audibility.
func mix_layer(id,db,pitch,dt):
	var level=0. if db<=-75 else db_to_linear(db)
	var p=loops[id]
	levels[id]=lerpf(levels[id],level,1.-exp(-dt*(7. if level>levels[id] else 4.)))
	p.pitch_scale=lerpf(p.pitch_scale,pitch,1.-exp(-dt*4.))
	if levels[id]<.0002:
		if p.playing: p.stop()
	else:
		p.volume_db=linear_to_db(levels[id])
		if not p.playing: p.play()

func tick(dt,motion):
	var g=game
	var i=g.worlds.find(g.world)
	var v=g.speed.length()
	var speed=clampf(v/125.,0,1.6)
	var air=1.-smoothstep(4.,54.,g.altitude())
	var cabin=g.cabin.active
	var pilot=g.mode==1
	var interior=pilot and (g.field.one_person or cabin) and not g.menu
	var vacuum=g.mode==2 and not g.orbit.room
	var room="Habitat" if g.orbit.room else g.field.current_room
	var surface_world=g.mode==0 and room==""
	var powered=pilot and g.launched and not g.menu
	var load_ratio=clampf(v/38.,0.,1.)
	var in_air=powered and air>.12 and v>7
	if in_air and not crossing: hull("rattle",-17.,.89)
	crossing=in_air
	if powered and old_speed<2 and v>2: hull("startup",-18.,1.2)
	var boost=powered and v>48 and (g.key(KEY_SHIFT) or g.cabin.cruising)
	if boost and not was_boost:
		hull("boost",-9.,1.15 if g.mods[0] else 1.)
		if g.mods[0]: hull("jetpack",-16.,.75)
	if was_boost and not boost and powered: hull("brake",-15.)
	if powered and old_speed-v>18 and not was_boost: hull("vent",-21.,1.33)
	if (old_speed<.4 and v>.6) and vacuum: hull("jetpack",-17.)
	old_speed=v
	was_boost=boost
	var active_ship=pilot or (g.built and g.nearship() and surface_world)
	mix_layer("idle",(-12 if interior else -17) if active_ship else -80,1.+speed*.3,dt)
	mix_layer("jet",(-28+14*load_ratio+5*air) if powered and not interior else -80,.77+.48*speed,dt)
	mix_layer("muffled",((-39 if cabin else -34)+17*load_ratio) if powered and interior else -80,.85+.34*speed,dt)
	mix_layer("wind",-50+32*air*load_ratio if powered and air>.02 else -80,.78+.57*load_ratio,dt)
	mix_layer("drive",((-37 if cabin else -32)+11*load_ratio+3*speed) if powered else -80,.61+.47*load_ratio+.48*speed,dt)
	mix_layer("booster",(-16 if g.mods[0] else -20) if boost else -80,.83+.35*speed,dt)
	mix_layer("air",-21 if room=="Habitat" or cabin else -80,.87 if cabin else 1.08,dt)
	mix_layer("cave",-17 if room=="Geode" else -80,1.+.045*i,dt)
	mix_layer("suit",-17 if vacuum and room=="" else -80,1.3 if g.life<25 else 1.,dt)
	for j in range(6):
		mix_layer("biome"+str(j),-22 if surface_world and i==j else -80,1.,dt)
	if surface_world: ambient(dt,i)
	accents_in-=dt
	if accents_in<=0:
		accents_in=randf_range(4.,8.)
		if cabin: play("rattle",-24.,.86,"Cabin")
		elif room=="Habitat": play("bubble",-22.,.8,"Cabin")
		elif room=="Geode": play("ore"+str(i),-24.,1.4)
		elif not pilot and g.station.size():
			var piece=g.expedition.nearest(g.pos,7,g.station)
			if piece: play(["rattle","bubble","link","link","rattle","plating1"][piece.get_meta("type")],-23.,.86,"Cabin",piece.position)
	bump_in-=dt
	if surface_world and motion>0 and bump_in<=0 and is_instance_valid(g.target) and g.target.global_position.distance_to(g.pos)<1.38:
		bump_in=1.75
		if g.target.get_meta("tree"): surface("bark",-18.)
		else: play("ore"+str(i),-22.,.62)
	if g.life<25 and not pilot:
		alarm_in-=dt
		if alarm_in<=0:
			play("warning",-13.)
			alarm_in=5.
	steps(dt,motion)

func hush(dt):
	for id in loops: mix_layer(id,-80,1.,dt)
