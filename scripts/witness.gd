extends Area3D

@export var detection_radius: float = 15.0
@export var alert_time: float = 3.0

var _timer: float = 0.0
var _alerted: bool = false

func _process(delta: float) -> void:
	if _alerted:
		return
	if WantedManager.wanted > 0 and _player_in_range():
		_timer += delta
		if _timer >= alert_time:
			_alerted = true
			WantedManager.set_witness(true)
			WantedManager.add_wanted(1)
			_player_called_police()

func _player_in_range() -> bool:
	var players := get_tree().get_nodes_in_group("player")
	for p in players:
		if p.global_position.distance_to(global_position) <= detection_radius:
			return true
	return false

func _player_called_police() -> void:
	print("Свидетель вызывает полицию")
