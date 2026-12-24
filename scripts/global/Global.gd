extends Node

var save = "user://save.cfg"
var level = 1
var milestones = [100, 250, 500, 1000]

var levelSeed = 1
var config = ConfigFile.new()

func _ready() -> void:
	config.load(save)

func getBest(distance: int) -> float:
	return config.get_value("level%d" % levelSeed, str(distance), INF)

func saveTime(distance: int, time: float) -> float:
	var best = getBest(distance)
	if time < best:
		config.set_value("level%d" % levelSeed, str(distance), time)
		config.save(save)
	return best

func displayBests() -> String:
	var display = []
	for milestone in milestones:
		var best = getBest(milestone)
		display.append("%d m: %s" % [milestone, "--" if best == INF else "%.2f" % best])
	return "\n".join(display)
