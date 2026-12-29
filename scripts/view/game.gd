extends Node3D

@onready var _cube: MeshInstance3D = $Cube


func _process(delta: float) -> void:
	_cube.rotate_y(delta)
