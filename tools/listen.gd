extends SceneTree
# A controlled fly-through for checking the actual master bus without a sound device.
func _initialize():
	run.call_deferred()

func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	var rec=AudioEffectRecord.new()
	rec.format=AudioStreamWAV.FORMAT_16_BITS
	AudioServer.add_bus_effect(0,rec)
	rec.set_recording_active(true)
	g.sim_key(KEY_W,true)
	await create_timer(1.25).timeout
	g.sim_key(KEY_W,false)
	await create_timer(.95).timeout
	g.field.feed()
	await create_timer(1.4).timeout
	g.target=g.world.nodes[0]
	g.harvest(false)
	await create_timer(.55).timeout
	g.target=g.world.nodes[5]
	for i in range(3):
		g.harvest(false)
		await create_timer(.5).timeout
	g.bag=[8,8,8,0,0,0,0,0]
	g.craft()
	await create_timer(.68).timeout
	g.interact()
	await create_timer(1.7).timeout
	g.sim_key(KEY_SPACE,true)
	await create_timer(3.7).timeout
	g.sim_key(KEY_SPACE,false)
	g.sim_key(KEY_W,true)
	g.sim_key(KEY_SHIFT,true)
	await create_timer(2.8).timeout
	g.field.enter()
	await create_timer(2.1).timeout
	g.sim_key(KEY_SHIFT,false)
	g.sim_key(KEY_W,false)
	g.cabin.cruise()
	g.cabin.toggle()
	await create_timer(.9).timeout
	g.sim_key(KEY_W,true)
	await create_timer(.8).timeout
	g.sim_key(KEY_W,false)
	g.cabin.brake("Hold")
	await create_timer(1.45).timeout
	g.cabin.toggle()
	await create_timer(.6).timeout
	g.interact()
	await create_timer(2.1).timeout
	rec.set_recording_active(false)
	var result=rec.get_recording()
	print("Master bus recording: ",result.get_length())
	result.save_to_wav("/tmp/voyage-mix.wav")
	g.set_process(false)
	for p in g.fx.get_children(): p.stop()
	await process_frame
	OS.delay_msec(150)
	quit()
