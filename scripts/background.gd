extends Node3D

@export var scenes: Array[PackedScene]
var platforms = []

func _ready() -> void:
	for i in 25:
		var platform = scenes.pick_random().instantiate()
		platform.position = Vector3(randf_range(-12, 12), randf_range(-6, 2), -i * 5.0)
		add_child(platform)
		platforms.append(platform)

func _process(delta: float) -> void:
	$Camera3D.position.z -= 4.0 * delta
	for platform in platforms:
		if platform.position.z > $Camera3D.position.z + 5.0:
			platform.position.z -= 125.0
