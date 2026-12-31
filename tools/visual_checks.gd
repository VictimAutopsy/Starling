extends SceneTree
# Deterministic camera sweeps for terrain clearance and real instrument placement.
var g
var samples=0
func _initialize(): run.call_deferred()

func probe():
	g.render_view()
	var camera=g.cam
	assert(camera.transform.is_finite())
	var p=camera.position
	var ground=g.world.surface(g.world.position.direction_to(p))
	assert(p.distance_to(g.world.position)>=ground.distance_to(g.world.position)+camera.near)
	if g.mode==0: assert(g.pos.distance_to(p)>1.45)
	samples+=1

func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	for w in g.worlds:
		g.world=w
		for d in [Vector3.UP,Vector3.LEFT,Vector3(1,-2,1).normalized()]:
			var base=Basis(Quaternion(Vector3.UP,d))
			for k in range(4): w.dig(d)
			g.pos=w.surface(d)
			for i in range(12):
				g.frame=base*Basis(Vector3.UP,i*TAU/12)
				for pitch in [-1.14,-.22,.27,.69]:
					g.pitch=pitch
					probe()
		await process_frame
	g.world=g.worlds[0]
	g.frame=Basis.IDENTITY
	g.pos=g.world.surface(Vector3.UP)
	g.bag=[24,24,24,12,12,12,12,12]
	g.craft()
	g.interact()
	assert(g.mode==1)
	for height in [0.,.1,1.,3.,7.,11.,20.,55.]:
		g.pos=g.ship.position+g.ship.basis.y*height
		g.launched=height>0
		for pitch in [-1.45,-.93,0.,.92,1.45]:
			g.frame=g.ship.basis*Basis(Vector3.RIGHT,pitch)
			for seat in [false,true]:
				g.field.one_person=seat
				probe()
				if seat:
					for n in g.field.seat.find_children("*","Label3D",true,false):
						assert(g.cam.is_position_in_frustum(n.global_position),n.text)
	print("CAMERA CHECKS COMPLETE ",samples)
	for player in g.fx.get_children(): player.stop()
	await process_frame
	OS.delay_msec(130)
	quit()
