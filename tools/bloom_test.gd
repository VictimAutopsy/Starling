extends SceneTree

func _initialize(): run.call_deferred()

func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	var f=g.field
	for id in range(6):
		g.world=g.worlds[id]
		g.frame=Basis.IDENTITY
		g.pos=g.world.surface(Vector3.UP)
		g.render_view()
		for strike in range(3): g.harvest(true)
		f.enter()
		assert(f.current_room=="Geode")
		g.life=50.
		for i in [1,0,2]:
			var z=f.stocks[i].position.z
			f.local_pos=Vector3(f.bend(z),0,z)
			f.update_room(.1,Vector3.ZERO)
			f.use_room()
			assert(not f.stocks[i].visible)
			assert(f.bloom.opening==0.)
			f.update_room(1.,Vector3.ZERO)
		assert(f.deposits[id]==7)
		assert(g.life<50.)
		f.local_pos=Vector3(f.bloom.position.x,0,-12.65)
		for frame in range(90): f.update_room(.033,Vector3.ZERO)
		assert(f.bloom.resting and g.life>50.)
		if id==0 and OS.get_cmdline_user_args().has("gallery"):
			g.timer=0
			g.hud.queue_redraw()
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("/tmp/bloom.png")
		f.update_room(10.,Vector3.ZERO)
		assert(g.life==100.)
		f.leave()
		f.enter()
		assert(f.bloom.opening==1. and not f.bloom.resting)
		f.update_room(1.,Vector3.ZERO)
		assert(g.life<100.)
		f.leave()
		await process_frame
	print("BLOOM CHECKS COMPLETE")
	for player in g.fx.get_children(): player.stop()
	await process_frame
	OS.delay_msec(110)
	quit()
