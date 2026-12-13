extends VehicleBody3D
class_name Vehicle

signal vehicle_entered(player: Node3D)
signal vehicle_exited(player: Node3D)

const ENGINE_FORCE: float = 300.0
const BRAKE_FORCE: float = 15.0
const MAX_STEER: float = 0.5
const STEER_SPEED: float = 3.0
const EXIT_OFFSET: Vector3 = Vector3(-2, 0.5, 0)

@onready var camera: Camera3D = $Camera3D
@onready var enter_area: Interactable = $EnterArea

var _driver: Node3D = null
var _is_driven: bool = false

func _ready() -> void:
	camera.current = false
	if enter_area != null:
		enter_area.prompt_text = "Сесть в машину"
		enter_area.interacted.connect(_on_enter_area_interacted)

func _physics_process(delta: float) -> void:
	if not _is_driven:
		engine_force = 0.0
		brake = BRAKE_FORCE
		return

	var throttle: float = Input.get_axis("move_back", "move_forward")
	var steer: float = Input.get_axis("move_right", "move_left")

	engine_force = throttle * ENGINE_FORCE
	brake = BRAKE_FORCE * 2.0 if Input.is_action_pressed("jump") else (0.0 if absf(throttle) > 0.1 else BRAKE_FORCE * 0.5)
	steering = lerp(steering, steer * MAX_STEER, STEER_SPEED * delta)

func _on_enter_area_interacted(player: Node3D) -> void:
	if _is_driven and _driver == player: _exit_vehicle()
	elif not _is_driven: _enter_vehicle(player)

func _enter_vehicle(player: Node3D) -> void:
	if player == null: return
	_driver = player
	_is_driven = true
	camera.current = true
	if player.has_method("set_movement_enabled"): player.set_movement_enabled(false)
	player.visible = false
	player.global_position = global_position
	enter_area.prompt_text = "Выйти из машины"

func _exit_vehicle() -> void:
	if _driver == null: return
	camera.current = false
	_driver.visible = true
	_driver.global_position = global_position + EXIT_OFFSET + Vector3(0, 0.5, 0)
	if _driver.has_method("set_movement_enabled"): _driver.set_movement_enabled(true)
	if _driver.has_node("CameraPivot/Camera3D"):
		var pcam: Camera3D = _driver.get_node("CameraPivot/Camera3D") as Camera3D
		if pcam != null: pcam.current = true
	enter_area.prompt_text = "Сесть в машину"
	_driver = null
	_is_driven = false

func to_dict() -> Dictionary:
	return {"pos": [global_position.x, global_position.y, global_position.z], "rot": [rotation.x, rotation.y, rotation.z]}

func from_dict(data: Dictionary) -> void:
	var p: Array = data.get("pos", [0, 0, 0])
	global_position = Vector3(float(p[0]), float(p[1]), float(p[2]))
	var r: Array = data.get("rot", [0, 0, 0])
	rotation = Vector3(float(r[0]), float(r[1]), float(r[2]))
