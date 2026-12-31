extends "res://art.gd"

# Each vein feeds a separate root. Only the three saved deposit bits matter.
var roots=[]
var petals=[]
var pollen=[]
var heart
var lamp
var opening=0.
var elapsed=0.
var resting=false
var progress=[0.,0.,0.]

func plant(field):
	var theme=field.game.world.theme
	var tint=theme[6]
	var ore=theme[5]
	var z=-14.65
	position=Vector3(field.bend(z),0,z)
	var mask=field.deposits[field.cave_seed]
	for i in range(3):
		var root=[]
		var vein=field.stocks[i]
		for j in range(16):
			var u=j/15.
			var depth=lerpf(vein.position.z,z,u)
			var offset=lerpf(vein.position.x-field.bend(vein.position.z),0.,u)
			var at=Vector3(field.bend(depth)+offset+.18*sin(j*1.3),.035,depth)-position
			var bud=part(self,at,Vector3.ONE*.09,tint,"light","gem")
			root.append(bud)
		roots.append(root)
		if mask&(1<<i): progress[i]=1.
	heart=group(self,Vector3.UP*1.14)
	for i in range(8):
		var a=i*TAU/8
		var stem=part(self,Vector3(.13*cos(a),.49,.13*sin(a)),Vector3(.17,1.24,.17),"238687","paint","gem")
		stem.rotation=Vector3(-.2*sin(a),0,.2*cos(a))
	for i in range(14):
		var axis=group(heart)
		axis.rotation.y=i*TAU/14
		var hinge=group(axis,Vector3(0,-.22,.1))
		petals.append(hinge)
		var leaf=part(hinge,Vector3.UP*.51,Vector3(.41,1.16,.18),ore if i%2 else tint,"paint","gem")
		part(leaf,Vector3(0,.27,.34),Vector3(.21,.41,.26),WHITE,"light","gem")
		part(leaf,Vector3(0,.12,-.39),Vector3(.14,.54,.23),tint,"light","gem")
	part(heart,Vector3.ZERO,Vector3.ONE*.42,WHITE,"light")
	lamp=OmniLight3D.new()
	heart.add_child(lamp)
	lamp.light_color=Color(tint)
	lamp.omni_range=4.
	for i in range(24):
		pollen.append(part(self,Vector3.ZERO,Vector3.ONE*.04,WHITE if i%3 else ore,"light","gem"))
	if mask==7: opening=1.


func animate(dt,mask,visitor):
	elapsed+=dt
	var charged=true
	for i in range(3):
		if mask&(1<<i): progress[i]=minf(1.,progress[i]+dt*1.25)
		if progress[i]<1.: charged=false
		for j in range(16):
			var bud=roots[i][j]
			bud.visible=progress[i]*16>j
			if bud.visible:
				bud.scale=Vector3.ONE*(.105+.045*sin(elapsed*4-j*.74))
	if charged: opening=minf(1.,opening+dt*.72)
	var bloom=smoothstep(0.,1.,opening)
	var breath=sin(elapsed*2.4)
	heart.position.y=1.14+.055*breath
	for i in range(petals.size()):
		var spread=1.04 if i%2 else 1.81
		petals[i].rotation.x=.12+bloom*spread+.06*sin(elapsed*2.4+i*.45)
	lamp.light_energy=(.34+2.1*bloom)*(1.+.15*breath)
	for i in range(pollen.size()):
		var phase=fmod(i*.371+elapsed*.23,1.)
		var angle=i*2.4+elapsed*.8
		var radius=.32+phase*.94
		var mote=pollen[i]
		mote.position=Vector3(cos(angle)*radius,.82+phase*2.35,sin(angle)*radius)
		mote.scale=Vector3.ONE*maxf(.001,.052*sin(PI*phase)*bloom)
		mote.visible=bloom>0.
	resting=opening>=1. and visitor.distance_to(position)<2.45
