extends Panel

@onready var died = $"../Died"

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("restart"):
		get_tree().paused = false
		get_tree().reload_current_scene()
		
	if Input.is_action_just_pressed("pause") and not died.visible:
		get_tree().paused = not get_tree().paused
		visible = not visible
	
	if Input.is_action_just_pressed("menu"):
		get_tree().paused = false
		# load menu
