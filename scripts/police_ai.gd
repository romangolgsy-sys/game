extends CharacterBody3D

enum State { PATROL, CHASE, SEARCH }

var state: State = State.PATROL
var target_player: Node3D = null
var patrol_points: Array[Vector3] = []
var _current_point: int = 0
var _search_timer: float = 0.0

const SPEED_PATROL := 2.0
const SPEED_CHASE := 6.0
const SEARCH_TIME := 10.0
const CATCH_RADIUS := 1.5

@onready var agent: NavigationAgent3D = $NavigationAgent3D

func _physics_process(delta: float) -> void:
	_check_wanted()
	match state:
		State.PATROL: _patrol()
		State.CHASE: _chase(delta)
		State.SEARCH: _search(delta)

func _check_wanted() -> void:
	if WantedManager.wanted >= 1 and target_player == null:
		var players := get_tree().get_nodes_in_group("player")
		if not players.is_empty():
			target_player = players[0]
			state = State.CHASE
	elif WantedManager.wanted == 0:
		target_player = null
		state = State.PATROL

func _patrol() -> void:
	if patrol_points.is_empty():
		return
	agent.target_position = patrol_points[_current_point]
	if agent.is_navigation_finished():
		_current_point = (_current_point + 1) % patrol_points.size()
	_move_towards(SPEED_PATROL)

func _chase(delta: float) -> void:
	if target_player == null:
		state = State.SEARCH
		return
	agent.target_position = target_player.global_position
	if global_position.distance_to(target_player.global_position) <= CATCH_RADIUS:
		_catch_player()
		return
	_move_towards(SPEED_CHASE)

func _search(delta: float) -> void:
	_search_timer += delta
	if _search_timer >= SEARCH_TIME:
		_search_timer = 0.0
		state = State.PATROL

func _move_towards(speed: float) -> void:
	var next := agent.get_next_path_position()
	var dir := (next - global_position).normalized()
	velocity = dir * speed
	move_and_slide()

func _catch_player() -> void:
	print("Игрок задержан")
	WantedManager.clear_wanted()
	GameManager.set_flag("arrested", true)
