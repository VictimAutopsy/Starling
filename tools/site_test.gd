extends SceneTree
var g
var b
func _initialize(): run.call_deferred()
func press(key):
	var event=InputEventJoypadButton.new()
	event.pressed=true
	event.button_index=key
	g._input(event)
func shot(name):
	if not OS.get_cmdline_user_args().has("gallery"): return
	g.hud.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/"+name+".png")
	print("Captured ",name)
func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.SAVE="user://site-check.save"
	g.bag=[20,20,6,0,0,0,0,0]
	g.walk(0.,Vector3.ZERO)
	g.render_view()
	var plant=g.field.decor.get_child(0)
	var at=plant.position
	var home=g.field.pack[0].get_meta("home")
	for i in 50:
		var dir=Vector3.UP.rotated(Vector3.RIGHT,TAU*i/50.)
		g.pos=g.world.surface(dir)
		g.frame=Basis(Vector3.RIGHT,TAU*i/50.)
		g.render_view()
		assert(plant.position.is_equal_approx(at))
		assert(g.field.pack[0].get_meta("home")==home)
	var tree=g.world.nodes[0]
	var dir=tree.position.normalized()
	g.frame=Basis(Quaternion(Vector3.UP,dir))
	g.pos=g.world.surface((tree.position+g.frame.z*2.).normalized())
	g.align_up(g.radial())
	for i in 45:
		var prev=g.pos
		g.walk(.025,Vector3.FORWARD)
		assert(g.pos.distance_to(prev)>.035)
		assert(absf(g.pos.length()-g.world.floor_radius(g.radial()))<.01)
		assert(g.jump==0)
	g.pos=g.world.surface(Vector3.UP)
	g.frame=Basis.IDENTITY
	g.render_view()
	b=g.builder
	press(JOY_BUTTON_DPAD_UP)
	assert(b.state==b.CATALOG)
	press(JOY_BUTTON_DPAD_RIGHT)
	await shot("partgrid")
	press(JOY_BUTTON_A)
	assert(b.state==b.PLACE and b.choice==1)
	press(JOY_BUTTON_DPAD_LEFT)
	assert(b.turn==3)
	press(JOY_BUTTON_Y)
	assert(not b.snapping)
	press(JOY_BUTTON_Y)
	press(JOY_BUTTON_DPAD_RIGHT)
	for i in 24:
		g.render_view()
		if b.issue=="": break
		g.frame=g.frame.rotated(g.frame.y,PI/12)
	assert(b.issue=="",b.issue)
	await shot("previewhouse")
	press(JOY_BUTTON_A)
	assert(g.station.size()==1 and g.bag[0]==18)
	press(JOY_BUTTON_A)
	assert(g.station.size()==1)
	press(JOY_BUTTON_B)
	press(JOY_BUTTON_DPAD_RIGHT)
	press(JOY_BUTTON_A)
	var found=false
	for i in 36:
		g.frame=g.frame.rotated(g.frame.y,PI/18)
		g.render_view()
		if b.joined and b.issue=="":
			found=true
			break
	assert(found,b.issue)
	press(JOY_BUTTON_A)
	assert(g.station.size()==2)
	press(JOY_BUTTON_X)
	assert(b.state==b.REMOVE)
	var first=b.selected
	press(JOY_BUTTON_DPAD_RIGHT)
	assert(first!=b.selected)
	await shot("choosepiece")
	var amount=b.refund()
	press(JOY_BUTTON_A)
	assert(g.station.size()==1 and g.station.has(first))
	assert(g.bag[0]==15+amount and g.bag[0]==g.bag[1])
	press(JOY_BUTTON_DPAD_RIGHT)
	press(JOY_BUTTON_B)
	assert(g.station.size()==1 and b.state==b.OFF)
	g.save_game()
	g.restore()
	assert(g.station.size()==1)
	g.mode=2
	g.pos=Vector3(0,119,0)
	g.frame=Basis.IDENTITY
	g.orbit.add_module(Transform3D(g.frame,g.pos+Vector3.LEFT*4.),3)
	var plan=g.orbit.project(Transform3D(g.frame,g.pos+Vector3.RIGHT*5.),4)
	g.orbit.refresh()
	g.pad.send(KEY_Y)
	assert(b.choices.size()==2)
	press(JOY_BUTTON_DPAD_RIGHT)
	assert(plan==b.selected and b.refund()==0)
	press(JOY_BUTTON_A)
	assert(g.orbit.projects.is_empty() and g.station.size()==2)
	g.pos+=Vector3.BACK*30
	var deck=g.orbit.add_module(Transform3D(g.frame,g.pos),0)
	for i in [1,2]:
		g.orbit.add_module(Transform3D(g.frame,g.pos+Vector3.RIGHT*(6 if i==1 else -6)),i)
	g.orbit.refresh()
	g.activate(deck)
	b.removal()
	assert(b.selected==deck and b.disables_relay)
	press(JOY_BUTTON_A)
	assert(g.expedition.finished and b.warned)
	press(JOY_BUTTON_A)
	assert(not g.expedition.finished and deck not in g.station)
	print("SITE CHECKS COMPLETE")
	g.shutdown()
