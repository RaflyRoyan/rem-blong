extends SceneTree
## Draws the launcher icons from icon.svg:
## godot --headless --path . -s tools/ikon/ikon.gd
## A phone cuts the adaptive icon to its own shape and only shows the middle,
## so the bike is smaller there.

const TO := "res://tools/ikon/"
const BIKE_CENTER := Vector2(256, 289)
const BIKE_SIZE := 0.64


func _initialize() -> void:
	var svg := FileAccess.get_file_as_string("res://icon.svg")
	var ground := RegEx.create_from_string("<rect[^>]*/>")
	var back := ground.search(svg).get_string()
	var shift := Vector2(256, 256) / BIKE_SIZE - BIKE_CENTER
	var small := '<g transform="scale(%f) translate(%f %f)" fill="none"' % [BIKE_SIZE, shift.x, shift.y]
	var bike := ground.sub(svg, "").replace('<g fill="none"', small)
	var head := svg.substr(0, svg.find(">") + 1)
	_draw(svg, 192, "utama")
	_draw(head + back + "</svg>", 432, "latar")
	_draw(bike, 432, "depan")
	quit()


func _draw(svg: String, size: int, name: String) -> void:
	var image := Image.new()
	image.load_svg_from_string(svg, size / 512.0)
	image.save_png(TO + name + ".png")
