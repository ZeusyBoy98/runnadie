extends Panel

@onready var died = $"../Died"

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("restart"):
		get_tree().paused = false
		get_tree().reload_current_scene()
		
	if Input.is_action_just_pressed("pause") and not died.visible:
		toggle()
	
	if Input.is_action_just_pressed("menu"):
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/main.tscn")
	
	if Input.is_action_just_pressed("next"):
		Global.play(Global.random())

func toggle() -> void:
	visible = not visible
	get_tree().paused = visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if visible else Input.MOUSE_MODE_CAPTURED

func _on_continue_pressed() -> void:
	toggle()
