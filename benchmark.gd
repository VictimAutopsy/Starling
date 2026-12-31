extends SceneTree
func _initialize():
	var art=load("res://art.gd").new()
	root.add_child(art)
	var world=load("res://planet.gd").new()
	art.add_child(world)
	world.setup(art,["","","4fba74","c8e750","139f76","ff8a42","56c9ff"],0)
	var start=Time.get_ticks_usec()
	for i in range(16):
		var d=Vector3(sin(i*.3),1,cos(i*.3)).normalized()
		world.dig(d)
	print("AVERAGE DIG ms: ",(Time.get_ticks_usec()-start)/16000.)
	quit()
