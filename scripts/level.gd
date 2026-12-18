extends Node3D

@onready var timer = $Timer
@onready var state = $CanvasLayer/State
@onready var stateText = $CanvasLayer/State/VBoxContainer/State
@onready var countdown = $CanvasLayer/Countdown
@onready var time = $CanvasLayer/Time
@onready var player = $Player

func _ready() -> void:
	player.failed.connect(
		func():
			get_tree().paused = true
			stateText.add_theme_color_override("font_color", Color.RED)
			stateText.text = "You lose"
			state.show()
	)
	
	player.impaled.connect(
		func():
			get_tree().paused = true
			stateText.add_theme_color_override("font_color", Color.GREEN)
			stateText.text = "You win"
			state.show()
	)
	
	for i in [3, 2, 1]:
		countdown.text = str(i)
		await get_tree().create_timer(1.0).timeout
	countdown.hide()
	player.frozen = false
	timer.start()

func _process(_delta: float) -> void:
	time.text = "%d" % timer.time_left

func _on_timer_timeout() -> void:
	player.fail()
