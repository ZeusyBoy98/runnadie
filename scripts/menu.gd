extends Panel

@onready var input = $MarginContainer/VBoxContainer/Input
@onready var past = $Past
@onready var seeds = $Past/MarginContainer/ScrollContainer/VBoxContainer/Seeds

var oldText = ""
var editing = false

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for saved in Global.saved():
		var button = Button.new()
		button.text = Global.name(saved) + "\n" + Global.displayBests(saved)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(Global.play.bind(saved))
		seeds.add_child(button)

func _process(_delta: float) -> void:
	if not editing:
		if Input.is_action_just_pressed("daily"):
			Global.play(Global.daily())
		
		if Input.is_action_just_pressed("random"):
			Global.play(Global.random())
		
		if Input.is_action_just_pressed("seed") and input.text != "":
			Global.play(int(input.text))
		
		if Input.is_action_just_pressed("past"):
			past.visible = not past.visible

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and input.has_focus() and not input.get_global_rect().has_point(event.position):
		input.release_focus()
func _on_input_text_changed(new_text: String) -> void:
	if new_text.is_empty() or new_text.is_valid_int():
		oldText = new_text
	else:
		var previous = input.caret_column
		input.text = oldText
		input.caret_column = max(0, previous - 1)

func _on_input_editing_toggled(toggled_on: bool) -> void:
	editing = toggled_on

func _on_input_text_submitted(text: String) -> void:
	if text != "":
		Global.play(int(text))
	else:
		input.release_focus()

func _on_past_back_pressed() -> void:
	past.visible = not past.visible

func _on_daily_pressed() -> void:
	Global.play(Global.daily())

func _on_random_pressed() -> void:
	Global.play(Global.random())

func _on_input_pressed() -> void:
	if input.text != "":
		Global.play(int(input.text))

func _on_past_pressed() -> void:
	past.visible = not past.visible
