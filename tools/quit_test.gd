extends SceneTree
func _initialize(): run.call_deferred()
func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	for i in 12: await process_frame
	var button=InputEventJoypadButton.new()
	button.pressed=true
	for b in [JOY_BUTTON_START,JOY_BUTTON_DPAD_UP,JOY_BUTTON_A]:
		button.button_index=b
		g._input(button)
	assert(g.closing)
	print("CONTROLLER SHUTDOWN COMPLETE")
