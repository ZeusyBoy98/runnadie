extends Node3D

@onready var timer = $Timer
@onready var lose = $CanvasLayer/Lose
@onready var time = $CanvasLayer/Time

func _process(_delta: float) -> void:
	time.text = "%d" % timer.time_left

func _on_timer_timeout() -> void:
	lose.show()
	print("You lose")
