extends Control
var mixer=false
var channel=0
var listen_index=0
var help=false
var chart=false
var g
var font=FontVariation.new()
var bold=FontVariation.new()
const LIGHT=Color("f9fff9")
const GOLD=Color("ffd073")
const MINT=Color("90e9ca")
const SUB=Color("f0d8c7")
const BG=Color("302337fa")
var w
var h
func _ready():
	font.base_font=preload("res://visual/Nunito.ttf")
	font.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):750.}
	bold.base_font=font.base_font
	bold.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):950.}

func panel(x,y,a,b,c=BG,r=16):
	if a<=0 or b<=0: return
	var s=StyleBoxFlat.new()
	s.bg_color=c
	s.set_corner_radius_all(r)
	s.corner_detail=10
	if c==BG:
		s.set_border_width_all(2)
		s.border_color=Color("ffd285")
		s.shadow_size=8
		s.shadow_offset=Vector2(0,4)
		s.shadow_color=Color("06152c47")
	draw_style_box(s,Rect2(round(x),round(y),a,b))

func label(x,y,s,size=16,c=LIGHT):
	draw_string(bold if size>=18 else font,Vector2(round(x),round(y)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)
func center(y,s,size=16,c=LIGHT):
	var face=bold if size>=18 else font
	label((w-face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)/2,y,s,size,c)
func world_icon(p,id,r):
	var t=g.THEMES[id]
	var base=Color(t[2])
	draw_circle(p,r+3,Color("0a1934"),true,-1,true)
	draw_circle(p,r,base,true,-1,true)
	draw_circle(p+Vector2(-.17,-.19)*r,r*.78,Color(t[3]),true,-1,true)
	draw_circle(p+Vector2(.25,-.26)*r,r*.26,base.lightened(.3),true,-1,true)
	draw_circle(p+Vector2(-.24,.31)*r,r*.18,base,true,-1,true)
	draw_arc(p,r,-2.86,-.45,26,Color("ffffe1"),1.6,true)
	if id%2==1:
		var line=PackedVector2Array()
		for i in range(29):
			var a=PI*i/28.
			line.append(p+Vector2(cos(a)*1.48,sin(a)*.35).rotated(-.32)*r)
		draw_polyline(line,GOLD,r*.17,true)

func gem(p,c):
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,-10),p+Vector2(8,-2),p+Vector2(5,6),p+Vector2(-5,6),p+Vector2(-8,-2)]),c)
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,-10),p+Vector2(-1,6),p+Vector2(-8,-2)]),c.lightened(.56))
	draw_line(p+Vector2(0,-10),p+Vector2(8,-2),Color.WHITE,1.2,true)

const PAPER=Color("fff1c8")
const INK=Color("342538")
const POP=Color("c3412f")
const SEA=Color("176264")

func disc(p,r,c):
	draw_circle(p,r,c,true,-1,true)

func star(p,r,c):
	var pts=PackedVector2Array()
	for i in range(8): pts.append(p+Vector2.UP.rotated(PI*i/4.)*r*(1. if i%2==0 else .32))
	draw_colored_polygon(pts,c)

func paper(x,y,a,b):
	panel(x,y+5,a,b,INK,19)
	panel(x,y,a,b,PAPER,19)
	draw_line(Vector2(x+16,y+7),Vector2(x+a-16,y+7),Color("fffbe0"),2,true)
	for i in range(8):
		draw_line(Vector2(x+a-14-i*11,y+b-12),Vector2(x+a-18-i*11,y+b-8),Color("dcab726a"),2,true)

func patch(p):
	disc(p+Vector2.DOWN*4,49,INK)
	disc(p,49,PAPER)
	disc(p,44,POP)
	disc(p,40,Color("28425a"))
	star(p+Vector2(24,-19),6,GOLD)
	star(p+Vector2(-27,-13),4,PAPER)
	disc(p+Vector2(0,20),17,POP)
	for side in [-1,1]:
		disc(p+Vector2(24*side,0),9,GOLD)
	disc(p,28,PAPER)
	disc(p+Vector2(0,2),23,INK)
	disc(p+Vector2(0,4),20,SEA)
	disc(p+Vector2(0,7),17,Color("202339"))
	for side in [-1,1]:
		draw_line(p+Vector2(7*side,2),p+Vector2(7*side,9),LIGHT,4,true)
	draw_arc(p,19,3.65,4.62,15,Color("a6f9ff"),3,true)
	draw_arc(p,37,.78,2.36,20,POP,4,true)

func meters():
	var title=g.world.theme[0] if g.altitude()<42 else "Deep space"
	if g.field.current_room!="": title=g.field.current_room
	if g.orbit.room: title=g.orbit.TYPES[g.orbit.room.get_meta("type")]
	panel(61,34,218,74,INK,35)
	label(127,66,title,23,PAPER)
	panel(128,79,87,11,Color("73535b"),6)
	panel(128,79,87*g.life*.01,11,MINT if g.life>25 else Color.CORAL,6)
	label(220,91,"%d%%"%ceili(g.life),16)
	patch(Vector2(73,69))
	if g.life<25:
		paper(35,130,254,49)
		label(51,162,("↓" if g.pad.active else "Q")+"  Eat fruit" if g.fruit>0 else "Return to shelter",18,POP)

func ribbon(text,y):
	var width=bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+64
	panel(w*.5-width*.5,y-32,width,49,INK,23)
	star(Vector2(w*.5-width*.5+17,y-9),7,GOLD)
	star(Vector2(w*.5+width*.5-17,y-9),7,GOLD)
	center(y,text,19,PAPER)

func _draw():
	g=get_parent()
	w=get_viewport_rect().size.x
	h=get_viewport_rect().size.y
	if g.paused:
		pause_menu()
		return
	if g.builder.state!=g.builder.OFF: construction()
	elif mixer: mix_view()
	elif chart: cargo()
	elif help: guide_page()
	elif g.orbit.editing: plans()
	elif g.orbit.room:
		meters()
		var k=g.orbit.room.get_meta("type")
		var use=["Plan","Pick fruit","Plan","Next planet","Plan","Make copper"][k]
		ribbon(("X  "+use+"     ↑  Extend     Y  Spacewalk") if g.pad.active else "E  "+use+"     B  Extend     Z  Spacewalk",h-47)
	elif g.cabin.active: cabin_view()
	elif g.field.current_room!="": interior()
	elif g.menu: workshop()
	else: play()
	if g.timer>0 and not (help or chart or mixer or g.orbit.editing):
		ribbon(g.note,59 if not g.menu else h-32)

func pause_menu():
	draw_rect(Rect2(0,0,w,h),Color("261931a8"))
	var rows=g.pad.actions()
	var x=w*.5-211
	var y=h*.5-rows.size()*17-58
	paper(x,y,422,rows.size()*34+116)
	label(x+37,y+49,"Starling",32,INK)
	star(Vector2(x+190,y+32),14,POP)
	label(x+259,y+44,"Flight manual",18,SEA)
	for i in rows.size():
		var b=y+85+34*i
		if i==g.pad.selection: panel(x+21,b-25,380,32,POP,13)
		label(x+42,b,rows[i][0],20,PAPER if i==g.pad.selection else INK)
		if i==g.pad.selection: star(Vector2(x+375,b-10),10,PAPER)
	label(x+38,y+rows.size()*34+96,"D-pad   Choose       A   Select       B   Back" if g.pad.active else "Arrows   Choose      Enter   Select      Esc   Back",16,SEA)

func guide_page():
	var x=w*.5-345
	var y=h*.5-285
	paper(x,y,690,570)
	label(x+39,y+53,"Pilot’s handbook",31,INK)
	var lines=["Sticks    Move and look","A / B    Jump or rise / descend","RT / LT    Harvest or weld / dig or aim in flight","X    Build rocket, board, leave ship or interact","Y    Enter, exit, feed or change flight camera","LB / RB    Run or boost / brake","↑    Build on land, cruise in flight, plan in a suit","↓    Eat fruit or enter the crew cabin","← / →    Scan / remove part or target in space","View    Star chart       Menu    Save, tools and settings","Plans    ← → part, ↑ ↓ port, A project, B cancel","Fly within 5 m of a projection and hold RT to weld."] if g.pad.active else ["WASD + mouse    Move and look      Shift    Boost","Space / Ctrl    Jump or rise / descend","Left / right mouse    Harvest or weld / dig","Q    Eat    N    Feed    R    Craft rocket    E    Use or board","Z    Enter, exit or change view     L    Cabin    J    Cruise","C    Customize   X    Brake    F    Aim    Tab    Target","I    Chart   G    Base    V    Scan   Shift + V    Trees","B    Build menu    Y    Choose a piece to remove","B in orbit    Open plans    T    Transmit from airlock","Arrows    Choose part and port    Enter    Project","Exit with Z, fly within 5 m and hold left mouse to weld.","F5    Save    F9    Load    F8    Backup    M    Sound"]
	for i in lines.size(): label(x+39,y+99+34*i,lines[i],19,INK)
	label(x+39,y+538,"B    Close" if g.pad.active else "H    Close",18,POP)

func plans():
	var o=g.orbit
	var x=30
	var y=h*.5-254
	paper(x,y,320,508)
	label(x+22,y+46,"Station plans",28,INK)
	label(x+23,y+76,"←  Part  →       ↑  Port  ↓" if o.anchor else "←   Choose a part   →",18,SEA)
	for i in range(6):
		var row=y+118+i*39
		if i==o.choice: panel(x+12,row-28,296,37,SEA,13)
		disc(Vector2(x+35,row-9),11,Color(o.ACCENT[i]))
		star(Vector2(x+35,row-9),7,PAPER)
		label(x+57,row,o.TYPES[i],21,PAPER if i==o.choice else INK)
	label(x+24,y+361,o.USES[o.choice],16,INK)
	var cost=o.COST[o.choice]
	label(x+24,y+397,"Wood  %d/%d       Clay  %d/%d"%[g.bag[0],cost,g.bag[1],cost],18,POP)
	var problem=o.blocked(o.location())
	label(x+24,y+434,problem if problem else "Weld from outside in your suit",17,SEA if not problem else POP)
	if not o.room: label(x+24,y+455,"X   Remove" if g.pad.active else "Y   Remove",16,POP)
	label(x+24,y+480,"A   Project       B   Cancel" if g.pad.active else "Enter   Project    Esc   Cancel",18,INK)

func play():
	var pad=g.pad.active
	var f=g.field
	var o=g.orbit
	meters()
	var x=w-322
	if g.mode==1:
		var dest=g.THEMES[g.destination][0] if g.beacon<0 else "Station"
		paper(x,26,296,95)
		world_icon(Vector2(x+46,72),g.destination,26.)
		label(x+92,66,dest+"   %d m"%roundi(g.pos.distance_to(g.goal())),21,INK)
		label(x+92,97,"%d m/s     Alt %d m"%[g.speed.length(),maxf(0,g.altitude())],17,SEA)
		if g.launched: marker(g.goal(),dest)
		if f.one_person:
			draw_arc(Vector2(w/2,h/2),9,0,TAU,32,MINT,2,true)
		else: ribbon("A  Rise     B  Descend     X  Exit     Y  View     ↓  Cabin" if pad else "Space  Rise     Ctrl  Descend     E  Exit     Z  View     L  Cabin",h-44)
		return
	if g.built and not g.nearship(): marker(g.ship.position,"Rocket")
	if g.mode==2:
		var job=g.expedition.nearest(g.pos,10000,o.projects)
		var nearby=o.nearest(g.pos)
		paper(x,26,296,102)
		label(x+20,64,"Station kit",23,INK)
		label(x+20,99,"Wood  %d     Clay  %d"%[g.bag[0],g.bag[1]],19,SEA)
		if not job and g.expedition.surveyed.size()==6 and not g.expedition.finished:
			ribbon(("Menu   Transmit" if pad else "T   Transmit") if g.expedition.ready_decks else "Join an airlock, greenhouse and power plant",h-113)
		if job:
			var dist=g.pos.distance_to(job.position)
			var progress=job.get_meta("progress")
			var kind=job.get_meta("type")
			if dist>5.45: marker(job.position,o.TYPES[kind])
			var verb=("Hold RT" if pad else "Hold left mouse") if dist<5.45 else "Approach  %d m"%ceili(dist)
			ribbon(verb+"   •   "+("Fit frame" if progress<.33 else "Weld hull" if progress<.66 else "Seal roof")+"   %d%%"%floori(progress*100.),h-127)
			panel(w/2-130,h-100,260,10,INK,5)
			panel(w/2-130,h-100,260*progress,10,MINT,5)
		var actions=["↑  Plans" if pad else "B  Plans"]
		if nearby: actions.append("Y  Enter" if pad else "Z  Enter")
		if g.nearship(): actions.append("X  Board" if pad else "E  Board")
		actions.append("Menu  Tools" if pad else "Y  Recycle")
		ribbon("      ".join(actions),h-43)
		return
	if not g.built:
		paper(x-9,27,305,125)
		label(x+14,67,"Build a rocket",24,INK)
		for i in range(3):
			var a=x+12+i*91
			var need=[6,3,6][i]
			var tone=SEA if g.bag[i]>=need else POP
			label(a,99,["Wood","Clay","Copper"][i],17,INK)
			gem(Vector2(a+9,122),[Color("a36c38"),Color("e87549"),Color("e8a031")][i])
			label(a+25,130,"%d/%d"%[g.bag[i],need],19,tone)
	else:
		paper(x-40,26,336,102)
		label(x-18,66,g.expedition.objective(g)[1].replace("Connect modules 1, 2, 3","Connect three rooms"),21,INK)
		label(x-18,102,("↑ Build" if pad else "B Build")+"   •   Wood %d   Clay %d"%[g.bag[0],g.bag[1]],17,SEA)
	if g.scan_time>0 and is_instance_valid(g.scanner_target): marker(g.scanner_target.global_position,"Signal")
	var actions=[]
	if g.bag[0]>=6 and g.bag[1]>=3 and g.bag[2]>=6 and not g.built: actions.append("X  Craft" if pad else "R  Craft")
	if g.nearship(): actions.append("X  Board" if pad else "E  Board")
	if g.target:
		actions.append(("RT  " if pad else "LMB  ")+("Chop" if g.target.get_meta("tree") else "Mine")+"  %d/3"%g.target.get_meta("hits"))
	if f.portal or f.habitat: actions.append("Y  Enter" if pad else "Z  Enter")
	elif f.nearby: actions.append(f.NAMES[f.species] if f.species in f.records else ("Y  Feed " if pad else "N  Feed ")+f.NAMES[f.species])
	actions.append("LT  Dig" if pad else "RMB  Dig")
	if g.builder.planter(): actions.append("X  Harvest" if pad else "E  Harvest")
	actions.append("↑  Build" if pad else "B  Build")
	ribbon("     ".join(actions),h-45)

func marker(p,s):
	var local=g.cam.to_local(p)
	if local.length()<.05: return
	var uv=Vector2(w,h)*.5
	if local.z>=-.1:
		var dir=Vector2(local.x,-local.y)
		uv+=(dir.normalized() if dir.length()>.01 else Vector2.RIGHT)*w*2
	else: uv=g.cam.unproject_position(p)
	var bw=maxf(102,font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+48)
	uv=uv.clamp(Vector2(bw/2+22,310 if uv.x<375 else 212),Vector2(w-bw/2-22,h-214))
	if g.mode==2 and absf(uv.x-w*.34)<134 and absf(uv.y-h*.5)<166:
		uv.x=maxf(80.,w*.34-160.)
	draw_arc(uv,8,0,TAU,26,GOLD,2.2,true)
	uv.y-=34
	panel(uv.x-bw/2,uv.y-15,bw,31,BG,15)
	label(uv.x-bw/2+22,uv.y+5,s,15,GOLD)
func workshop():
	var x=w-448
	var y=h/2-290
	paper(x,y,420,580)
	label(x+26,y+51,"Rocket workshop",29,INK)
	star(Vector2(x+374,y+39),19,POP)
	var names=["Hull","Trim","Fins","Twin boosters","Rebreather","Med bay","Markings"]
	var notes=["66% more boost","Half suit drain","Heal aboard"]
	for i in range(7):
		var row=y+[101,151,201,272,343,414,493][i]
		var active=g.pad.active and g.pad.workshop==i
		if active: panel(x+13,row-31,394,44,Color("f6cb8a"),12)
		disc(Vector2(x+41,row-10),15,POP if active else SEA)
		label(x+34,row-3,("A" if active else "·") if g.pad.active else str(i+1),18,PAPER)
		label(x+68,row,names[i],20,INK)
		if i<2:
			for j in range(6):
				var p=Vector2(x+178+j*39,row-10)
				disc(p,13,INK)
				disc(p,11,Color(g.PALETTE[j]))
				if j==[g.paint,g.trim][i]: draw_arc(p,16,0,TAU,32,POP,3,true)
		elif i==2: label(x+178,row,["Teardrop","Racer"][g.style],19,SEA)
		elif i==6: label(x+187,row,g.field.NAMES[g.field.stripe] if g.field.stripe>=0 else "None",19,SEA)
		else:
			var a=1+(i-3)*2
			var b=(a+1)%6
			label(x+222,row,notes[i-3],17,SEA)
			label(x+68,row+28,"Installed" if g.mods[i-3] else "%s   %d/3       %s   %d/3"%[g.THEMES[a][1],g.bag[a+2],g.THEMES[b][1],g.bag[b+2]],17,POP)
	label(x+29,y+552,"↑ ↓   Select      A   Change      B   Close" if g.pad.active else "Press a number to change       C   Close",17,INK)

func cargo():
	var x=w/2-376
	var y=h/2-263
	paper(x,y,752,526)
	var page=int(g.destination/6)
	label(x+35,y+55,"%d/6   "%(page+1)+g.Atlas.SECTORS[page],26,INK)
	label(x+260,y+51,"Wood  %d     Clay  %d     Fruit  %d     Rooms  %d"%[g.bag[0],g.bag[1],g.fruit,g.station.size()],18,SEA)
	for col in range(2):
		var px=x+31+col*355
		label(px,y+109,"Clover galaxy" if col==0 else "Violet galaxy",22,POP)
		for i in range(3):
			var id=page*6+col*3+i
			var row=y+164+i*93
			var t=g.THEMES[id]
			if id==g.destination and g.beacon<0: panel(px-7,row-39,337,80,Color("f8cf8f"),16)
			world_icon(Vector2(px+36,row),id,15.+g.worlds[id].radius*.08)
			label(px+86,row-4,t[0],22,INK)
			label(px+86,row+22,t[1]+"  ×"+str(g.bag[2+g.worlds[id].kind]),17,SEA)
			label(px+216,row-5,"%.1f km"%(g.pos.distance_to(g.CENTERS[id])/1000.),17,INK)
			label(px+216,row+21,"Ø %d m"%int(g.worlds[id].radius*2)+("  ✓" if id in g.visited else ""),16,POP)
	var target=g.destination
	var status="Active" if target in g.field.records else "Feed"
	label(x+35,y+423,"%s   •   %s   /   %s"%[g.field.NAMES[target],status,g.Atlas.benefit(target)],17,SEA)
	label(x+35,y+455,"Wildlife %d/36      Landings %d/36      Aurora samples %d/6"%[g.field.records.size(),g.visited.size(),g.expedition.surveyed.size()],17,SEA)
	label(x+35,y+493,"↑ ↓  Sector    →  Planet    ←  Station    B  Close" if g.pad.active else "↑ ↓  Sector     ← →  Planet     G  Station     I  Close",18,INK)

func interior():
	var f=g.field
	meters()
	var cave=f.current_room=="Geode"
	var hint="Harvest fruit" if f.crop_time<=0 else "Growing   %ds"%ceili(f.crop_time)
	if cave:
		var count=0
		for n in f.stocks:
			if n.visible: count+=1
		if count==0:
			var status="Follow the lights to the Lantern Bloom"
			if f.bloom.opening<1.: status="Lantern Bloom awakening"
			elif f.bloom.resting: status="Lantern Bloom   •   "+("Life full" if g.life>=100 else "Restoring life")
			ribbon(status+("      Y  Exit" if g.pad.active else "      Z  Exit"),h-46)
			return
		hint="Mine "+g.world.theme[1]+"   ×"+str(count)
	ribbon(("X  "+hint+"      ↓  Eat      Y  Exit") if g.pad.active else "E  "+hint+"      Q  Eat      Z  Exit",h-46)

func mix_input(k):
	var f=g.fx
	if k in [KEY_UP,KEY_W,KEY_DOWN,KEY_S]:
		channel=posmod(channel+(-1 if k in [KEY_UP,KEY_W] else 1),5)
		listen_index=0
	elif k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:
		f.set_gain(channel,f.gains[channel]+(-5 if k in [KEY_A,KEY_LEFT] else 5))
	elif k==KEY_SPACE:
		var i=listen_index%6
		var id=[["ignite","boost","brake","vent","landing","startup"][i],f.PLANTS[i],"call"+str(i),"ore"+str(i),["hatch","latch","panel","rubber1","plating1","build"][i]][channel]
		f.play(id,-10,1.,f.BUSES[channel])
		listen_index+=1

func mix_view():
	var x=w/2-264
	var y=h/2-221
	panel(0,0,w,h,Color("06102791"),0)
	panel(x,y,528,442)
	label(x+32,y+51,"Sound mixer",28)
	label(x+32,y+82,"↑ ↓   Channel      ← →   Level      A   Audition" if g.pad.active else "W / S    Channel       A / D    Level       Space    Audition",15,SUB)
	for i in range(5):
		var top=y+105+52*i
		if channel==i: panel(x+17,top,494,46,Color("674357"),10)
		label(x+32,top+29,g.fx.BUSES[i],17)
		panel(x+148,top+19,259,9,Color("09182a"),4)
		if g.fx.gains[i]>0: panel(x+148,top+19,259*g.fx.gains[i]/100.,9,MINT,4)
		label(x+432,top+29,"%d%%"%g.fx.gains[i],16,GOLD)
	label(x+32,y+405,"B    Save mix" if g.pad.active else "M    Save mix and return",16,GOLD)

func cabin_view():
	var c=g.cabin
	panel(26,18,247,71)
	label(45,45,"STARLING    /    CREW CABIN",14,GOLD)
	label(45,72,"Life   %d%%     Hold   %d/%d"%[ceili(g.life),c.total(),c.capacity()],16)
	panel(w-281,18,255,71)
	label(w-261,45,"CRUISE   •   %d m/s"%g.speed.length() if c.cruising else "HOLDING POSITION" if g.launched else "LANDED",14,MINT)
	var target=g.THEMES[g.destination][0] if g.beacon<0 else "Base "+str(g.beacon+1)
	label(w-261,72,"%s   /   %d m"%[target,g.pos.distance_to(g.goal())],19)
	if c.hold_open or c.bench_open:
		var x=w/2-285
		var y=h/2-246
		panel(x,y,570,490)
		x+=32
		if c.hold_open:
			label(x,y+45,"Cargo locker",26)
			label(x+333,y+42,"Pack        Locker",16,MINT)
			for i in range(8):
				var r=y+90+i*39
				if c.selection==i: panel(x-12,r-25,529,35,Color("624053"),7)
				label(x,r,c.RESOURCES[i],17)
				label(x+345,r,str(g.bag[i]),17)
				label(x+437,r,str(c.cargo[i]),17,MINT)
			label(x,y+419,"↑ ↓   Select     →   Stow     ←   Take    LB   All" if g.pad.active else "W / S   Select     D   Stow     A   Take     Shift   Entire stack",15,SUB)
		else:
			label(x,y+45,"Field equipment",26)
			for i in range(3):
				var r=y+104+i*95
				if c.selection==i: panel(x-12,r-28,529,86,Color("624053"),9)
				label(x,r,c.UPGRADES[i],19,MINT)
				label(x,r+25,["Jump again while airborne","Faster harvesting and digging","Expand protected cargo to 72"][i],15)
				var a=c.COSTS[i][0]
				label(x,r+46,"Installed" if c.installed[i] else "%s   %d/3     %s   %d/3"%[c.RESOURCES[a],g.bag[a]+c.cargo[a],c.RESOURCES[a+1],g.bag[a+1]+c.cargo[a+1]],14,GOLD)
			label(x,y+405,"↑ ↓    Select       A   Fabricate" if g.pad.active else "W / S   Select     Space   Fabricate from locker and pack",15,SUB)
		label(x,y+462,"B   Close" if g.pad.active else "E   Close",16,GOLD)
		return
	var task={"Helm":"Take control","Chart":"Next target","Bunk":"Rest for 1 fruit","Locker":"Open locker","Workbench":"Fabricate","":"Approach station"}[c.console]
	ribbon("X  "+task+"      RB  Brake      Y  Helm" if g.pad.active else "E  "+task+"      X  Brake      L  Helm",h-45)

func part_icon(p,k):
	var navy=Color("284463")
	var coral=Color("ec5634")
	var gold=Color("ffb32d")
	var white=Color("fffdf1")
	var mint=Color("63ded3")
	panel(p.x-48,p.y+20,96,11,navy,5)
	panel(p.x-45,p.y+17,90,7,white,3)
	match k:
		0:
			panel(p.x-41,p.y+7,82,13,navy,5)
			for i in 4: panel(p.x-36+19*i,p.y+10,14,6,mint,2)
			for side in [-1,1]:
				panel(p.x+side*37-4,p.y-14,8,26,navy,4)
				disc(p+Vector2(side*37,-15),6,gold)
			panel(p.x-37,p.y-10,74,4,white,2)
		1:
			disc(p+Vector2(0,-5),29,white)
			disc(p+Vector2(0,-5),24,Color("2588ae"))
			draw_arc(p+Vector2(0,-5),18,-2.75,-1.74,12,mint,4,true)
			panel(p.x-33,p.y-3,66,22,coral,6)
			panel(p.x-13,p.y-10,26,30,white,5)
			panel(p.x-8,p.y-6,16,25,navy,3)
			disc(p+Vector2(0,2),5,mint)
		2:
			panel(p.x-5,p.y-6,10,24,gold,3)
			panel(p.x-38,p.y-29,76,34,white,5)
			for i in 4:
				for j in 2: panel(p.x-35+18*i,p.y-26+j*15,16,13,Color("425db4"),2)
			star(p+Vector2(38,-28),11,gold)
		3:
			panel(p.x-5,p.y-8,10,27,navy,3)
			disc(p+Vector2(0,-15),23,Color("ffcd5c77"))
			disc(p+Vector2(0,-15),14,gold)
			star(p+Vector2(0,-15),11,white)
			panel(p.x-15,p.y-33,30,7,coral,4)
			panel(p.x-14,p.y-3,28,6,navy,3)
		4:
			for side in [-1,1]: panel(p.x+side*32-3,p.y-18,6,37,navy,3)
			for i in 7: panel(p.x-42+i*12,p.y-27,13,18,coral if i%2==0 else white,5)
		5:
			for i in [-1,0,1]:
				var q=p+Vector2(22*i,-8+6*abs(i))
				for s in [-1,1]: disc(q+Vector2(5*s,-6),10,Color("48a667"))
				disc(q+Vector2(0,-12),7,coral)
			panel(p.x-36,p.y-2,72,21,white,7)
			panel(p.x-39,p.y-5,78,8,gold,3)

func construction():
	var b=g.builder
	var pad=g.pad.active
	if b.state==b.CATALOG:
		draw_rect(Rect2(0,0,w,h),Color("22182e82"))
		var x=w/2-338
		var y=h/2-244
		paper(x,y,676,488)
		label(x+31,y+50,"Build a base",31,INK)
		label(x+401,y+46,"Wood  %d      Clay  %d"%[g.bag[0],g.bag[1]],19,SEA)
		for i in 6:
			var px=x+26+i%3*210
			var py=y+72+floori(i/3.)*140
			var focus=i==b.choice
			panel(px,py+4,200,130,INK if focus else Color("d5b995"),14)
			panel(px,py,200,130,SEA if focus else Color("f5dbab"),14)
			part_icon(Vector2(px+100,py+47),i)
			if focus: star(Vector2(px+20,py+21),10,GOLD)
			var length=bold.get_string_size(b.NAMES[i],HORIZONTAL_ALIGNMENT_LEFT,-1,20).x
			label(px+100-length/2,py+113,b.NAMES[i],20,PAPER if focus else INK)
		label(x+31,y+383,b.USES[b.choice],19,INK)
		label(x+31,y+415,"%d wood + %d clay"%[b.COST[b.choice],b.COST[b.choice]],18,POP)
		label(x+31,y+461,"D-pad  Choose       A  Preview       X  Remove       B  Close" if pad else "Arrows  Choose     Enter  Preview     Y  Remove     Esc  Close",18,SEA)
	elif b.state==b.PLACE:
		var c=b.COST[b.choice]
		paper(30,24,312,107)
		label(48,65,b.NAMES[b.choice],26,INK)
		label(48,103,"Wood  %d/%d      Clay  %d/%d"%[g.bag[0],c,g.bag[1],c],18,SEA)
		var status="Snapped" if b.joined else "Snap on" if b.snapping else "Free placement"
		ribbon((b.issue+"    •    " if b.issue else "")+status+"    ·    %.1f m"%b.reach,h-111)
		ribbon("A  Place     ← →  Rotate     ↑ ↓  Reach     Y  Snap     X  Remove     B  Parts" if pad else "Click  Place     ← →  Rotate     ↑ ↓  Reach     F  Snap     Y  Remove     Esc  Parts",h-46)
	else:
		var center=Vector2(w,h)*.5
		for dir in [Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)]:
			var tip=center+dir*Vector2(130,110)
			var path=PackedVector2Array([tip-Vector2(dir.x*28,0),tip,tip-Vector2(0,dir.y*28)])
			draw_polyline(path,INK,10,true)
			draw_polyline(path,GOLD,5,true)
		if b.disables_relay:
			ribbon("Confirm again to shut down Aurora and remove this part" if b.warned else "Removing this part will shut down Aurora",h-111)
		paper(28,25,344,134)
		label(51,62,"Remove  %d of %d"%[b.index+1,b.choices.size()],18,POP)
		label(51,99,b.label(),23,INK)
		label(51,134,"Return %d wood + %d clay"%[b.refund(),b.refund()],18,SEA)
		ribbon("← →  Select piece       A  Confirm removal       B  Cancel" if pad else "← →  Select piece       Enter  Confirm removal       Esc  Cancel",h-46)
