class_name Stage
extends Node3D
## Everyone who can appear, sharing one spot on the road.
## The bike's front wheel is at the origin and the road ahead is -Z.

const BRAWL := Vector3(0, 0, -7)

var player: PlayerView
var chasers: ChaserView
var pak_rt: Person
var brawlers: Array[Person] = []
var stars: Node3D

var _dust: Array[Node3D] = []


func _ready() -> void:
	player = PlayerView.new()
	add_child(player)
	chasers = ChaserView.new()
	add_child(chasers)
	pak_rt = Cast.pak_rt()
	add_child(pak_rt)
	for i in 4:
		var brawler := Cast.perusuh(i)
		add_child(brawler)
		brawlers.append(brawler)
	for i in 26:
		var puff := MeshKit.new().ball(Vector3.ZERO, Vector3.ONE, Color("fbf1dc").darkened((i % 3) * 0.06)).build()
		add_child(puff)
		_dust.append(puff)
	stars = Node3D.new()
	add_child(stars)
	for i in 5:
		var star := MeshKit.new().box(Vector3(0.32, 0, 0), Vector3(0.09, 0.09, 0.03), Color("ffd23c"), Vector3(0, 0, 0.78)).build()
		star.rotation.y = TAU * i / 5.0
		stars.add_child(star)
	reset()


func reset() -> void:
	player.reset()
	chasers.reset()
	pak_rt.visible = false
	stars.visible = false
	for brawler in brawlers:
		brawler.visible = false
	show_dust(0.0, 0.0)


## Strength 0 hides the dust cloud, 1 is a full brawl.
func show_dust(time: float, strength: float) -> void:
	for i in _dust.size():
		_dust[i].visible = strength > 0.01
		var angle := TAU * i / _dust.size() + time * 2.0
		var reach := 0.75 + 0.6 * sin(time * 5.0 + i * 1.7)
		_dust[i].position = BRAWL + Vector3(cos(angle) * reach, 0.25 + (i % 5) * 0.27 + 0.2 * absf(sin(time * 4.0 + i)), sin(angle) * reach)
		_dust[i].scale = Vector3.ONE * maxf((0.34 + 0.13 * sin(time * 9.0 + i * 2.1)) * strength, 0.001)


## Points the camera using positions relative to the stage.
func aim(camera: Camera3D, from: Vector3, at: Vector3, fov: float) -> void:
	camera.fov = fov
	camera.look_at_from_position(global_transform * from, global_transform * at)
