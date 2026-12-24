extends AnimatableBody3D

@export var offset: Vector3
@export var speed: float = 3.0

var start: Vector3

func _ready() -> void:
	if offset == Vector3.ZERO:
		return
	start = global_position
	var duration = offset.length() / speed
	
	var tween = create_tween().set_loops()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	tween.tween_property(self, "position", start + offset, duration)
	tween.tween_property(self, "position", start, duration)
