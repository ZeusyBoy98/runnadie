extends Node3D

@onready var timer = $Timer
@onready var state = $CanvasLayer/State
@onready var stateText = $CanvasLayer/State/VBoxContainer/State
@onready var countdown = $CanvasLayer/Countdown
@onready var time = $CanvasLayer/Time
@onready var player = $Player

@export var platform: PackedScene
@export var movingPlatform: PackedScene
@export var jumper: PackedScene

@export_range(0.0, 1.0) var movingChance = 0.2
@export_range(0.0, 1.0) var jumperChance = 0.2

@export var maxJump = 2.5
@export var maxDistance = 12.0
@export var jumperMultiplier = 2.5

@export var minMove = 3.0
@export var maxMove = 8.0

var first = true
var last = Vector3.ZERO
var lastType = "Normal"
var currentPlatforms = []

var started = false
var elapsed = 0.0

func _ready() -> void:
	build()
	
	player.failed.connect(
		func():
			get_tree().paused = true
			stateText.add_theme_color_override("font_color", Color.RED)
			stateText.text = "You lose"
			state.show()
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
	time.text = "%.2f" % elapsed
	
	if player.global_position.z > last.z -50:
		build()
		clean()
	
func build():
	for i in range(100):
		var type = getType()
		var new = scene(type).instantiate()
		
		if first:
			new.position = Vector3.ZERO
			first = false
		else:
			new.position = getPosition()
		
		var end = new.position
		if type == "Moving":
			var side = [-1, 1].pick_random()
			new.offset = Vector3(randf_range(minMove, maxMove) * side, 0, 0)
			end += new.offset
		
		add_child(new)
		currentPlatforms.append(new)
		last = end
		lastType = type

func getType() -> String:
	if first:
		return "Normal"
	
	var roll = randf()
	if roll < jumperChance:
		return "Normal" if lastType == "Jumper" else "Jumper"
	elif roll < jumperChance + movingChance:
		return "Normal" if lastType == "Moving" else "Moving"
	return "Normal"

func getPosition() -> Vector3:
	var height = maxJump
	var distance = maxDistance
	var minY = -1.0
	var maxY = 1.0
	var maxZ = 10.0
	
	if lastType == "Jumper":
		height *= jumperMultiplier * jumperMultiplier
		distance *= jumperMultiplier
		minY = height * 0.4
		maxY = height * 0.8
		maxZ *= jumperMultiplier
	
	while true:
		var pos = last + Vector3(randf_range(-3.0, 3.0), randf_range(minY, maxY), randf_range(5.0, maxZ))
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
