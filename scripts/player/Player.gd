extends CharacterBody3D

@export var speed: float = 5.0
@export var jump_velocity: float = 4.5
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var camera = $Camera3D

func _ready():
	# Отключаем обработку ввода для чужих персонажей
	if not is_multiplayer_authority():
		set_physics_process(false) # Отключаем физику для чужих (или оставляем для анимаций)
		if camera: camera.current = false

func setup_camera():
	if camera:
		camera.current = true

func _physics_process(delta):
	# Движение только для своего персонажа
	if not is_multiplayer_authority(): return
	
	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()
	
	# Отправляем позицию на сервер
	if NetworkManager.is_host:
		_sync_position(global_position, rotation)
	else:
		_sync_position.rpc_id(1, global_position, rotation)

@rpc("any_peer", "unreliable_ordered")
func _sync_position(pos: Vector3, rot: Vector3):
	# Сервер получает позицию клиента и рассылает всем
	if NetworkManager.is_host:
		var sender_id = multiplayer.get_remote_sender_id()
		# Применяем позицию к нужному игроку
		if sender_id != 1: # Если это не сам хост
			_apply_remote_position(sender_id, pos, rot)
		# Рассылаем остальным
		_apply_remote_position.rpc(sender_id, pos, rot)

@rpc("authority", "unreliable_ordered")
func _apply_remote_position(id: int, pos: Vector3, rot: Vector3):
	# Применяется у всех клиентов
	var target = get_parent().get_node_or_null(str(id))
	if target and target != self:
		target.global_position = pos
		target.rotation = rot
