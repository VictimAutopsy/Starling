extends RefCounted

const NAMES=["Deck","Habitat","Solar array","Lantern","Canopy","Planter"]
const USES=["Link platforms for a level walkway","Step inside for air and fruit","Reduce life support drain","Light a path back to camp","Build a covered walkway","Grow fruit and harvest with Use"]
const COST=[1,2,3,1,2,2]
enum {OFF, CATALOG, PLACE, REMOVE}
var state=OFF
var g
var choice=0
var turn=0
var reach=4.
var snapping=true
var joined=false
var ghost
var issue=""
var choices=[]
var index=0
var selected
var old_materials=[]
var disables_relay=false
var warned=false
var valid_mat
var bad_mat

func setup(game):
	g=game
	valid_mat=g.orbit.hologram
	bad_mat=g.orbit.invalid

func close():
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	unmark()
	if ghost: ghost.queue_free()
	ghost=null
	state=OFF
	g.render_view()

func catalog():
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	unmark()
	if ghost: ghost.queue_free()
	ghost=null
	state=CATALOG
	g.timer=0
	g.swing=0.
	g.fx.play("panel")
	g.render_view()

func begin():
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	state=PLACE
	ghost=g.group(g)
	g.module(ghost,choice,true)
	for n in ghost.find_children("*","Label3D",true,false): n.hide()
	g.fx.play("click")
	update()

func location():
	var w=g.world
	var raw=g.pos-g.frame.z*reach
	var d=w.position.direction_to(raw)
	var basis=Basis(Quaternion(g.frame.y,d))*g.frame
	var t=Transform3D(basis,w.position+d*w.floor_radius(d))
	joined=false
	if snapping:
		var best=1.85
		for n in g.station:
			if n.has_meta("hull") or n.position.distance_to(raw)>6.: continue
			for axis in g.orbit.AXES:
				var point=n.transform*(axis*3.)
				var dist=point.distance_to(raw)
				if dist<best:
					best=dist
					joined=true
					t=Transform3D(n.basis,point)
	if not joined:
		var lift=0.
		for x in [-1,1]:
			for z in [-1,1]:
				var corner=t*Vector3(1.37*x,0,1.37*z)
				var normal=w.position.direction_to(corner)
				lift=maxf(lift,w.floor_radius(normal)-corner.distance_to(w.position))
		t.origin+=basis.y*lift
	t.basis=t.basis*Basis(Vector3.UP,turn*PI/2)
	return t

func blocked(t):
	var p=t.origin
	if g.pos.distance_to(p)<2.22: return "Step back"
	if g.built and g.ship.position.distance_to(p)<3.85: return "Clear the rocket"
	for n in g.station:
		if p.distance_to(n.position)>4.4: continue
		var overlap=true
		for axis in [t.basis.x,t.basis.z,n.basis.x,n.basis.z]:
			var span=absf(axis.dot(n.basis.x))+absf(axis.dot(n.basis.z))+absf(axis.dot(t.basis.x))+absf(axis.dot(t.basis.z))
			if absf(axis.dot(p-n.position))>=1.486*span: overlap=false
		if overlap: return "Space occupied"
	for n in g.world.nodes:
		var local=t.inverse()*n.global_position
		var margin=1.48+(.36 if n.get_meta("tree") else .79)*n.scale.x
		if absf(local.x)<margin and absf(local.z)<margin and absf(local.y)<3.:
			return "Chop the tree first" if n.get_meta("tree") else "Mine the deposit first"
	for x in [-1,1]:
		for z in [-1,1]:
			var corner=t*Vector3(1.35*x,0,1.35*z)
			var gap=corner.distance_to(g.world.position)-g.world.floor_radius(g.world.position.direction_to(corner))
			if gap>1.75 or gap<-.22: return "Uneven ground"
	if g.bag[0]<COST[choice] or g.bag[1]<COST[choice]: return "Gather more materials"
	return ""

func update():
	if state!=PLACE: return
	ghost.transform=location()
	issue=blocked(ghost.transform)
	var mat=valid_mat if issue=="" else bad_mat
	if ghost.get_meta("shade",0)!=mat.get_instance_id():
		g.orbit.tint(ghost,mat)
		ghost.set_meta("shade",mat.get_instance_id())

func unmark():
	for pair in old_materials:
		if is_instance_valid(pair[0]): pair[0].material_overlay=pair[1]
	old_materials.clear()
	selected=null

func mark():
	unmark()
	selected=choices[index]
	warned=false
	disables_relay=false
	if g.expedition.finished and selected in g.station:
		var remaining=g.station.duplicate()
		remaining.erase(selected)
		var check=preload("res://expedition.gd").new()
		check.refresh(remaining,g.worlds)
		disables_relay=g.relay_deck not in check.ready_decks
	for mesh in selected.find_children("*","MeshInstance3D",true,false):
		old_materials.append([mesh,mesh.material_overlay])
		mesh.material_overlay=bad_mat
	var b=selected.basis
	var p=selected.position
	var eye=p+b*Vector3(5,6,8)
	if g.mode==2: eye=p+b*Vector3(7,8,11)
	g.cam.transform=Transform3D(Basis.looking_at(eye.direction_to(p+b.y*.55),b.y),eye)
	g.actor.hide()
	g.fx.play("click")

func removal():
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if g.orbit.editing: g.orbit.close()
	if ghost: ghost.queue_free()
	ghost=null
	g.field.restore_sight()
	g.orbit.stop_tool()
	choices.clear()
	var max_dist=14. if g.mode==2 else 10.
	for n in g.station+g.orbit.projects:
		if n.position.distance_to(g.pos)<=max_dist: choices.append(n)
	if choices.is_empty():
		close()
		g.say("Move closer to a build to remove it")
		return
	choices.sort_custom(func(a,b): return a.position.distance_squared_to(g.pos)<b.position.distance_squared_to(g.pos))
	index=0
	state=REMOVE
	g.timer=0
	mark()

func label():
	var k=selected.get_meta("type")
	if selected.has_meta("progress"): return "Plan · "+g.orbit.TYPES[k]
	return g.orbit.TYPES[k] if selected.has_meta("hull") else NAMES[k]

func refund():
	if selected.has_meta("progress") and selected.get_meta("progress")==0: return 0
	var k=selected.get_meta("type")
	return g.orbit.COST[k] if selected.has_meta("hull") or selected.has_meta("progress") else COST[k]

func command(k):
	if k==KEY_ESCAPE:
		if state==PLACE: catalog()
		else: close()
		return
	if state==REMOVE:
		if k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_A,KEY_D]:
			index=posmod(index+(-1 if k in [KEY_LEFT,KEY_UP,KEY_A] else 1),choices.size())
			mark()
		if k==KEY_ENTER:
			if disables_relay and not warned:
				warned=true
				return
			var n=selected
			close()
			if n.has_meta("progress"): g.orbit.scrap(n)
			else: g.recycle(n)
		return
	if k in [KEY_Y,KEY_DELETE]:
		removal()
		return
	if state==CATALOG:
		match k:
			KEY_LEFT,KEY_A: choice=posmod(choice-1,6)
			KEY_RIGHT,KEY_D: choice=(choice+1)%6
			KEY_UP,KEY_DOWN,KEY_W,KEY_S: choice=(choice+3)%6
			KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6: choice=k-KEY_1
			KEY_ENTER,KEY_B: begin()
		return
	match k:
		KEY_LEFT,KEY_Q: turn=posmod(turn-1,4)
		KEY_RIGHT,KEY_R: turn=(turn+1)%4
		KEY_UP: reach=minf(7.,reach+.5)
		KEY_DOWN: reach=maxf(2.5,reach-.5)
		KEY_F: snapping=not snapping
		KEY_ENTER,KEY_B:
			update()
			if issue!="":
				g.fx.play("click")
				return
			var cost=COST[choice]
			g.bag[0]-=cost
			g.bag[1]-=cost
			g.place(ghost.transform,choice)
			g.expedition.refresh(g.station,g.worlds)
			g.fx.play("build")
			g.say(NAMES[choice]+" built")
	update()

func planter():
	for n in g.station:
		if not n.has_meta("hull") and n.get_meta("type")==5 and n.position.distance_to(g.pos)<2.7: return n
	return null
