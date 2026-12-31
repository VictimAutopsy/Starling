extends Node3D
var radius=36.
var theme
var art
var cuts=[]
var nodes=[]
var noise=FastNoiseLite.new()
var rng=RandomNumberGenerator.new()
var cloud
var halo
var species
var kind
var proxy
var pending=[]
var index
var base_nodes=[]
var relief=1.65
var turf=[]
var cell_cursor=0
var resource_cursor=0
var horizon_active=false
var blooms=[]
# Bucket each crater into the cells touched by its 1.9 m brush.
var cells={}
var patches=[]
var ground_material
const STEPS=148
const PATCH=37
func register_cut(d):
	var p=d*radius
	var low=Vector3i(((p-Vector3.ONE*1.9)/4).floor())
	var high=Vector3i(((p+Vector3.ONE*1.9)/4).floor())
	for x in range(low.x,high.x+1):
		for y in range(low.y,high.y+1):
			for z in range(low.z,high.z+1):
				var cell=Vector3i(x,y,z)
				if not cells.has(cell): cells[cell]=[]
				cells[cell].append(d)

func depth(d):
	if cells.is_empty(): return 0.
	var key=Vector3i((d*radius/4).floor())
	var result=0.
	if cells.has(key):
		for q in cells[key]:
			result+=.72*maxf(0,1-d.distance_squared_to(q)*radius*radius/3.6)
	return result

func height(d):
	return maxf(radius+noise.get_noise_3dv(d*radius)*relief-depth(d),radius-3.8)
func surface(d):
	return position+d*height(d)

func dig(d):
	cuts.append(d)
	register_cut(d)
	for patch in patches:
		if patch.bounds.has_point(d*radius): update_patch(patch)
	move_grass(d)

func rebuild():
	cells.clear()
	for d in cuts: register_cut(d)
	if patches.is_empty():
		for up in [Vector3.UP,Vector3.DOWN,Vector3.RIGHT,Vector3.LEFT,Vector3.BACK,Vector3.FORWARD]:
			var a=Vector3(up.y,up.z,up.x)
			var b=up.cross(a)
			for row in range(0,STEPS,PATCH):
				for col in range(0,STEPS,PATCH):
					var mesh=MeshInstance3D.new()
					add_child(mesh)
					mesh.material_override=ground_material
					var dirs=PackedVector3Array()
					var colors=PackedColorArray()
					var heights=PackedFloat32Array()
					var bounds=AABB()
					var width=mini(PATCH,STEPS-col)
					var rows=mini(PATCH,STEPS-row)
					for y in range(row,row+rows+1):
						for x in range(col,col+width+1):
							var d=(up+a*(2.*x/STEPS-1)+b*(2.*y/STEPS-1)).normalized()
							bounds=AABB(d*radius,Vector3.ZERO) if dirs.is_empty() else bounds.expand(d*radius)
							dirs.append(d)
							heights.append(radius+noise.get_noise_3dv(d*radius)*relief)
							colors.append(Color(theme[2]).lerp(Color(theme[3]),clampf(.5+noise.get_noise_3dv(d*95),0,1)))
					patches.append({"node":mesh,"bounds":bounds.grow(1.91),"dirs":dirs,"heights":heights,"colors":colors,"width":width,"rows":rows})
	for patch in patches: update_patch(patch)
	if not turf.is_empty(): move_grass(Vector3.ZERO)

func move_grass(d):
	for i in blooms.size():
		var info=blooms[i]
		if d!=Vector3.ZERO and d.distance_to(info[0])*radius>2.36: continue
		var tr=info[1]
		tr.origin+=info[0]*height(info[0])
		info[2].set_instance_transform(info[3],tr)

func update_patch(patch):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var width=patch.width
	var idx=0
	for y in range(patch.rows+1):
		for x in range(width+1):
			var d=patch.dirs[idx]
			var delta=depth(d)
			st.set_color(Color("995641") if delta>.13 else patch.colors[idx])
			st.add_vertex(d*maxf(patch.heights[idx]-delta,radius-3.8))
			if x<width and y<patch.rows:
				for i in [0,width+1,1,1,width+1,width+2]: st.add_index(idx+i)
			idx+=1
	st.generate_normals()
	patch.node.mesh=st.commit()

func setup(source,data,id):
	art=source
	theme=data
	index=id
	kind=source.Atlas.kind(id)
	species=kind%3
	radius=[99.,73.,143.,102.,124.,96.][id] if id<6 else 74.+(id*29)%70
	rng.seed=4321+id
	noise.seed=99+id
	noise.frequency=.059
	if id>=6:
		noise.frequency=.026+.006*(id%8)
		relief=1.2+.21*(id%7)
		proxy=art.part(self,Vector3.ZERO,Vector3.ONE*radius*2.,theme[2],"rock")
		return
	realize()

# Keep only serializable resources and excavation data beyond approach range.
func retire():
	pending=snapshot()
	for child in get_children(): child.queue_free()
	nodes.clear()
	patches.clear()
	turf.clear()
	blooms.clear()
	base_nodes.clear()
	cells.clear()
	cuts=[]
	halo=null
	cloud=null
	horizon_active=false
	set_meta("close",-1)
	setup(art,theme,index)

func snapshot():
	if proxy: return pending
	var left=[]
	for n in nodes: left.append([n.position,n.get_meta("hits"),n.get_meta("tree"),n.scale])
	return [cuts,left]

func apply_snapshot(saved):
	if saved.is_empty(): saved=base_nodes
	if cuts!=saved[0]:
		cuts=saved[0]
		rebuild()
	for n in nodes: n.queue_free()
	nodes.clear()
	for entry in saved[1]:
		spawn(entry[0].normalized(),entry[2])
		if entry.size()>3: nodes.back().scale=entry[3]
		nodes.back().set_meta("hits",entry[1])
	set_meta("close",-1)

func realize():
	if proxy:
		proxy.queue_free()
		proxy=null
	var id=index
	var m=art.material("ffffff","soil").duplicate()
	m.vertex_color_use_as_albedo=true
	m.uv1_scale=Vector3.ONE*.37
	ground_material=m
	rebuild()
	halo=MeshInstance3D.new()
	add_child(halo)
	halo.mesh=SphereMesh.new()
	halo.scale=Vector3.ONE*radius*2.075
	halo.cast_shadow=0
	halo.material_override=ShaderMaterial.new()
	halo.material_override.shader=load("res://halo.gdshader")
	halo.material_override.set_shader_parameter("tint",Color(theme[6]))
	cloud=art.group(self)
	var vapor=ShaderMaterial.new()
	vapor.shader=preload("res://visual/haze.gdshader")
	for i in range(28):
		var d=direction()
		var puff=art.group(cloud,d*(radius+8+rng.randf()*6))
		puff.quaternion=Quaternion(Vector3.UP,d)
		for j in range(4):
			var size=[.63,1.,.81,.51][j]
			var lobe=art.part(puff,Vector3((j-1)*1.65,rng.randf()*.5,0),Vector3(5,(2.6+rng.randf()*1.8)*size,3.3)*sqrt(size),"ffffff","light")
			lobe.material_override=vapor
	if id%2==1:
		var ring=art.group(self)
		ring.rotation.z=.38
		var r=MeshInstance3D.new()
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in range(161):
			var p=Vector3.RIGHT.rotated(Vector3.UP,TAU*j/160)*radius
			st.add_vertex(p*1.46)
			st.add_vertex(p*1.86)
			if j<160:
				for k in [0,1,2,2,1,3]: st.add_index(2*j+k)
		r.mesh=st.commit()
		r.material_override=ShaderMaterial.new()
		r.material_override.shader=preload("res://visual/orbit.gdshader")
		r.material_override.set_shader_parameter("radius",radius)
		r.material_override.set_shader_parameter("color",Color(theme[4]))
		r.cast_shadow=0
		ring.add_child(r)
	if id==0:
		for p in [Vector3(-3,36,-4),Vector3(4,36,-9),Vector3(-8,36,-12),Vector3(9,36,-6),Vector3(-6,36,4),Vector3(2,36,-3),Vector3(-1,36,-8),Vector3(6,36,1),Vector3(-4,36,-9)]:
			spawn(Vector3(p.x,radius,p.z).normalized(),p.x in [-3.,4.,-8.,9.,-6.])
	for i in range(roundi(radius*4.8)):
		var d=direction()
		if id==0 and d.distance_to(Vector3.UP)*radius<16: continue
		spawn(d,i%2==0)
	flowers(id)
	if id>=6: base_nodes=snapshot()
	if pending.size(): apply_snapshot(pending)
	pending=[]
func direction():
	var y=rng.randf_range(-1,1)
	var a=rng.randf()*TAU
	return Vector3(sqrt(1-y*y)*cos(a),y,sqrt(1-y*y)*sin(a))
func flowers(id):
	# Small surface cells let the renderer reject grass beyond the horizon.
	var groups={}
	var blade=SphereMesh.new()
	blade.rings=4
	blade.radial_segments=6
	var m=StandardMaterial3D.new()
	m.vertex_color_use_as_albedo=true
	for i in range(4200):
		var d=direction()
		if id==0 and i<250: d=Vector3(rng.randf_range(-11,11),radius,rng.randf_range(-13,5)).normalized()
		var frame=Basis(Quaternion(Vector3.UP,d)).rotated(d,rng.randf()*TAU)
		for j in range(3):
			var fl=i%5==0 and j==1
			var s=Vector3(.16,.15,.16) if fl else Vector3(.095,.34+rng.randf()*.27,.09)
			var t=Transform3D(frame*Basis(Vector3.BACK,(1-j)*.68),d*height(d)+frame*Vector3((j-1)*.16,.28 if fl else .08,0))
			t.origin-=d*height(d)
			var cell=Vector3i((d*3.).floor())
			if not groups.has(cell): groups[cell]=[]
			var hue=Color(["ffab24","fff1bd","ff7459"][i%3] if fl else theme[2 if j==0 else 3]).lightened(.12)
			groups[cell].append([d,t.scaled_local(s),hue])
	for cell in groups:
		var batch=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.mesh=blade
		mm.instance_count=groups[cell].size()
		for idx in mm.instance_count:
			var info=groups[cell][idx]
			blooms.append([info[0],info[1],mm,idx])
			mm.set_instance_color(idx,info[2])
		batch.multimesh=mm
		batch.material_override=m
		batch.cast_shadow=0
		batch.visibility_range_end=95
		add_child(batch)
		turf.append([batch,groups[cell][0][0]*radius])
	move_grass(Vector3.ZERO)

func cull_surface(eye):
	var local=eye-position
	var ground=local.length()<radius+13.
	if not ground and not horizon_active: return
	# Spread visibility changes across frames. A whole-planet pass happens
	# only when entering or leaving ground view or restoring a save.
	var reset=ground!=horizon_active or get_meta("close",-1)==-1
	horizon_active=ground
	var reach=sqrt(maxf(0.,local.length_squared()-radius*radius))+32.
	var resource_count=nodes.size()
	for i in range(resource_count if reset else mini(10,resource_count)):
		resource_cursor=(resource_cursor+1)%resource_count
		var n=nodes[resource_cursor]
		var hidden=ground and local.distance_squared_to(n.position)>reach*reach
		if hidden!=n.get_meta("over_horizon",false):
			n.set_meta("over_horizon",hidden)
			n.visible=not hidden
	var cells_count=turf.size()
	for i in range(cells_count if reset else mini(9,cells_count)):
		cell_cursor=(cell_cursor+1)%cells_count
		var cell=turf[cell_cursor]
		cell[0].visible=not ground or local.distance_squared_to(cell[1])<(reach+8.)*(reach+8.)

func spawn(d,tree):
	var n=art.group(self,d*height(d))
	n.quaternion=Quaternion(Vector3.UP,d)
	n.scale=Vector3.ONE*rng.randf_range(.76,1.22)
	n.set_meta("tree",tree)
	n.set_meta("hits",3)
	nodes.append(n)
	if tree:
		var trunk=art.part(n,Vector3(0,1.18,0),Vector3(.74,3.34,.74),"874534","bark","gem")
		trunk.rotation.z=.068
		for root in range(3):
			var v=Vector3.RIGHT.rotated(Vector3.UP,root*2.094)
			var buttress=art.part(n,v*.29+Vector3.UP*.18,Vector3(.4,1.27,.38),"784032","bark")
			buttress.quaternion=Quaternion(Vector3.UP,(Vector3.UP-v*.71).normalized())
		var shade=Color(theme[4]).lightened(rng.randf()*.22)
		for i in [-1,1]:
			art.tube(n,Vector3(i*.49,1.77,0),Vector3(.29,1.58,.29),"884336","bark").rotation.z=-i*.9
		if species==1:
			for k in range(4):
				var width=3.44-k*.63
				art.part(n,Vector3(0,2.03+k*.62,0),Vector3(width,1.11,width),shade.lightened(k*.08).to_html(false),"felt","crown")
			return
		if species==2:
			for k in range(5):
				var top=art.part(n,Vector3(cos(k*2.5)*.61,2.91+sin(k*2.5),sin(k*2.5)*.61),Vector3(1.26,2.89,1.23),shade.lightened(k*.05).to_html(false),"felt","crown")
				top.rotation.z=-cos(k*2.5)*.44
			return
		for j in range(6):
			var a=j*2.4
			var p=Vector3(cos(a),0,sin(a))*(1-j*.14)+Vector3.UP*(2.48+j*.297)
			art.part(n,p,Vector3(2.22,1.97,2.17),shade.lerp(Color("bbeb60"),j*.07 if theme[0]=="Pippin" else .0).lightened(j*.029).to_html(false),"felt","crown")
		for j in range(6):
			var a=j*2.4
			art.part(n,Vector3(cos(a)*1.63,2.19+rng.randf()*.69,sin(a)*1.63),Vector3.ONE*.39,"ff6827")
	else:
		art.part(n,Vector3(0,.12,0),Vector3(1.86,1.23,1.59),"494a63","rock","crown")
		for k in range(4):
			var dir=Vector3.RIGHT.rotated(Vector3.UP,k*1.57)
			art.part(n,dir*.64+Vector3.UP*.14,Vector3(.7,.71,.65),"686478","rock")
		for j in range(4):
			var a=j*2.4
			var s=1.68-j*.26
			var gem=art.part(n,Vector3(.19*j*cos(a),s*.5,.19*j*sin(a)),Vector3(.52,s,.54),theme[5],"glass","gem")
			gem.rotation=Vector3(sin(a)*j*.29,a,-cos(a)*j*.29)
			art.part(gem,Vector3(.0,.395,0),Vector3(.65,.07,.65),theme[5],"light","tube")

# Intersect the radial ray with the very same triangle used by update_patch.
# On a cube face the inverse depth, not the radius, interpolates linearly.
func floor_radius(d):
	var amax=d.abs().max_axis_index()
	var normal=Vector3.ZERO
	normal[amax]=signf(d[amax])
	var u=Vector3(normal.y,normal.z,normal.x)
	var v=normal.cross(u)
	var q=d/absf(d[amax])
	var x=clampf((q.dot(u)+1.)*.5*STEPS,0.,STEPS)
	var y=clampf((q.dot(v)+1.)*.5*STEPS,0.,STEPS)
	var ix=mini(floori(x),STEPS-1)
	var iy=mini(floori(y),STEPS-1)
	var dx=x-ix
	var dy=y-iy
	var origin=normal+u*(ix*2./STEPS-1.)+v*(iy*2./STEPS-1.)
	u*=2./STEPS
	v*=2./STEPS
	if dx+dy>1.:
		origin+=u+v
		u=-u
		v=-v
		dx=1.-dx
		dy=1.-dy
	return q.length()/((1.-dx-dy)*inverse_depth(origin)+dx*inverse_depth(origin+u)+dy*inverse_depth(origin+v))

func inverse_depth(p):
	return p.length()/height(p.normalized())
