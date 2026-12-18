extends Area3D

@onready var player = get_node_or_null("../Player") as Player

func _physics_process(_delta: float) -> void:
	if player != null:
		global_position.x = player.global_position.x
		global_position.z = player.global_position.z

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		body.die("Fell")
