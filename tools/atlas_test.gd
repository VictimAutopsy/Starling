extends SceneTree
var g

func _initialize(): run.call_deferred()

func capture(label):
	g.hud.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/"+label+".png")

func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.SAVE="user://atlas-check.save"
	assert(g.worlds.size()==36)
	var names=[]
	for w in g.worlds:
		assert(g.field.NAMES[w.index] not in names)
		names.append(g.field.NAMES[w.index])
		for other in g.worlds:
			if w!=other: assert(w.position.distance_to(other.position)>w.radius+other.radius+200)
	if OS.get_cmdline_user_args().has("gallery"):
		g.render_view()
		g.hud.chart=true
		g.destination=32
		await capture("sector")
		g.hud.hide()
		var stage=g.group(g,Vector3.UP*350.)
		g.cam.position=stage.position+Vector3(0,2.1,8.7)
		g.cam.look_at(stage.position+Vector3.UP*.86)
		g.box(stage,Vector3(0,-.12,0),Vector3(19,.22,4),"365070","rock")
		for i in range(6):
			g.world=g.worlds[i]
			var n=g.group(stage,Vector3((i-2.5)*2.56,.0,0))
			g.field.creature(n,i)
			if i in [3,5]: n.position.y=1.
			n.rotation.y=PI-.42
		await capture("species")
		quit()
		return
	for id in [1,3,34]:
		g.world=g.worlds[0]
		g.pos=Vector3.UP*(g.world.radius+95.)
		g.frame=Basis.looking_at(g.pos.direction_to(g.CENTERS[id]),Vector3.UP)
		g.launched=true
		g.mode=1
		g.cabin.cruise()
		var ticks=0
		while g.cabin.cruising and ticks<1500:
			g.cabin.travel(.04)
			ticks+=1
		print("Cruise to ",g.world.theme[0]," ",ticks*.04," seconds")
		assert(not g.cabin.cruising and g.world.index==id and g.altitude()>=32.)
	g.mode=0
	g.launched=false
	for id in range(36):
		g.world=g.worlds[id]
		g.frame=Basis.IDENTITY
		g.pos=g.world.surface(Vector3.UP)
		g.update_environment()
		g.fruit=1
		g.field.update_animals()
		g.field.feed()
		assert(g.field.has_trait(g.world.kind))
		assert(g.field.specialty(int(id/6)))
		assert(g.world.nodes.size()>250)
		if id==6 or id==35:
			print("Mining ",id)
			for j in range(3): g.harvest(true)
			g.field.enter()
			assert(g.field.current_room=="Geode")
			for step in range(20): g.field.update_room(.05,Vector3(-.6,0,-.8))
			g.field.use_room()
			assert(g.field.deposits[id]==1)
			g.field.leave()
		await process_frame
	g.save_game()
	g.field.records.clear()
	g.restore()
	assert(g.field.records.size()==36 and g.world.index==35)
	g.world=g.worlds[6]
	g.pos=g.world.surface(Vector3.UP)
	g.update_environment()
	assert(g.world.cuts.size()==3 and g.field.deposits[6]==1)
	assert(g.expedition.surveyed.is_empty())
	print("ATLAS CHECKS COMPLETE")
	for player in g.fx.get_children(): player.stop()
	await process_frame
	OS.delay_msec(110)
	quit()
