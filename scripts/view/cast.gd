class_name Cast
## Everyone in the story. Their looks are set in tools/karakter/pahat.js.

const BEJO := {"model": "bejo"}

const WARGA := [
	{"model": "ibu_daster", "size": 0.94, "width": 1.08, "skirt": true, "prop": "sapu"},
	{"model": "bapak_sarung", "size": 1.04, "width": 1.04, "skirt": true, "prop": "sandal"},
	{"model": "ibu_kerudung", "size": 0.97, "width": 1.06, "skirt": true, "prop": "panci"},
	{"model": "bapak_kumis", "size": 1.06, "width": 1.04, "prop": "sapu"},
]

## They stand beside the alley, in other clothes than those who chase.
const PELEMPAR := {
	"lempar_sandal": {"model": "bapak_kumis", "size": 1.04, "width": 1.04, "prop": "sandal", "tint": Color("9fd0a0")},
	"lempar_air": {"model": "ibu_daster", "size": 0.95, "width": 1.08, "skirt": true, "prop": "ember", "tint": Color("a8b8ff")},
	"lempar_panci": {"model": "ibu_kerudung", "size": 0.97, "width": 1.06, "skirt": true, "prop": "panci", "tint": Color("ffd0a0")},
}

const PAK_RT := {"model": "pak_rt", "size": 1.0, "width": 1.14}


static func bejo() -> Person:
	return Person.new(BEJO)


static func warga(index: int) -> Person:
	return Person.new(WARGA[index])


static func pelempar(model: String) -> Person:
	return Person.new(PELEMPAR[model])


static func pak_rt() -> Person:
	return Person.new(PAK_RT)
