extends Panel

@onready var statePanel = $"../State"

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("restart"):
		get_tree().paused = false
		get_tree().reload_current_scene()
		
	if Input.is_action_just_pressed("pause") and not statePanel.visible:
		get_tree().paused = not get_tree().paused
		visible = not visible
