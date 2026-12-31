extends Node3D
const Shapes=preload("res://visual/shapes.gd")
const WHITE="fff3d6"
const DARK="233454"
const RED="ff522a"
const GOLD="ffb72e"
const ICE="52ffec"
var cache={}
var meshes={}
func group(parent,p=Vector3.ZERO):
	var n=Node3D.new()
	parent.add_child(n)
	n.position=p
	return n

func material(c,t="paint"):
	var key=c+t
	if cache.has(key): return cache[key]
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(c)
	var spec=t in ["glass","paint","alloy"]
	m.roughness=.43 if spec else .94
	m.metallic=.16 if t=="paint" else (.6 if t=="alloy" else 0.)
	if t=="light":
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	elif t=="glass":
		m.roughness=.135
		m.metallic=.35
		m.rim_enabled=true
		m.rim=.62
		m.rim_tint=.42
	else:
		var prefix="res://"+("visual/" if t in ["soil","rock","alloy"] else "")+t
		m.albedo_texture=load(prefix+"_color.png")
		m.roughness_texture=load(prefix+"_rough.png")
		m.normal_enabled=true
		m.normal_texture=load(prefix+"_normal.png")
		m.normal_scale=.56
		m.uv1_triplanar=true
		m.uv1_scale=Vector3.ONE*(.7 if t!="rock" else .36)
		m.uv1_triplanar_sharpness=3.
		m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if spec:
			m.clearcoat_enabled=true
			m.clearcoat=.32
			m.clearcoat_roughness=.27
		if t=="felt":
			m.rim_enabled=true
			m.rim=.34
			m.rim_tint=.76
	cache[key]=m
	return m

func part(parent,p,s,c,t="paint",kind="ball"):
	var n=MeshInstance3D.new()
	if not meshes.has(kind):
		var mesh
		if kind=="crown": mesh=Shapes.crown()
		elif kind=="gem": mesh=Shapes.lathe([[-.5,.36],[-.31,.49],[.25,.415],[.415,.26],[.54,0]],6,true)
		elif kind=="ball":
			mesh=SphereMesh.new()
			mesh.radial_segments=24
			mesh.rings=15
		elif kind=="box": mesh=BoxMesh.new()
		else:
			mesh=CylinderMesh.new()
			mesh.radial_segments=6 if kind=="gem" else 24
			mesh.height=1
			mesh.top_radius=.28 if kind=="gem" else .5
		meshes[kind]=mesh
	n.mesh=meshes[kind]
	parent.add_child(n)
	n.position=p
	n.scale=s
	n.material_override=material(c,t)
	if kind=="crown": n.material_override.vertex_color_use_as_albedo=true
	if t=="light": n.cast_shadow=0
	return n

func box(parent,p,s,c,t="paint"):
	var minimum=minf(s.x,minf(s.y,s.z))
	if minimum<.034 or t=="light": return part(parent,p,s,c,t,"box")
	var key="bevel"+str(s)
	if not meshes.has(key): meshes[key]=Shapes.bevel(s,minf(.14,minimum*.32))
	return part(parent,p,Vector3.ONE,c,t,key)
func tube(parent,p,s,c,t="paint"):
	return part(parent,p,s,c,t,"tube")

var legs=[]
var arm
var head
func explorer(n):
	part(n,Vector3(0,.71,0),Vector3(.75,.9,.6),RED)
	tube(n,Vector3(0,.98,0),Vector3(.75,.2,.74),DARK)
	head=group(n,Vector3(0,1.42,0))
	part(head,Vector3.ZERO,Vector3(1.14,1.02,1.09),"e6dfce")
	part(head,Vector3(0,0,-.22),Vector3(1.04,.86,.82),DARK)
	part(head,Vector3(0,0,-.28),Vector3(.98,.79,.8),"116184","glass")
	rim(head,-.043,.548,.025,GOLD).scale.z=.95
	part(head,Vector3(0,-.08,.525),Vector3(.46,.29,.071),DARK)
	for i in range(3):
		box(head,Vector3((i-1)*.087,-.081,.56),Vector3(.044,.12,.023),ICE,"light")
	rim(n,.96,.363,.044,GOLD)
	rim(n,.55,.337,.043,DARK)
	for i in [-1,1]:
		part(head,Vector3(.17*i,.01,-.656),Vector3(.062,.19,.04),ICE,"light")
		tube(head,Vector3(.55*i,0,0),Vector3(.39,.13,.39),RED).rotation.z=PI/2
		part(head,Vector3(.62*i,0,0),Vector3(.07,.24,.24),GOLD)
		part(n,Vector3(i*.31,.715,.31),Vector3(.174,.62,.219),WHITE)
		part(n,Vector3(i*.31,.51,.35),Vector3(.183,.126,.204),RED)
		var l=group(n,Vector3(i*.195,.51,0))
		legs.append(l)
		part(l,Vector3(0,-.17,0),Vector3(.31,.48,.33),DARK)
		part(l,Vector3(0,-.375,-.05),Vector3(.36,.29,.46),WHITE)
		part(l,Vector3(0,-.462,-.05),Vector3(.352,.119,.443),DARK)
		var a=group(n,Vector3(i*.41,.91,0))
		part(a,Vector3(0,-.15,0),Vector3(.26,.5,.31),WHITE)
		part(a,Vector3(0,-.39,-.04),Vector3(.29,.32,.34),DARK)
		rim(a,-.254,.143,.029,RED)
		if i==1: arm=a
	tube(head,Vector3(-.37,.45,0),Vector3(.035,.52,.035),DARK).rotation.z=.25
	part(head,Vector3(-.43,.71,0),Vector3.ONE*.135,GOLD,"light")
	box(n,Vector3(0,.74,.33),Vector3(.54,.64,.28),DARK)
	box(n,Vector3(0,.75,.48),Vector3(.44,.46,.09),RED)
	for i in range(3): box(n,Vector3(0,.68+i*.07,.537),Vector3(.3,.032,.022),ICE,"light")
	tube(arm,Vector3(0,-.4,-.27),Vector3(.062,.86,.062),GOLD).rotation.x=PI/2
	box(arm,Vector3(0,-.4,-.63),Vector3(.15,.42,.16),"5797ae").rotation.z=-.3
	box(arm,Vector3(.07,-.56,-.63),Vector3(.19,.1,.2),ICE,"light")


func shell(parent,profile,c,t="paint"):
	var key="shell"+str(profile)
	if not meshes.has(key): meshes[key]=Shapes.lathe(profile)
	return part(parent,Vector3.ZERO,Vector3.ONE,c,t,key)

func rim(parent,height,radius,wire,c,lit=false):
	var key="rim"+str(Vector2(radius,wire))
	if not meshes.has(key):
		var ring=TorusMesh.new()
		ring.inner_radius=radius-wire
		ring.outer_radius=radius+wire
		ring.rings=48
		ring.ring_segments=10
		meshes[key]=ring
	return part(parent,Vector3.UP*height,Vector3.ONE,c,"light" if lit else "paint",key)

func ship_model(n,paint,trim,style,boost):
	var body=group(n)
	# The collar, nose and barrel terminate on separate, matching rings.
	shell(body,[[.79,.72],[.86,.83],[1.1,.94],[1.45,1.06],[1.97,1.159],[2.55,1.18],[2.94,1.15],[3.33,1.07],[3.66,.945],[3.85,.842]],paint)
	shell(body,[[3.85,.842],[3.98,.78],[4.23,.635],[4.54,.407],[4.73,.192],[4.78,.08],[4.79,0]],trim)
	shell(body,[[.38,.78],[.42,.82],[.55,.79],[.73,.67],[.79,.72]],"4b6076","alloy")
	tube(body,Vector3.UP*.466,Vector3(1.53,.13,1.53),"101934","alloy")
	rim(body,.393,.583,.022,ICE,true)
	rim(body,.388,.41,.047,DARK)
	tube(body,Vector3.UP*.381,Vector3(.53,.057,.53),"27899b","glass")
	rim(body,.44,.805,.052,GOLD)
	rim(body,.76,.71,.052,DARK)
	rim(body,3.82,.862,.044,DARK)
	rim(body,3.91,.823,.033,GOLD)
	shell(body,[[1.13,.97],[1.18,1.015],[1.43,1.092],[1.47,1.084]],trim)
	rim(body,1.49,1.078,.024,WHITE)
	rim(body,1.11,.957,.029,DARK)
	for i in range(16):
		var section=group(body)
		section.rotation.y=i*TAU/16
		box(section,Vector3(0,.604,.732),Vector3(.119,.21,.078),"8998a0","alloy").rotation.x=-.51
		part(section,Vector3(0,1.29,1.06),Vector3.ONE*.058,WHITE)
		if i%2:
			box(section,Vector3(0,1.743,1.127),Vector3(.15,.23,.048),DARK).rotation.x=.15
			for j in range(3):
				box(section,Vector3(0,1.684+.059*j,1.152+j*.009),Vector3(.1,.02,.014),ICE,"light")
	for i in [-1,1]:
		var window=group(body,Vector3(0,2.825,1.08*i))
		window.rotation.x=PI/2*i
		tube(window,Vector3.ZERO,Vector3(1.39,.24,1.39),DARK)
		rim(window,.117,.622,.064,WHITE)
		rim(window,.143,.525,.034,GOLD)
		part(window,Vector3(0,.102,0),Vector3(1.07,.364,1.07),"0d4764","glass")
		part(window,Vector3(-.196,.265,-i*.16),Vector3(.245,.029,.076),ICE,"light").rotation.y=i*.48
		for j in range(10):
			var a=j*TAU/10
			part(window,Vector3(.623*cos(a),.175,.623*sin(a)),Vector3.ONE*.05,"778893","alloy")
		var fin=group(body,Vector3(i*1.19,1.26,0))
		fin.rotation.z=i*.335
		if style==0:
			part(fin,Vector3.ZERO,Vector3(.86,2.52,1.2),trim)
			part(fin,Vector3(i*.27,.03,0),Vector3(.37,1.57,.77),paint)
		else:
			box(fin,Vector3.ZERO,Vector3(.54,2.38,1.06),trim)
			box(fin,Vector3(i*.272,.14,0),Vector3(.115,1.89,.83),paint)
			for j in range(3):
				box(fin,Vector3(i*.32,.73-j*.139,.07),Vector3(.06,.07,.55),DARK).rotation.x=.15
		part(fin,Vector3(0,-.17,.49),Vector3(.273,.635,.183),DARK)
		part(fin,Vector3(0,-.13,.562),Vector3(.135,.38,.072),ICE,"light")
		tube(fin,Vector3(0,-1.062,0),Vector3(.63,.31,.63),DARK)
		rim(fin,-1.172,.308,.037,GOLD)
		if boost:
			var pod=group(fin,Vector3(i*.55,.034,0))
			shell(pod,[[-.97,.29],[-.79,.34],[.67,.34],[.78,.31],[.97,.22],[1.11,0]],WHITE)
			rim(pod,.66,.335,.035,trim)
			tube(pod,Vector3.DOWN*.96,Vector3(.67,.25,.67),DARK)
			rim(pod,-1.04,.331,.028,ICE,true)
			part(pod,Vector3(0,.1,.328),Vector3(.134,1.07,.045),trim)
	var jet=group(n,Vector3(0,.46,0))
	if boost:
		for side in [-1,1]:
			var exhaust=group(jet,Vector3(side*2.05,-.014,0))
			exhaust.rotation.z=side*.335
			part(exhaust,Vector3.DOWN*.34,Vector3(.36,1.08,.36),ICE,"light")
			var plume=shell(exhaust,[[-2.4,.006],[-.9,.23],[-.31,.27],[.12,.233]],ICE)
			plume.material_override=ShaderMaterial.new()
			plume.material_override.shader=preload("res://visual/fire.gdshader")
			plume.cast_shadow=0
	var flame=shell(jet,[[-3.8,.015],[-2.78,.193],[-1.42,.51],[-.74,.65],[-.23,.58],[0,.599]],ICE)
	flame.material_override=ShaderMaterial.new()
	flame.material_override.shader=load("res://visual/fire.gdshader")
	flame.cast_shadow=0
	part(jet,Vector3.DOWN*.69,Vector3(.69,1.87,.69),WHITE,"light")
	var burn=OmniLight3D.new()
	jet.add_child(burn)
	burn.position.y=-.47
	burn.light_color=Color("63e8ff")
	burn.light_energy=2.1
	burn.omni_range=4.2
	jet.hide()
	return jet

func module(n,k,preview=false):
	box(n,Vector3(0,.1,0),Vector3(2.976,.28,2.976),DARK)
	box(n,Vector3(0,.25,0),Vector3(2.825,.092,2.825),WHITE)
	for i in [-1,1]: box(n,Vector3(i*1.43,.3,0),Vector3(.06,.03,2.82),ICE,"light")
	for x in [-1,1]:
		for z in [-1,1]:
			box(n,Vector3(1.25*x,.303,1.25*z),Vector3(.19,.028,.19),DARK)
			tube(n,Vector3(1.25*x,.327,1.25*z),Vector3(.082,.03,.082),GOLD)
	if k==1:
		rim(n,.45,1.28,.096,DARK)
		rim(n,.82,1.303,.054,WHITE)
		rim(n,1.32,1.298,.045,GOLD)
		tube(n,Vector3(0,.61,0),Vector3(2.64,.66,2.64),RED)
		part(n,Vector3(0,.92,0),Vector3(2.68,2.8,2.68),"248aab","glass")
		tube(n,Vector3(0,1.23,0),Vector3(2.69,.1,2.69),ICE,"light")
		box(n,Vector3(0,.94,1.24),Vector3(.94,1.44,.24),WHITE)
		box(n,Vector3(0,.89,1.38),Vector3(.69,1.2,.1),DARK)
		box(n,Vector3(0,1.06,1.445),Vector3(.49,.4,.058),"3a858c","glass")
		box(n,Vector3(.18,.68,1.449),Vector3(.17,.052,.034),GOLD)
		lettering(n,Vector3(0,1.055,1.48),"HAB",.0039)
		for j in [-1,1]: box(n,Vector3(.54*j,1.08,1.228),Vector3(.054,.57,.07),ICE,"light")
	elif k==2:
		tube(n,Vector3(0,1.15,0),Vector3(.18,1.8,.18),GOLD)
		var rack=group(n,Vector3(0,2,0))
		rack.rotation.x=.38
		for i in [-1,1]:
			box(rack,Vector3(i*.73,0,0),Vector3(1.37,.14,2.48),DARK)
			for j in range(6): box(rack,Vector3(i*.73,.102,j*.4-1),Vector3(1.26,.04,.36),"4076dc","glass")

	elif k==3:
		tube(n,Vector3(0,.56,0),Vector3(.86,.55,.86),DARK)
		tube(n,Vector3(0,1.47,0),Vector3(.19,1.6,.19),GOLD)
		tube(n,Vector3(0,2.42,0),Vector3(.92,.21,.92),DARK)
		part(n,Vector3(0,2.83,0),Vector3(.77,1.,.77),"ffdb83","light")
		tube(n,Vector3(0,3.24,0),Vector3(1.02,.18,1.02),RED)
		for side in [-1,1]: tube(n,Vector3(.38*side,2.82,0),Vector3(.069,.82,.069),DARK)
		if not preview:
			var lamp=OmniLight3D.new()
			n.add_child(lamp)
			lamp.position.y=2.83
			lamp.light_color=Color("ffcf83")
			lamp.light_energy=1.4
			lamp.omni_range=6.7
	elif k==4:
		for x in [-1,1]:
			for z in [-1,1]:
				tube(n,Vector3(x*1.29,1.72,z*1.29),Vector3(.18,2.86,.18),DARK)
				tube(n,Vector3(x*1.29,.55,z*1.29),Vector3(.3,.44,.3),GOLD)
		box(n,Vector3(0,3.08,0),Vector3(2.96,.21,2.96),DARK)
		for i in range(7):
			box(n,Vector3((i-3)*.413,3.22,0),Vector3(.404,.18,2.9),RED if i%2 else WHITE,"felt")
		box(n,Vector3(0,2.94,1.32),Vector3(2.21,.043,.086),ICE,"light")
	elif k==5:
		for side in [-1,1]:
			box(n,Vector3(side*.91,.68,0),Vector3(.95,.73,2.47),WHITE)
			box(n,Vector3(side*.91,1.02,0),Vector3(.99,.105,2.53),GOLD)
			box(n,Vector3(side*.91,1.08,0),Vector3(.85,.064,2.38),"78412e","soil")
			for i in [-1,0,1]:
				for j in [-1,1]:
					part(n,Vector3(side*.91+j*.13,1.35,i*.77),Vector3(.39,.76,.36),"42b976","felt").rotation.z=-j*.46
				part(n,Vector3(side*.91,1.72,i*.77),Vector3.ONE*.38,RED)

func galaxy(center,shade):
	var rng=RandomNumberGenerator.new()
	rng.seed=int(center.x+107)
	var n=MultiMeshInstance3D.new()
	add_child(n)
	n.position=center
	n.scale=Vector3.ONE*5.
	n.rotation=Vector3(.27,.16,.29)
	var m=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.use_colors=true
	m.mesh=QuadMesh.new()
	m.instance_count=9200
	n.multimesh=m
	n.cast_shadow=0
	var mat=ShaderMaterial.new()
	mat.shader=load("res://stars.gdshader")
	n.material_override=mat
	for i in range(m.instance_count):
		var r=pow(rng.randf(),1.32)*710
		var a=r*.007+PI*(i%2)+rng.randfn(0,.26)
		var size=rng.randf_range(2,8) if i%5 else rng.randf_range(9,24)
		var p=Vector3(cos(a)*r,rng.randfn(0,9+42*exp(-r/98.)),sin(a)*r)
		m.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*size),p))
		m.set_instance_color(i,Color(shade).lerp(Color("fff2bc"),pow(1-r/710,5)))
	return mat

func luminous_ring(parent,r,c):
	var hoop=MeshInstance3D.new()
	var mesh=TorusMesh.new()
	mesh.inner_radius=r-.034
	mesh.outer_radius=r+.034
	mesh.rings=64
	hoop.mesh=mesh
	hoop.material_override=material(c,"light")
	parent.add_child(hoop)
	return hoop

func relay_model(deck,colors):
	var base=group(deck)
	tube(base,Vector3(0,.46,0),Vector3(2.25,.35,2.25),DARK)
	tube(base,Vector3(0,.65,0),Vector3(1.93,.09,1.93),GOLD,"light")
	tube(base,Vector3(0,.82,0),Vector3(1.64,.32,1.64),WHITE)
	var rotor=group(base,Vector3(0,2.38,0))
	part(rotor,Vector3.ZERO,Vector3.ONE*.64,ICE,"light")
	for i in range(3):
		var hoop=luminous_ring(rotor,.73+i*.21,[GOLD,ICE,WHITE][i])
		hoop.rotation=Vector3(.48+i*.53,i*1.21,0)
	for i in range(6):
		var p=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/6)*1.15
		part(rotor,p,Vector3.ONE*.24,colors[i][5],"light")
		tube(base,p+Vector3.UP*.66,Vector3(.19,.62,.19),DARK)
		part(base,p+Vector3.UP*.99,Vector3.ONE*.19,colors[i][5],"light")
	return rotor

var typeface
func lettering(parent,p,txt,pixels=.0028,hue="c3fff6"):
	var tag=Label3D.new()
	parent.add_child(tag)
	if not typeface:
		typeface=FontVariation.new()
		typeface.base_font=preload("res://visual/Nunito.ttf")
		typeface.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):890.}
	tag.font=typeface
	tag.position=p
	tag.text=txt
	tag.font_size=56
	tag.pixel_size=pixels
	tag.modulate=Color(hue)
	tag.outline_size=0
	return tag

func dial(parent,p,r,title):
	var mount=group(parent,p)
	mount.scale=Vector3.ONE*r
	var drum=group(mount)
	drum.rotation.x=PI/2
	tube(drum,Vector3.ZERO,Vector3(2,.24,2),"13233a","alloy")
	rim(drum,.13,.96,.066,GOLD)
	rim(drum,.131,.86,.016,ICE,true)
	for i in range(21):
		var tick=group(mount)
		tick.rotation.z=2.24-i*.224
		box(tick,Vector3(0,.72,.14),Vector3(.036,.19 if i%5==0 else .09,.025),RED if i>16 else WHITE,"light")
	lettering(mount,Vector3(0,-.37,.153),title,.0042)
	var hand=group(mount)
	box(hand,Vector3(0,.28,.19),Vector3(.055,.8,.035),RED,"light")
	part(mount,Vector3(0,0,.22),Vector3(.22,.22,.11),WHITE)
	return hand
