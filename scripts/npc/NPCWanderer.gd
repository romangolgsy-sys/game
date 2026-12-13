extends CharacterBody3D

@export var walk_speed: float = 2.0
@export var wander_radius: float = 20.0
@export var wait_time_min: float = 2.0
@export var wait_time_max: float = 5.0

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var target_position = Vector3.ZERO
var is_waiting = false
var wait_timer = 0.0

@onready var nav_agent = $NavigationAgent3D

func _ready():
	# Выбираем первую точку
	_pick_new_target()

func _physics_process(delta):
	# Гравитация
	if not is_on_floor():
		velocity.y -= gravity * delta
		
	if is_waiting:
		wait_timer -= delta
		if wait_timer <= 0:
			is_waiting = false
			_pick_new_target()
		move_and_slide()
		return

	# Движение к цели
	if nav_agent:
		var next_path_pos = nav_agent.get_next_path_position()
		var direction = (next_path_pos - global_position).normalized()
		
		velocity.x = direction.x * walk_speed
		velocity.z = direction.z * walk_speed
		
		# Поворот модели в сторону движения
		if direction.length() > 0.1:
			var target_rot = atan2(direction.x, direction.z)
			rotation.y = lerp_angle(rotation.y, target_rot, delta * 5.0)
			
		# Если дошли до точки
		if global_position.distance_to(target_position) < 1.0:
			is_waiting = true
			wait_timer = randf_range(wait_time_min, wait_time_max)
			velocity.x = 0
			velocity.z = 0
			
	move_and_slide()

func _pick_new_target():
	if not nav_agent: return
	
	var random_offset = Vector3(
		randf_range(-wander_radius, wander_radius),
		0,
		randf_range(-wander_radius, wander_radius)
	)
	target_position = global_position + random_offset
	nav_agent.target_position = target_position
