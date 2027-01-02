class_name Stage
extends Node3D
## Everyone who can appear, sharing one spot on the road.
## The bike's front wheel is at the origin and the road ahead is -Z.

var player: PlayerView
var chasers: ChaserView
var pak_rt: Person
var contest: Contest
var stars: Node3D


func _ready() -> void:
	player = PlayerView.new()
	add_child(player)
	chasers = ChaserView.new()
	add_child(chasers)
	pak_rt = Cast.pak_rt()
	add_child(pak_rt)
	contest = Contest.new()
	add_child(contest)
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
	contest.clear()


## Points the camera using positions relative to the stage.
func aim(camera: Camera3D, from: Vector3, at: Vector3, fov: float) -> void:
	camera.fov = fov
	camera.look_at_from_position(global_transform * from, global_transform * at)
