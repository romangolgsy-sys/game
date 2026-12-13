extends CharacterBody3D

signal camera_toggled(first_person: bool)

const WALK_SPEED := 3.0
const RUN_SPEED := 6.5
const JUMP_VELOCITY := 4.5
const MOUSE_SENS := 0.003
const GRAVITY := 9.8

var first_person: bool = false
var _running: bool = false

@onready var camera_rig: Node3D = $CameraRig
@onready var spring_arm: SpringArm3D = $CameraRig/SpringArm3D
@onready var camera: Camera3D = $CameraRig/SpringArm3D/Camera3D
@onready var model: Node3D = $Model

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * MOUSE_SENS)
		camera_rig.rotate_x(-event.relative.y * MOUSE_SENS)
		camera_rig.rotation.x = clamp(camera_rig.rotation.x, -1.2, 1.2)
	if event.is_action_pressed("toggle_camera"):
		_toggle_camera()
	if event.is_action_pressed("pause"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _toggle_camera() -> void:
	first_person = not first_person
	spring_arm.spring_length = 0.0 if first_person else 4.0
	model.visible = not first_person
	camera_toggled.emit(first_person)

func is_running() -> bool:
	return _running

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	_running = Input.is_action_pressed("run")
	var speed := RUN_SPEED if _running else WALK_SPEED
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
	move_and_slide()
