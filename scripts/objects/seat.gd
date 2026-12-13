extends Interactable
@export var sit_offset: Vector3 = Vector3(0, 0.5, 0)
@export var sit_yaw_degrees: float = 0.0
var _occupant: Node3D = null
var _original_position: Vector3
var _original_rotation: Vector3

func _ready() -> void:
	prompt_text = "Сесть"

func interact(player: Node3D) -> void:
	super.interact(player)
	if _occupant == null:
		_sit(player)
	else:
		_stand()

func _sit(player: Node3D) -> void:
	if player == null or not player.has_method("set_movement_enabled"): return
	_occupant = player
	_original_position = player.global_position
	_original_rotation = player.rotation
	player.global_position = global_position + sit_offset
	player.rotation = Vector3(0, deg_to_rad(sit_yaw_degrees), 0)
	player.set_movement_enabled(false)
	prompt_text = "Встать"

func _stand() -> void:
	if _occupant == null: return
	_occupant.global_position = _original_position
	_occupant.rotation = _original_rotation
	if _occupant.has_method("set_movement_enabled"):
		_occupant.set_movement_enabled(true)
	_occupant = null
	prompt_text = "Сесть"
