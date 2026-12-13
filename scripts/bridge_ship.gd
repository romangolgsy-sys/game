extends Node3D

@export var speed: float = 2.0
@export var start_pos: Vector3 = Vector3(-50, 0, 0)
@export var end_pos: Vector3 = Vector3(50, 0, 0)
@export var bridge: Node3D

var _moving: bool = false

func _ready() -> void:
	position = start_pos
	if bridge and bridge.has_signal("state_changed"):
		bridge.state_changed.connect(_on_bridge_state)

func _on_bridge_state(new_state: int) -> void:
	# ship движется, когда мост открыт
	_moving = new_state == 2

func _process(delta: float) -> void:
	if not _moving:
		return
	position = position.move_toward(end_pos, speed * delta)
	if position.distance_to(end_pos) < 0.1:
		_moving = false
		position = start_pos
