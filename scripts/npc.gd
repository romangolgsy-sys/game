extends CharacterBody3D
class_name NPC

signal npc_died(npc: NPC)
signal npc_state_changed(state: String)

const SPEED_WALK: float = 2.0
const STOP_RADIUS: float = 3.0
const WAYPOINT_TOLERANCE: float = 0.5
const TURN_SPEED: float = 6.0

enum State { IDLE, WALKING, TALKING, DEAD }

@export var waypoints: Array[Vector3] = []
@export var max_health: int = 100

var state: State = State.WALKING
var health: int = 100
var _waypoint_index: int = 0
var _gravity: float = 9.8

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var anim_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	health = max_health
	if waypoints.size() > 0:
		nav_agent.target_position = waypoints[0]
	else:
		state = State.IDLE

func _physics_process(delta: float) -> void:
	if state == State.DEAD: return

	if not is_on_floor(): velocity.y -= _gravity * delta
	else: velocity.y = 0.0

	if state == State.TALKING:
		var player := _find_player()
		if player: _look_at_y(player.global_position)
		velocity.x = 0.0; velocity.z = 0.0
		move_and_slide()
		return

	if state == State.WALKING:
		_process_walking(delta)
	else:
		velocity.x = 0.0; velocity.z = 0.0
		move_and_slide()

func _process_walking(delta: float) -> void:
	if waypoints.is_empty():
		state = State.IDLE
		return

	var player := _find_player()
	if player and global_position.distance_to(player.global_position) < STOP_RADIUS:
		_set_state(State.TALKING)
		return

	var target: Vector3 = waypoints[_waypoint_index]
	if global_position.distance_to(target) < WAYPOINT_TOLERANCE:
		_waypoint_index = (_waypoint_index + 1) % waypoints.size()
		nav_agent.target_position = waypoints[_waypoint_index]
		return

	nav_agent.target_position = target
	var next_pos: Vector3 = nav_agent.get_next_path_position()
	var dir: Vector3 = (next_pos - global_position).normalized()
	dir.y = 0.0

	velocity.x = dir.x * SPEED_WALK
	velocity.z = dir.z * SPEED_WALK
	_look_at_y(global_position + dir)
	move_and_slide()

func _set_state(new_state: State) -> void:
	if state == new_state: return
	state = new_state
	if anim_player != null:
		if state == State.WALKING and anim_player.has_animation("walk"):
			anim_player.play("walk")
		elif state == State.TALKING and anim_player.has_animation("idle"):
			anim_player.play("idle")
	npc_state_changed.emit(State.keys()[state])

func _look_at_y(target_pos: Vector3) -> void:
	var dir: Vector3 = target_pos - global_position
	dir.y = 0.0
	if dir.length_squared() < 0.001: return
	var target_yaw: float = atan2(-dir.x, -dir.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, TURN_SPEED * get_physics_process_delta_time())

func _find_player() -> Node3D:
	var players: Array[Node] = get_tree().get_nodes_in_group("player")
	if players.is_empty(): return null
	return players[0] as Node3D

func take_damage(amount: int) -> void:
	if state == State.DEAD: return
	health -= amount
	if health <= 0:
		health = 0
		_set_state(State.DEAD)
		npc_died.emit(self)

func to_dict() -> Dictionary:
	return {
		"pos": [global_position.x, global_position.y, global_position.z],
		"state": state,
		"health": health,
		"waypoint_index": _waypoint_index,
	}

func from_dict(data: Dictionary) -> void:
	var p: Array = data.get("pos", [0, 0, 0])
	global_position = Vector3(float(p[0]), float(p[1]), float(p[2]))
	health = int(data.get("health", max_health))
	_waypoint_index = int(data.get("waypoint_index", 0))
	state = int(data.get("state", State.WALKING))
	if state == State.DEAD:
		visible = false
