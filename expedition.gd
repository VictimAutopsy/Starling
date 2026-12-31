extends RefCounted

# Survey records survive spending ore, rescue and recycling ordinary modules.
var surveyed=[]
var sites=[]
var ready_decks=[]
var finished=false

func orbital(point,worlds):
	for w in worlds:
		if point.distance_to(w.position)<w.radius+18: return false
	return true

func nearest(point,limit,options):
	var best=null
	for node in options:
		var d=point.distance_to(node.position)
		if d<limit:
			best=node
			limit=d
	return best

func snap(frame,point):
	var anchor=nearest(point,7.5,sites)
	if anchor:
		var offset=anchor.to_local(point)
		if absf(offset.y)<3.5:
			offset=(offset/3).round()*3
			offset.y=0
			return anchor.transform*Transform3D(Basis.IDENTITY,offset)
	return Transform3D(frame,point)

# Each connected set of orbital tiles can independently support a relay.
func refresh(station,worlds):
	sites.clear()
	ready_decks.clear()
	for n in station:
		if orbital(n.position,worlds): sites.append(n)
	var remaining=sites.duplicate()
	while remaining.size():
		var queue=[remaining.pop_back()]
		var decks=[]
		var types=0
		while queue.size():
			var current=queue.pop_back()
			var kind=current.get_meta("type")
			types|=1<<kind
			if kind==0: decks.append(current)
			for other in remaining.duplicate():
				var connected=current.position.distance_to(other.position)<3.12
				if current.has_meta("hull") or other.has_meta("hull"):
					var delta=current.to_local(other.position).abs()
					connected=current.has_meta("hull") and other.has_meta("hull") and (delta.distance_to(Vector3.RIGHT*6)<.09 or delta.distance_to(Vector3.BACK*6)<.09)
				if connected:
					queue.append(other)
					remaining.erase(other)
		if (types&7)==7: ready_decks.append_array(decks)

func objective(game):
	if finished: return ["AURORA   /   ONLINE","Signal received","P aboard   •   +40% cruise speed" if game.fast_relay else "P aboard   •   Half suit drain"]
	if surveyed.size()<6:
		var next=game.destination
		if next>=6 or next in surveyed:
			for i in range(6):
				if i not in surveyed:
					next=i
					break
		var here=game.worlds.find(game.world)
		if here<6 and here not in surveyed and game.mode==0: next=here
		var t=game.THEMES[next]
		return ["02   /   SURVEY     %d / 6"%surveyed.size(),"Mine "+t[1]+" on "+t[0],"V   Scan ore     •     Shift + V   Trees" if game.mode==0 else "I   Star chart     •     Tab   Target"]
	if ready_decks.is_empty():
		return ["03   /   ORBITAL BASE","Connect modules 1, 2, 3","Above 18 m   •   6 wood + 6 clay"]
	return ["04   /   FIRST SIGNAL","Activate the relay","G   Find deck     •     T   Transmit"]
