extends SceneTree

func _initialize(): run.call_deferred()

func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.render_view()
	var stick=InputEventJoypadMotion.new()
	stick.axis=JOY_AXIS_LEFT_Y
	stick.axis_value=-1.
	stick.device=0
	Input.parse_input_event(stick)
	Input.flush_buffered_events()
	assert(g.pad.stick(JOY_AXIS_LEFT_X)==Vector2.UP)
	var button=InputEventMouseButton.new()
	button.button_index=MOUSE_BUTTON_LEFT
	var other=InputEventJoypadMotion.new()
	other.device=1
	other.axis=JOY_AXIS_RIGHT_X
	other.axis_value=.9
	var costs=[]
	var resets=[]
	var stops=0
	var lead=g.field.pack[0]
	var stem=g.field.decor.get_child(0)
	var start=g.pos
	for i in 1200:
		var before=g.pos
		var clock=Time.get_ticks_usec()
		if i%60==0:
			button.pressed=not button.pressed
			g._input(button)
			g._input(other)
		var input=g.pad.stick(JOY_AXIS_LEFT_X)
		assert(input==Vector2.UP)
		g.walk(.025,Vector3(input.x,0,input.y))
		g.clock+=.025
		g.render_view()
		var us=Time.get_ticks_usec()-clock
		costs.append(us)
		if g.field.pack[0]!=lead:
			resets.append([i,us])
			lead=g.field.pack[0]
		if before.distance_to(g.pos)<.01: stops+=1
		if i%80==0: await process_frame
	costs.sort()
	print("Ground frames 1200, median us ",costs[600]," p99 ",costs[1188]," max ",costs[-1]," rebuilds ",resets," stalls ",stops," displacement ",g.pos.distance_to(start))
	assert(resets.is_empty() and stops==0)
	assert(is_instance_valid(stem) and g.field.decor.get_child(0)==stem)
	stick.axis_value=0.
	Input.parse_input_event(stick)
	Input.flush_buffered_events()
	assert(g.pad.stick(JOY_AXIS_LEFT_X)==Vector2.ZERO)
	print("STRIDE CHECKS COMPLETE")
	g.shutdown()
