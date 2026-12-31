extends RefCounted

# Stable IDs: one chart page spans three worlds in each spiral.
const SECTORS=["Hearth","Lantern","Shoals","Veil","Crown","Drift"]
const NAMES=["Mallow","Rusk","Aster","Vesper","Flint","Brine",
	"Acorn","Dune","Rime","Lumen","Scoria","Kelpie",
	"Fig","Ochre","Halo","Wisp","Pyre","Reef",
	"Juniper","Kite","Glass","Iris","Anvil","Pearl",
	"Thorn","Sol","Drift","Eden","Forge","Lagoon"]
const TYPES=["Pufftail","Sunskip","Snowbell","Moonwing","Cinderhorn","Tidefin"]
const PREFIX=["","Fan","Spire","Crest","Quill","Lantern"]
const SPECIALTIES=["","Extra wood","Double clay","Cave insulation","Better rations","Rich geodes"]
const TRAITS=["Extra fruit","Faster sprint","Suit insulation","High jump","Extra ore","Rapid crops"]

static func populate(g):
	var rng=RandomNumberGenerator.new()
	rng.seed=67039
	for i in range(NAMES.size()):
		var id=i+6
		var slot=id%6
		var page=id/6
		var kind=(slot+page)%6
		var center=Vector3(-580,-350,-920) if slot<3 else Vector3(20200,1550,-10400)
		var angle=TAU*((slot%3)*5+page-1)/15.+.15
		var radius=3100.+rng.randf_range(0.,1300.)
		g.CENTERS.append(center+Vector3(cos(angle)*radius,rng.randf_range(-580.,580.),sin(angle)*radius))
		var hue=rng.randf()
		var palette=[NAMES[i],g.THEMES[kind][1]]
		for shift in [0.,.09,-.07,.49,.26]:
			palette.append(Color.from_hsv(fposmod(hue+shift,1.),.5+shift*.36,.68 if shift==0 else .96).to_html(false))
		g.THEMES.append(palette)
		g.field.NAMES.append(PREFIX[page]+" "+TYPES[kind])
		g.field.COATS.append(palette[5])
		g.field.deposits.append(0)

static func kind(id):
	return (id%6+int(id/6))%6

static func benefit(id):
	var page=int(id/6)
	return TRAITS[kind(id)]+(" + "+SPECIALTIES[page] if page else "")
