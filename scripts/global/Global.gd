extends Node

var level = "res://levels/level"
var current = 0

func next():
	current += 1
	get_tree().paused = false
	get_tree().change_scene_to_file.call_deferred(level + str(current + 1) + ".tscn")
