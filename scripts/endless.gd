extends Node3D

@onready var died = $CanvasLayer/Died
@onready var bests = $CanvasLayer/Died/MarginContainer/VBoxContainer/Bests
@onready var countdown = $CanvasLayer/Countdown
@onready var time = $CanvasLayer/VBoxContainer/Time
@onready var split = $CanvasLayer/VBoxContainer/Split
@onready var player = $Player

@onready var splitSound = $CanvasLayer/SplitSound
@onready var deathSound = $CanvasLayer/DeathSound

@export var platform: PackedScene
@export var movingPlatform: PackedScene
@export var jumper: PackedScene

@export_range(0.0, 1.0) var movingChance = 0.5
@export_range(0.0, 1.0) var jumperChance = 0.2

@export var maxJump = 2.5
@export var maxDistance = 12.0
@export var jumperMultiplier = 2.5

@export var minMove = 3.0
@export var maxMove = 8.0

@export var hardDistance = 600.0

var rng = RandomNumberGenerator.new()

var first = true
var last = Vector3.ZERO
var lastType = "Normal"
var currentPlatforms = []

var started = false
var elapsed = 0.0

var nextMilestone = 0

func _ready() -> void:
	rng.seed = hash(Global.levelSeed)
	build()
	
	player.failed.connect(
		func():
			get_tree().paused = true
			bests.text = Global.displayBests()
			deathSound.play()
			$CanvasLayer/Died/MarginContainer/VBoxContainer/Title.text = "%d m" % player.global_position.z
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			died.show()
	)
	
	for i in [3, 2, 1]:
		countdown.text = str(i)
		await get_tree().create_timer(1.0).timeout
	countdown.hide()
	player.frozen = false
	started = true

func _process(delta: float) -> void:
	if started:
		elapsed += delta
		var low = INF
		for p in currentPlatforms:
			if abs(p.global_position.z - player.global_position.z) < 30:
				low = min(low, p.global_position.y)
		if player.global_position.y < low - 5:
			player.fail()
			return
		checkBests()
	time.text = "%.2f" % elapsed
	
	if player.global_position.z > last.z -50:
		build()
		clean()

func difficulty() -> float:
	return clampf(last.z / hardDistance, 0.0, 1.0)

func build():
	for i in range(100):
		var type = getType()
		var new = scene(type).instantiate()
		
		if type == "Normal":
			var width = lerpf(3.0, 1.0, difficulty())
			new.size = Vector3(width, 0.2, width)
		
		if first:
			new.position = Vector3.ZERO
			first = false
		else:
			new.position = getPosition()
		
		var end = new.position
		if type == "Moving":
			var side = 1 if rng.randf() < 0.5 else -1
			new.offset = Vector3(rng.randf_range(minMove, maxMove) * side, 0, 0)
			end += new.offset
		
		add_child(new)
		currentPlatforms.append(new)
		last = end
		lastType = type

func getType() -> String:
	if first:
		return "Normal"
	
	var roll = rng.randf()
	if roll < jumperChance:
		return "Normal" if lastType == "Jumper" else "Jumper"
	elif roll < jumperChance + lerpf(0.05, movingChance, difficulty()):
		return "Normal" if lastType == "Moving" else "Moving"
	return "Normal"

func getPosition() -> Vector3:
	var height = maxJump
	var distance = maxDistance
	var minY = -1.0
	var maxY = 1.0
	var minZ = lerpf(4.5, 7.0, difficulty())
	var maxZ = lerpf(6.0, 10.0, difficulty())
	
	if lastType == "Jumper":
		height *= jumperMultiplier * jumperMultiplier
		distance *= jumperMultiplier
		minY = height * 0.4
		maxY = height * 0.8
		maxZ *= jumperMultiplier
	
	while true:
		var pos = last + Vector3(rng.randf_range(-3.0, 3.0), rng.randf_range(minY, maxY), rng.randf_range(minZ, maxZ))
		if reachable(last, pos, height, distance):
			return pos
	
	return last + Vector3(0, 0, 5)

func scene(type: String) -> PackedScene:
	match type:
		"Moving":
			return movingPlatform
		"Jumper":
			return jumper
	return platform

func reachable(start: Vector3, end: Vector3, height: float, distance: float) -> bool:
	var horizontal = Vector2(start.x, start.z).distance_to(Vector2(end.x, end.z))
	var vertical = end.y - start.y
	
	if vertical > height:
		return false
	
	return horizontal >= 2.0 and horizontal <= distance * (1.0 + sqrt(1.0 - vertical / height)) / 2.0

func clean():
	for i in range(currentPlatforms.size() - 1, -1, -1):
		var oldPlatform = currentPlatforms[i]
		if player.global_position.z - oldPlatform.global_position.z > 20:
			oldPlatform.queue_free()
			currentPlatforms.remove_at(i)

func showSplit(distance: float, best: float):
	var display = "%d m: %.2f" % [distance, elapsed]
	var colour = Color.WHITE
	if best != INF:
		var difference = elapsed - best
		display += " (%+.2f)" % difference
		colour = Color.GREEN if difference < 0 else Color.RED
	
	split.text = display
	split.modulate = colour
	splitSound.pitch_scale = 1.3 if elapsed < best else 0.8
	splitSound.play()
	split.show()
	await get_tree().create_timer(2).timeout
	split.hide()
	

func checkBests():
	while nextMilestone < Global.milestones.size() and player.global_position.z >= Global.milestones[nextMilestone]:
		var distance = Global.milestones[nextMilestone]
		showSplit(distance, Global.saveTime(distance, elapsed))
		nextMilestone += 1

func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_random_pressed() -> void:
	Global.play(Global.random())

func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main.tscn")
