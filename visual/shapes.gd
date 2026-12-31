extends RefCounted

# Build in physical units so bevel radii remain circular on thin panels.
static func bevel(size,radius):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half=size*.5
	var core=half-Vector3.ONE*radius
	var index=0
	for up in [Vector3.UP,Vector3.DOWN,Vector3.LEFT,Vector3.RIGHT,Vector3.BACK,Vector3.FORWARD]:
		var a=Vector3(up.y,up.z,up.x)
		var b=up.cross(a)
		var w=absf(a.dot(half))
		var h=absf(b.dot(half))
		for j in range(6):
			for i in range(6):
				var u=[-w,-w+radius*.52,-w+radius,w-radius,w-radius*.52,w][i]
				var v=[-h,-h+radius*.52,-h+radius,h-radius,h-radius*.52,h][j]
				var p=up*half+a*u+b*v
				var inner=p.clamp(-core,core)
				var normal=(p-inner).normalized()
				st.set_normal(normal)
				st.add_vertex(inner+radius*normal)
				if i<5 and j<5:
					for offset in [0,6,1,1,6,7]: st.add_index(index+offset)
				index+=1
	return st.commit()

# Each profile contains ascending pairs of height and radius.
static func lathe(profile,sides=48,flat=false):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in range(profile.size()):
		var ring=profile[row]
		var prev=profile[maxi(0,row-1)]
		var next=profile[mini(row+1,profile.size()-1)]
		for j in range(sides):
			var a=TAU*j/sides
			var outward=Vector3(cos(a),0,sin(a))
			if not flat:
				st.set_normal((outward*(next[0]-prev[0])+Vector3.UP*(prev[1]-next[1])).normalized())
			else: st.set_smooth_group(-1)
			st.add_vertex(outward*ring[1]+Vector3.UP*ring[0])
			if row+1<profile.size():
				var k=row*sides+j
				var l=row*sides+(j+1)%sides
				for idx in [k,l,k+sides,l,l+sides,k+sides]: st.add_index(idx)
	if flat: st.generate_normals()
	return st.commit()

static func crown():
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides=22
	for y in range(15):
		var lat=(y/14.-.5)*PI
		for x in range(sides):
			var a=TAU*x/sides
			var d=Vector3(cos(a)*cos(lat),sin(lat),sin(a)*cos(lat))
			var scallop=.045*cos(5*a+lat*2)*cos(lat)+.034*sin(7*lat+2*sin(3*a))*cos(lat)
			st.set_color(Color("6d8582").lerp(Color.WHITE,smoothstep(-.99,.55,d.y)))
			st.add_vertex(d*(.5+scallop))
			if y<14:
				var k=y*sides+x
				var l=y*sides+(x+1)%sides
				for idx in [k,l,k+sides,l,l+sides,k+sides]: st.add_index(idx)
	st.generate_normals()
	return st.commit()
