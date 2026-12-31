extends SceneTree
func _initialize(): run.call_deferred()
func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.walk(0.,Vector3.ZERO)
	g.render_view()
	for i in 3:
		await RenderingServer.frame_post_draw
		print("Ground draw calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	g.shutdown()
