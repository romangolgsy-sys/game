extends VehicleBody3D

@export var data: VehicleData
@export var engine_force_max: float = 200.0
@export var brake_force: float = 10.0
@export var steer_angle_max: float = 0.4

var driver: Node3D = null
var health: float = 100.0
var installed_parts: Dictionary = {}

func _ready() -> void:
	if data:
		health = data.durability
		engine_force_max = data.acceleration * 20.0
	add_to_group("vehicle")

func _physics_process(delta: float) -> void:
	if driver == null:
		engine_force = 0.0
		brake = brake_force
		return
	var throttle := Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
	var steer := Input.get_action_strength("move_left") - Input.get_action_strength("move_right")
	engine_force = throttle * engine_force_max
	steering = lerp(steering, steer * steer_angle_max, 10.0 * delta)

func enter(player: Node3D) -> void:
	driver = player
	player.visible = false
	player.set_physics_process(false)
	var cam := player.get_node_or_null("CameraRig/SpringArm3D/Camera3D")
	if cam:
		cam.current = false
	var vcam := get_node_or_null("VehicleCamera")
	if vcam:
		vcam.current = true

func exit_vehicle(player: Node3D) -> void:
	driver = null
	player.visible = true
	player.global_position = global_position + global_transform.basis.x * 3.0
	player.set_physics_process(true)
	var vcam := get_node_or_null("VehicleCamera")
	if vcam:
		vcam.current = false
	var cam := player.get_node_or_null("CameraRig/SpringArm3D/Camera3D")
	if cam:
		cam.current = true

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0.0:
		_destroy()

func _destroy() -> void:
	if driver:
		exit_vehicle(driver)
	queue_free()

func apply_tuning(part_id: String, stat_mods: Dictionary) -> void:
	if installed_parts.has(part_id):
		return
	installed_parts[part_id] = stat_mods
	if stat_mods.has("engine_force"):
		engine_force_max += stat_mods["engine_force"]
	if stat_mods.has("brake_force"):
		brake_force += stat_mods["brake_force"]
	if stat_mods.has("durability"):
		health += stat_mods["durability"]
	if stat_mods.has("handling"):
		steer_angle_max += stat_mods["handling"] * 0.05
