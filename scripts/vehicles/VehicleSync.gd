extends VehicleBody3D

@export var engine_power: float = 800.0
@export var steering_angle: float = 0.4

var is_driver = false

func _ready():
	# Если это наша машина (мы за рулем), мы можем ею управлять
	# В реальности нужно проверять, кто сел за руль
	pass

func _physics_process(delta):
	if is_driver:
		# Управление машиной
		var throttle = Input.get_axis("ui_down", "ui_up")
		var steer = Input.get_axis("ui_right", "ui_left")
		
		engine_force = throttle * engine_power
		steering = move_toward(steering, steer * steering_angle, delta * 5.0)
		
		# Синхронизация для остальных
		_sync_vehicle.rpc(global_transform)

@rpc("any_peer", "unreliable_ordered")
func _sync_vehicle(trans: Transform3D):
	# Применяем позицию машины (если мы не за рулем)
	if not is_driver:
		global_transform = trans
