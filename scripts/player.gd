extends CharacterBody3D

class_name Player
signal impaled()
signal failed()

@onready var camera = $Head/Camera3D

@export var speed = 5
@export var decel = 30
@export var sprintSpeed = 10
@export var jumpVelocity = 5
@export var slamVelocity = 30
@export var sensitivity = 0.002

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
		else:
			cooldown = false
		
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = jumpVelocity
		
		if Input.is_action_just_pressed("slam") and not is_on_floor() and not cooldown:
			velocity.y = -slamVelocity
			cooldown = true
		
		sprinting = Input.is_action_pressed("sprint")
		
		var dir = Input.get_vector("left", "right", "forward", "back")
		var direction = (transform.basis * Vector3(dir.x, 0.0, dir.y)).normalized()
		if direction:
			velocity.x = direction.x * (sprintSpeed if sprinting else speed)
			velocity.z = direction.z * (sprintSpeed if sprinting else speed)
		else:
			velocity.x = move_toward(velocity.x, 0.0, decel * delta)
			velocity.z = move_toward(velocity.z, 0.0, decel * delta)
		
		if global_position.y < -4:
			fail()
		
		move_and_slide()

func impale():
	impaled.emit()
	print("You win!")

func fail():
	failed.emit()
	print("You lose")
