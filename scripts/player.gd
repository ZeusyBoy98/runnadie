extends CharacterBody3D

class_name Player
signal impaled()
signal failed()

@onready var camera = $Head/Camera3D
@onready var timer = $"../Timer"

@export var speed = 5
@export var decelleration = 30
@export var sprintSpeed = 10
@export var jumpVelocity = 5
@export var slamVelocity = 30
@export var sensitivity = 0.002

var strength = 2
var shakeFade = 10
var rng = RandomNumberGenerator.new()
var shake = 0.0

var elapsed = 0.0
var coyote = 0.0
var buffer = 0.0
var boost = 0.0

var cooldown = false
var sprinting = false
var frozen = true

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
			velocity.y = jumpVelocity * (1.5 if boost > 0.0 else 1.0)
			buffer = 0.0
			coyote = 0.1
			boost = 0.0
		
		if Input.is_action_just_released("jump"):
			if velocity.y > 0:
				velocity.y *= 0.5
		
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
		
		if global_position.y < -4:
			fail()
		
		move_and_slide()
		
		if shake > 0:
			shake = lerpf(shake, 0, shakeFade * delta)
			camera.h_offset = randomOffset().x
			camera.v_offset = randomOffset().y
		
		var horizontal = Vector2(velocity.x, velocity.z).length()
		var ratio = clampf(horizontal / 10, 0.0, 1.0)
		var targetFov = lerpf(80, 90, ratio)
		camera.fov = lerpf(camera.fov, targetFov, 1.0 - exp(-10 * delta))

func doShake():
	shake = strength

func randomOffset() -> Vector2:
	return Vector2(rng.randf_range(-shake, shake), rng.randf_range(-shake, shake))

func impale():
	elapsed = timer.wait_time - timer.time_left
	impaled.emit()
	print("You win!")

func fail():
	failed.emit()
	print("You lose")
