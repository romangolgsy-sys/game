extends Area3D

@export var prompt: String = "Спрятаться"

var _player_inside: bool = false

func _ready() -> void:
	body_entered.connect(_on_enter)
	body_exited.connect(_on_exit)

func _on_enter(body: Node) -> void:
	if body.is_in_group("player"):
		_player_inside = true
		body.set_meta("in_cover", true)

func _on_exit(body: Node) -> void:
	if body.is_in_group("player"):
		_player_inside = false
		body.set_meta("in_cover", false)

func is_hiding(body: Node) -> bool:
	return _player_inside and body.get_meta("in_cover", false)
