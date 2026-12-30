class_name WeatherView
extends Node3D
## Shows the weather around the rider: the air, the rain, the picture
## mirrored in the wet road, and how much of it this phone can manage.

const RAIN := preload("res://assets/weather/rain.gdshader")

## The colour of the air far away.
const CLEAR_DAY := Color(0.72, 0.82, 0.9)
const CLOUDY_DAY := Color(0.56, 0.6, 0.64)
const CLEAR_NIGHT := Color(0.2, 0.185, 0.225)
const CLOUDY_NIGHT := Color(0.33, 0.27, 0.235)
const DUSK := Color(0.88, 0.52, 0.36)
## Where the haze begins and ends, in metres.
const CLEAR_VIEW := Vector2(28, 105)
const CLOUDY_VIEW := Vector2(9, 88)
## The mirror rests on a road drier than this.
const DAMP := 0.12

const CAST := preload("res://assets/weather/cast.gdshader")
const DROPS := 650
## Left out of the mirror, like the ground itself.
const RAIN_LAYER := 4

## How sharp the mirror is, from the best quality to none at all.
const MIRROR_SCALES := [0.4, 0.25, 0.0]
## How sharp the world itself is. Text and buttons always stay sharp.
const WORLD_SCALES := [1.0, 0.8, 0.65]
## The quality goes down after this many seconds below this rate.
const SLOW := 50.0
const PATIENCE := 3.0

var quality := 0

var _mirror: SubViewport
var _eye: Camera3D
var _slow_for := 0.0
var _wet := 1.0
var _drops: MeshInstance3D
var _cast: ShaderMaterial
var _is_casting := false


func _ready() -> void:
	_mirror = SubViewport.new()
	_mirror.positional_shadow_atlas_size = 0
	add_child(_mirror)
	_eye = Camera3D.new()
	_eye.cull_mask = 1
	_eye.far = 90.0
	_mirror.add_child(_eye)
	_eye.current = true
	MeshKit.ground_material().set_shader_parameter("mirror", _mirror.get_texture())
	_cast = ShaderMaterial.new()
	_cast.shader = CAST
	_drops = _rain()
	add_child(_drops)
	set_quality(0)


func set_quality(level: int) -> void:
	quality = clampi(level, 0, MIRROR_SCALES.size() - 1)
	_slow_for = 0.0
	_show_mirror()
	get_viewport().scaling_3d_scale = WORLD_SCALES[quality]
	_fit()


func show_weather(weather: Weather, environment: Environment) -> void:
	var air := haze(weather)
	RenderingServer.global_shader_parameter_set("weather", Vector4(weather.day, weather.cloud, weather.rain, weather.wet))
	RenderingServer.global_shader_parameter_set("haze", Vector4(air.r, air.g, air.b, 1))
	environment.fog_light_color = air
	var view := CLEAR_VIEW.lerp(CLOUDY_VIEW, weather.cloud)
	environment.fog_depth_begin = view.x
	environment.fog_depth_end = view.y
	_drops.visible = weather.rain > 0.0
	_wet = weather.wet
	_show_mirror()
	_show_casts(weather.day > 0.45 and weather.cloud < 1.0 and quality < MIRROR_SCALES.size() - 1)


static func haze(weather: Weather) -> Color:
	var night := CLEAR_NIGHT.lerp(CLOUDY_NIGHT, weather.cloud)
	var noon := CLEAR_DAY.lerp(CLOUDY_DAY, weather.cloud)
	var dusk := 4.0 * weather.day * (1.0 - weather.day) * (0.85 - 0.5 * weather.cloud)
	return night.lerp(noon, weather.day).lerp(DUSK, dusk)


## Drawing the street twice is only worth it while the road is wet.
func _show_mirror() -> void:
	var amount := smoothstep(0.0, DAMP, _wet) if MIRROR_SCALES[quality] > 0.0 else 0.0
	_mirror.render_target_update_mode = SubViewport.UPDATE_ALWAYS if amount > 0.0 else SubViewport.UPDATE_DISABLED
	MeshKit.ground_material().set_shader_parameter("mirror_on", amount)


## Shadows are only drawn while they can be seen.
func _show_casts(shown: bool) -> void:
	if shown != _is_casting:
		_is_casting = shown
		get_tree().set_group(MeshKit.CASTERS, "material_overlay", _cast if shown else null)


## Tells the shadows where the road is. Heights are those of eight places
## where slabs meet, the first of them at start.
func lay_shadows(start: float, heights: PackedFloat32Array) -> void:
	RenderingServer.global_shader_parameter_set("road_start", start)
	RenderingServer.global_shader_parameter_set("road_behind", Vector4(heights[0], heights[1], heights[2], heights[3]))
	RenderingServer.global_shader_parameter_set("road_ahead", Vector4(heights[4], heights[5], heights[6], heights[7]))


## Call this after the camera has moved. The stage gives the slope of the road.
func sync(camera: Camera3D, stage: Node3D, rider: Vector3) -> void:
	RenderingServer.global_shader_parameter_set("rider", Vector4(rider.x, rider.z, 0, 0))
	var up := stage.global_basis.y.normalized()
	_fit()
	_eye.keep_aspect = camera.keep_aspect
	_eye.fov = camera.fov
	_eye.global_transform = mirrored(camera.global_transform, stage.global_position, up)


## The view from below the road. Its picture is upside down compared to what
## a mirror shows, because a camera cannot be turned inside out.
static func mirrored(eye: Transform3D, on_road: Vector3, up: Vector3) -> Transform3D:
	var flip := func(v: Vector3) -> Vector3: return v - 2.0 * v.dot(up) * up
	var basis := Basis(flip.call(eye.basis.x), -flip.call(eye.basis.y), flip.call(eye.basis.z))
	return Transform3D(basis, on_road + flip.call(eye.origin - on_road))


## Lowers the quality when the phone cannot keep up.
func watch(delta: float, rate: float) -> void:
	_slow_for = _slow_for + delta if rate < SLOW else 0.0
	if _slow_for > PATIENCE and quality < MIRROR_SCALES.size() - 1:
		set_quality(quality + 1)


func _fit() -> void:
	var size := Vector2i(Vector2(get_window().size) * maxf(MIRROR_SCALES[quality], 0.1))
	if _mirror.size != size:
		_mirror.size = size.max(Vector2i(16, 16))


func _rain() -> MeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var corners := PackedVector3Array()
	var spots := PackedVector2Array()
	var homes := PackedColorArray()
	var indices := PackedInt32Array()
	for i in DROPS:
		var home := Color(rng.randf(), rng.randf(), rng.randf(), rng.randf())
		for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			corners.append(Vector3.ZERO)
			spots.append(corner)
			homes.append(home)
		for step in [0, 1, 2, 0, 2, 3]:
			indices.append(i * 4 + step)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = corners
	arrays[Mesh.ARRAY_TEX_UV] = spots
	arrays[Mesh.ARRAY_COLOR] = homes
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var material := ShaderMaterial.new()
	material.shader = RAIN
	mesh.surface_set_material(0, material)
	# The shader puts the drops around whichever camera is looking.
	mesh.custom_aabb = AABB(Vector3.ONE * -1e6, Vector3.ONE * 2e6)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.layers = RAIN_LAYER
	return node
