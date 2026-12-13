extends Area3D

@export var bridge: Node3D
@export var barrier_mesh: Node3D
@export var prompt: String = "Шлагбаум"

var _closed_angle: float = 0.0
var _open_angle: float = 85.0

func _ready() -> void:
	if bridge and bridge.has_signal("state_changed"):
		bridge.state_changed.connect(_on_state)

func _on_state(s: int) -> void:
	_animate_barrier(s != 0)

func _animate_barrier(is_up: bool) -> void:
	if not barrier_mesh:
		return
	var target := _open_angle if is_up else _closed_angle
	var tween := create_tween()
	tween.tween_property(barrier_mesh, "rotation:x", deg_to_rad(target), 1.5)
