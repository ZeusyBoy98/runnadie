extends Area3D

@export var force: float = 20.0

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		body.jumping = false
		body.velocity.y = force
		body.jumperSound.volume_db = -12
		body.jumperSound.play()
