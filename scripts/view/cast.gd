class_name Cast
## Everyone in the story, and what they look like.

const BEJO := {
	"skin": Color("c98a5b"), "shirt": Color("18a8a0"), "trim": Color("f7f3e8"),
	"pants": Color("d9b77c"), "feet": Color("ff7a2f"), "top": "garis", "bottom": "pendek",
	"hair": "topi", "trim_hat": Color("e5322d"), "brow": 0.18,
}

const WARGA := [
	{
		"skin": Color("d39a6c"), "shirt": Color("e0559a"), "trim": Color("ffe27a"),
		"pants": Color("e0559a"), "feet": Color("7b4fc9"), "top": "bunga", "bottom": "rok",
		"hair": "rol", "brow": -0.35, "prop": "sapu",
	},
	{
		"skin": Color("a96f45"), "shirt": Color("f4f1ea"), "trim": Color("f0c24b"),
		"pants": Color("2f6b4f"), "feet": Color("8a5a35"), "top": "singlet", "bottom": "sarung",
		"hair": "peci", "brow": -0.35, "mustache": true, "belly": true, "prop": "sandal",
	},
	{
		"skin": Color("dba67a"), "shirt": Color("6c5bd1"), "trim": Color("6c5bd1"),
		"pants": Color("4d3fa6"), "feet": Color("33333a"), "top": "polos", "bottom": "rok",
		"hair": "kerudung", "trim_hat": Color("ffb3c7"), "brow": -0.35, "long_sleeves": true, "prop": "panci",
	},
	{
		"skin": Color("b87a4b"), "shirt": Color("f08a24"), "trim": Color("f08a24"),
		"pants": Color("3a4a63"), "feet": Color("26262b"), "top": "polos", "bottom": "panjang",
		"hair": "pendek", "brow": -0.35, "mustache": true, "prop": "sapu",
	},
]

const PAK_RT := {
	"skin": Color("b5794c"), "shirt": Color("7a4420"), "trim": Color("f0c36a"),
	"pants": Color("2d2f3a"), "feet": Color("1d1a19"), "top": "batik", "bottom": "panjang",
	"hair": "peci", "hair_color": Color("8d8d92"), "brow": -0.25, "belly": true,
	"mustache": true, "glasses": true,
}

## The brawlers are grown men in plain clothes. They only appear in the intro.
const PERUSUH_SHIRTS := [Color("3c4350"), Color("5a3d3d"), Color("46533c"), Color("4b3f5c")]


static func bejo() -> Person:
	return Person.new(BEJO)


static func warga(index: int) -> Person:
	return Person.new(WARGA[index])


static func pak_rt() -> Person:
	return Person.new(PAK_RT)


static func perusuh(index: int) -> Person:
	return Person.new({
		"skin": Color("b9804f"), "shirt": PERUSUH_SHIRTS[index], "trim": Color.BLACK,
		"pants": Color("2b2f3a"), "feet": Color("1f1f24"), "top": "polos", "bottom": "panjang",
		"hair": "pendek", "brow": -0.3, "mustache": index % 2 == 0,
	})
