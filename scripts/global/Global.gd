extends Node

var save = "user://save.cfg"
var level = 1
var milestones = [50, 100, 250, 500, 1000]

var levelSeed = 1
var config = ConfigFile.new()

func _ready() -> void:
	config.load(save)

func getBest(distance: int, chosen: int = levelSeed) -> float:
	return config.get_value("level%d" % chosen, str(distance), INF)

func saveTime(distance: int, time: float) -> float:
	var best = getBest(distance)
	if time < best:
		config.set_value("level%d" % levelSeed, str(distance), time)
		config.save(save)
	return best

func displayBests(chosen: int = levelSeed) -> String:
	var display = []
	for milestone in milestones:
		var best = getBest(milestone, chosen)
		display.append("%d m: %s" % [milestone, "--" if best == INF else "%.2f" % best])
	return "\n".join(display)

func daily() -> int:
	return int(Time.get_date_string_from_system().replace("-", ""))

func random() -> int:
	return randi_range(1, 999999)

func name(chosen) -> String:
	if chosen > 999999:
		return "Daily %s/%s/%s" % [str(chosen).substr(6, 2), str(chosen).substr(4, 2), str(chosen).substr(0, 4)]
	return "Level %d" % chosen

func saved() -> Array[int]:
	var seeds: Array[int] = []
	for section in config.get_sections():
		seeds.append(int(section.trim_prefix("level")))
	seeds.sort()
	seeds.reverse()
	return seeds

func play(chosen: int):
	get_tree().paused = false
	levelSeed = chosen
	get_tree().change_scene_to_file("res://scenes/endless.tscn")
