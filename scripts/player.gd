extends CharacterBody3D

class_name Player
signal failed()

@onready var camera = $Head/Camera3D
@onready var speedLines = $"../CanvasLayer/SpeedLines"

@onready var jumpSound = $JumpSound
@onready var landSound = $LandSound
@onready var smashSound = $SmashSound
@onready var jumperSound = $JumperSound
@onready var stepSound = $StepSound

@export var material: ShaderMaterial
@export var speed = 5
@export var decelleration = 30
@export var sprintSpeed = 10
@export var jumpVelocity = 5
@export var slamVelocity = 30
@export var sensitivity = 0.002

var strength = 1
var shakeFade = 10
var rng = RandomNumberGenerator.new()
var shake = 0.0

var elapsed = 0.0
var coyote = 0.0
var buffer = 0.0
var boost = 0.0

var lines = 0.0

var cooldown = false
var sprinting = false
var frozen = true
var jumping = false

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * sensitivity)
		camera.rotate_x(-event.relative.y * sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-90.0), deg_to_rad(90.0))

func _physics_process(delta: float) -> void:
	if not frozen:
		if not is_on_floor():
			velocity.y -= gravity * delta
			coyote += delta
			
			if boost > 0.0:
				boost -= delta
		else:
			if cooldown:
				smashSound.volume_db = -8
				smashSound.play()
			elif coyote > 0.1:
				landSound.volume_db = -12
				landSound.play()
			
			if cooldown:
				boost = 0.2
				cooldown = false
			elif boost > 0.0:
				doShake()
				boost -= delta
			coyote = 0.0
		
		if Input.is_action_just_pressed("jump"):
			buffer = 0.2
		elif buffer > 0.0:
			buffer -= delta
		
		if buffer > 0.0 and coyote < 0.1:
			jumping = true
			velocity.y = jumpVelocity * (1.5 if boost > 0.0 else 1.0)
			jumpSound.pitch_scale = 1.3 if boost > 0.0 else randf_range(0.95, 1.05)
			jumpSound.volume_db = -12
			jumpSound.play()
			buffer = 0.0
			coyote = 0.1
			boost = 0.0
		
		if Input.is_action_just_released("jump"):
			if jumping and velocity.y > 0:
				velocity.y *= 0.5
			jumping = false
		
		if Input.is_action_just_pressed("slam") and not is_on_floor() and not cooldown:
			velocity.y = -slamVelocity
			cooldown = true
		
		sprinting = Input.is_action_pressed("sprint")
		
		var dir = Input.get_vector("left", "right", "forward", "back")
		var direction = (transform.basis * Vector3(dir.x, 0.0, dir.y)).normalized()
		var target = direction * (sprintSpeed if sprinting else speed)
		var acceleration = 50
		if direction:
			velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
			velocity.z = move_toward(velocity.z, target.z, acceleration * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, decelleration * delta)
			velocity.z = move_toward(velocity.z, 0.0, decelleration * delta)
		
		
		move_and_slide()
		
		if shake > 0:
			shake = lerpf(shake, 0, shakeFade * delta)
			camera.h_offset = randomOffset().x
			camera.v_offset = randomOffset().y
		
		var horizontal = Vector2(velocity.x, velocity.z).length()
		var ratio = clampf(horizontal / 10, 0.0, 1.0)
		
		if is_on_floor() and horizontal > 1.0:
			stepSound.pitch_scale = lerpf(0.6, 1.2, ratio)
			stepSound.volume_db = -12
			if not stepSound.playing:
				stepSound.play()
		else:
			stepSound.stop()
		
		var targetFov = lerpf(80, 90, ratio)
		camera.fov = lerpf(camera.fov, targetFov, 1.0 - exp(-10 * delta))

func _process(delta: float) -> void:
	var target = clampf(inverse_lerp(8.0, 25.0, velocity.length()), 0.0, 0.85)
	lines = lerpf(lines, target, 1.0 - exp(-10.0 * delta))
	speedLines.material.set_shader_parameter("intensity", lines)

func doShake():
	shake = strength

func randomOffset() -> Vector2:
	return Vector2(rng.randf_range(-shake, shake), rng.randf_range(-shake, shake))

func fail():
	failed.emit()
