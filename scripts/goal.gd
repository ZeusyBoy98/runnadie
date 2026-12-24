extends Area3D

@onready var timer = $"../Timer"
@onready var wallStart = $"../WallStart"
@onready var wallEnd = $"../WallEnd"

@export var width: float = 12.0
@export var height: float = 8.0

func _ready() -> void:
	var box = $MeshInstance3D.mesh.duplicate() as BoxMesh
	box.size = Vector3(width, height, box.size.z)
	$MeshInstance3D.mesh = box
	var collider = $CollisionShape3D.shape.duplicate() as BoxShape3D
	collider.size = Vector3(width, height, box.size.z)
	$CollisionShape3D.shape = collider
	global_position = wallStart.global_position

func _physics_process(_delta: float) -> void:
	if timer.is_stopped():
		return
	var time = 1.0 - timer.time_left / timer.wait_time
	
	var point = $"..".curve.sample(time) if $"..".curve else time
	
	global_position = wallStart.global_position.lerp(wallEnd.global_position, point)

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		body.impale()
