extends RefCounted
var g
var active=false
var device=0
var selection=0
var workshop=0
var synthetic=false

func setup(game):
	g=game
	active=not Input.get_connected_joypads().is_empty() or OS.get_cmdline_user_args().has("deck")
	if not Input.get_connected_joypads().is_empty(): device=Input.get_connected_joypads()[0]
	Input.joy_connection_changed.connect(connection)

func connection(id,connected):
	if connected:
		if id!=device and using_sticks(): return
		active=true
		device=id
	elif id==device:
		active=false
		g.paused=true

# "active" selects prompt artwork. Keyboard or trackpad events must never
# interrupt a physical control that is already held.
func button(id): return Input.is_joy_button_pressed(device,id)
func axis(id): return Input.get_joy_axis(device,id)
func using_sticks():
	return stick(JOY_AXIS_LEFT_X).length_squared()>.001 or stick(JOY_AXIS_RIGHT_X).length_squared()>.001
func stick(id):
	var v=Vector2(axis(id),axis(id+1))
	return v.normalized()*clampf((v.length()-.18)/.82,0.,1.)
func held(k):
	match k:
		KEY_SPACE:return button(JOY_BUTTON_A)
		KEY_CTRL:return button(JOY_BUTTON_B)
		KEY_SHIFT:return button(JOY_BUTTON_LEFT_SHOULDER)
		KEY_X:return button(JOY_BUTTON_RIGHT_SHOULDER)
		KEY_F:return g.mode==1 and axis(JOY_AXIS_TRIGGER_LEFT)>.42
	return false

func actions():
	var rows=[["Resume",KEY_ESCAPE]]
	if g.orbit.room or g.field.current_room!="" or g.cabin.active:
		rows.append(["Leave room",KEY_L if g.cabin.active else KEY_Z])
	else:
		if g.mode==0: rows.append_array([["Build rocket",KEY_R],["Feed animal",KEY_N],["Scan for ore",KEY_V]])
		if g.mode==1: rows.append_array([["Crew cabin",KEY_L],["Cruise",KEY_J],["Route power",KEY_P]])
		if g.mode==2: rows.append_array([["Station plans",KEY_B],["Transmit",KEY_T]])
		if g.mode!=1: rows.append(["Recycle",KEY_Y])
		if g.built: rows.append(["Ship paint & upgrades",KEY_C])
		rows.append_array([["Star chart",KEY_I],["Target base",KEY_G],["Save",KEY_F5],["Load",KEY_F9],["Backup save",KEY_F8]])
	rows.append_array([["Sound",KEY_M],["Controls",KEY_H],["Quit game",KEY_END]])
	return rows

func send(k):
	if k==0: return
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	synthetic=true
	g._input(e)
	synthetic=false

func event(e):
	if (e is InputEventJoypadMotion or e is InputEventJoypadButton) and e.device!=device and using_sticks():
		return true
	if e is InputEventJoypadMotion:
		if absf(e.axis_value)>.35:
			active=true
			device=e.device
		return true
	if not e is InputEventJoypadButton:
		if not synthetic and (e is InputEventKey or e is InputEventMouseButton) and not using_sticks(): active=false
		return false
	active=true
	device=e.device
	if not e.pressed: return true
	var b=e.button_index
	var arrows={JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT}
	var k=arrows.get(b,0)
	if g.paused:
		paused_input(KEY_ENTER if b==JOY_BUTTON_A else KEY_ESCAPE if b in [JOY_BUTTON_B,JOY_BUTTON_START] else k)
	elif g.builder.state!=g.builder.OFF or g.orbit.editing:
		var edit={JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_X:KEY_Y,JOY_BUTTON_Y:KEY_F}
		send(edit.get(b,k))
	elif g.hud.mixer or g.cabin.hold_open or g.cabin.bench_open:
		send(KEY_SPACE if b==JOY_BUTTON_A else KEY_ESCAPE if b in [JOY_BUTTON_B,JOY_BUTTON_START] else k)
	elif g.hud.chart or g.hud.help:
		send({JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_BACK:KEY_ESCAPE,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_DPAD_RIGHT:KEY_TAB,JOY_BUTTON_DPAD_LEFT:KEY_G}.get(b,0))
	elif g.menu:
		if k in [KEY_UP,KEY_DOWN]: workshop=posmod(workshop+(1 if k==KEY_DOWN else -1),7)
		if b==JOY_BUTTON_A: send(KEY_1+workshop)
		if b in [JOY_BUTTON_B,JOY_BUTTON_START]: send(KEY_ESCAPE)
	elif b==JOY_BUTTON_START:
		selection=0
		send(KEY_ESCAPE)
	elif g.orbit.room:
		send({JOY_BUTTON_Y:KEY_Z,JOY_BUTTON_X:KEY_E,JOY_BUTTON_DPAD_UP:KEY_B}.get(b,0))
	elif g.cabin.active:
		send({JOY_BUTTON_Y:KEY_L,JOY_BUTTON_X:KEY_E,JOY_BUTTON_RIGHT_SHOULDER:KEY_X}.get(b,0))
	elif g.field.current_room!="":
		send({JOY_BUTTON_Y:KEY_Z,JOY_BUTTON_X:KEY_E,JOY_BUTTON_DPAD_DOWN:KEY_Q}.get(b,0))
	elif g.mode==0 and b==JOY_BUTTON_DPAD_LEFT:
		g.scan(button(JOY_BUTTON_LEFT_SHOULDER))
	elif g.mode==0 and b==JOY_BUTTON_DPAD_RIGHT:
		send(KEY_Y)
	elif g.mode==0 and b==JOY_BUTTON_X and not g.built and not g.builder.planter():
		send(KEY_R)
	elif g.mode==0 and b==JOY_BUTTON_Y and g.field.nearby and not g.field.portal and not g.field.habitat:
		send(KEY_N)
	else:
		send({JOY_BUTTON_A:KEY_SPACE,JOY_BUTTON_X:KEY_E,JOY_BUTTON_Y:KEY_Z,JOY_BUTTON_BACK:KEY_I,JOY_BUTTON_DPAD_UP:KEY_J if g.mode==1 else KEY_B,JOY_BUTTON_DPAD_DOWN:KEY_L if g.mode==1 else KEY_Q,JOY_BUTTON_DPAD_RIGHT:KEY_TAB,JOY_BUTTON_DPAD_LEFT:KEY_G,JOY_BUTTON_RIGHT_SHOULDER:KEY_X}.get(b,0))
	return true

func paused_input(k):
	var rows=actions()
	if k in [KEY_UP,KEY_W,KEY_DOWN,KEY_S]: selection=posmod(selection+(1 if k in [KEY_DOWN,KEY_S] else -1),rows.size())
	if k in [KEY_ESCAPE,KEY_ENTER,KEY_SPACE]:
		var keycode=KEY_ESCAPE if k==KEY_ESCAPE else rows[selection%rows.size()][1]
		g.paused=false
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
		if keycode==KEY_END: g.shutdown()
		elif keycode!=KEY_ESCAPE: send(keycode)

func aim(dt):
	var v=stick(JOY_AXIS_RIGHT_X)
	if v.length()<.001: return
	var mouse=InputEventMouseMotion.new()
	mouse.relative=v*dt*Vector2(885,665)
	g._input(mouse)
