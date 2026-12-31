extends SceneTree
var g
var o
var pictures=false
func _initialize(): run.call_deferred()
func snap(id):
	if not pictures: return
	g.hud.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/"+id+".png")
	print("Captured ",id)
func press(b):
	var e=InputEventJoypadButton.new()
	e.button_index=b
	e.pressed=true
	g._input(e)
func run():
	pictures=OS.get_cmdline_user_args().has("gallery")
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.SAVE="user://port-test.save"
	g.pad.active=true
	o=g.orbit
	g.walk(0,Vector3.ZERO)
	g.render_view()
	await snap("brook")
	press(JOY_BUTTON_BACK)
	assert(g.hud.chart)
	await snap("mapbook")
	press(JOY_BUTTON_B)
	press(JOY_BUTTON_START)
	assert(g.paused)
	await snap("book")
	press(JOY_BUTTON_B)
	assert(not g.paused)
	g.bag=[42,44,32,12,12,12,12,12]
	press(JOY_BUTTON_X)
	assert(g.built)
	g.pad.send(KEY_C)
	g.timer=0
	g.render_view()
	await snap("hangar")
	press(JOY_BUTTON_B)
	press(JOY_BUTTON_X)
	assert(g.mode==1)
	g.launched=true
	g.pos=Vector3(0,118,-91)
	g.frame=Basis.IDENTITY
	g.ship.position=g.pos
	g.ship.basis=Basis(Vector3.RIGHT,-PI/2)
	press(JOY_BUTTON_X)
	assert(g.mode==2)
	g.pos.x+=5
	g.actor.transform=Transform3D(g.frame,g.pos)
	g.render_view()
	press(JOY_BUTTON_DPAD_UP)
	assert(o.editing and not o.anchor)
	press(JOY_BUTTON_A)
	assert(o.projects.size()==1)
	o.tool(.05,true)
	assert(o.projects[0].get_meta("progress")==0.)
	g.pos.z-=3
	g.actor.position=g.pos
	g.timer=0
	for i in range(24): o.tool(.05,true)
	g.render_view()
	await snap("seam")
	g.save_game()
	g.restore()
	assert(o.projects.size()==1 and o.projects[0].get_meta("progress")>.33)
	for i in range(50): o.tool(.05,true)
	assert(g.station.size()==1 and g.bag[0]==35)
	press(JOY_BUTTON_Y)
	assert(o.room)
	press(JOY_BUTTON_DPAD_UP)
	press(JOY_BUTTON_DPAD_RIGHT)
	assert(o.choice==1 and o.editing)
	await snap("blue")
	press(JOY_BUTTON_A)
	assert(o.room and o.projects.size()==1)
	o.yaw=PI
	press(JOY_BUTTON_Y)
	assert(not o.room)
	g.pos=o.projects[0].position+Vector3.RIGHT*4
	for i in range(74): o.tool(.05,true)
	assert(g.station.size()==2)
	press(JOY_BUTTON_Y)
	for i in range(32): o.walk(.05,Vector3.BACK)
	assert(o.room==g.station[0])
	o.yaw=0
	o.walk(0,Vector3.ZERO)
	g.timer=0
	await snap("passage")
	o.leave()
	var t=g.station[0].transform
	for i in [2,3,4,5]:
		var offset=[Vector3.LEFT,Vector3.RIGHT,Vector3.BACK,Vector3.BACK*2][i-2]
		o.add_module(Transform3D(t.basis,t.origin+offset*6),i)
	o.refresh()
	assert(g.expedition.ready_decks.size()==1)
	g.pos=t.origin+Vector3(-13,10,14)
	g.frame=Basis.looking_at(g.pos.direction_to(t.origin+Vector3(-1,-1,2)),Vector3.UP)
	g.actor.transform=Transform3D(g.frame,g.pos)
	g.timer=0
	g.render_view()
	await snap("harbor")
	g.save_game()
	g.restore()
	assert(o.modules().size()==6 and g.expedition.ready_decks.size()==1)
	var hub=g.station[0]
	var from=hub.position+Vector3.RIGHT*4
	g.frame=Basis.IDENTITY
	g.pos=hub.position-Vector3.RIGHT*4
	o.sweep(from)
	assert(g.pos.x>hub.position.x+2.)
	o.enter(hub)
	o.start()
	assert(o.blocked(o.location())!="")
	o.close()
	o.leave()
	o.choice=4
	g.pos+=Vector3.UP*20
	o.start()
	o.command(KEY_ENTER)
	g.pos=o.projects[0].position+Vector3.RIGHT*4.
	var stock=g.bag.duplicate()
	o.tool(.05,true)
	assert(o.scrap() and stock==g.bag)
	print("PORT CHECKS COMPLETE")
	press(JOY_BUTTON_START)
	press(JOY_BUTTON_DPAD_UP)
	press(JOY_BUTTON_A)
	assert(g.closing)
