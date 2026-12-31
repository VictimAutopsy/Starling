extends SceneTree
var g
func _initialize(): start.call_deferred()
func grab(id):
	g.hud.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/"+id+".png")
	print("Captured ",id)
func start():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.clock=.34
	g.walk(0,Vector3.ZERO)
	g.render_view()
	await grab("dawn")
	g.bag=[24,24,24,12,12,12,12,12]
	g.craft()
	g.menu=true
	g.timer=0
	g.mods[0]=true
	g.redesign()
	g.render_view()
	await grab("craft")
	g.menu=false
	g.interact()
	g.launched=true
	g.pos+=g.radial()*7.
	g.ship.position=g.pos
	g.ship.basis=g.frame*Basis(Vector3.RIGHT,-.46)
	g.speed=g.radial()*14
	g.render_view()
	await grab("launch")
	g.pos=Vector3(0,123,-83)
	g.ship.position=g.pos
	g.frame=Basis.looking_at(g.pos.direction_to(g.CENTERS[1]),Vector3.UP)
	g.ship.basis=g.frame*Basis(Vector3.RIGHT,-PI/2)
	g.speed=-g.frame.z*87
	g.render_view()
	await grab("deep")
	g.field.one_person=true
	g.render_view()
	await grab("glass")
	g.cabin.toggle()
	await grab("salon")
	g.cabin.toggle()
	g.interact()
	g.render_view()
	g.pos+=g.frame.x*2.6
	g.actor.transform=Transform3D(g.frame,g.pos)
	g.timer=0
	g.place(Transform3D(g.frame,g.pos-g.frame.z*3),1)
	g.place(Transform3D(g.frame,g.pos-g.frame.z*3+g.frame.x*3),2)
	g.place(Transform3D(g.frame,g.pos-g.frame.z*3-g.frame.x*3),0)
	g.render_view()
	await grab("outpost")
	g.field.enter()
	await grab("dome")
	g.field.leave()
	g.mode=0
	g.frame=Basis.IDENTITY
	g.pos=g.world.surface(Vector3.UP)
	for i in range(3): g.harvest(true)
	g.field.enter()
	await grab("deepmine")
	g.field.leave()
	for p in g.fx.get_children(): p.stop()
	await process_frame
	OS.delay_msec(140)
	quit()
