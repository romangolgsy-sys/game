extends Node

@export var police_scene: PackedScene
@export var max_police: int = 8
@export var spawn_radius: float = 50.0

var spawned: Array[Node] = []
var _last_count: int = 0

func _process(_delta: float) -> void:
	var target_count := WantedManager.wanted * 2
	target_count = min(target_count, max_police)
	while spawned.size() < target_count:
		_spawn_one()
	while spawned.size() > target_count:
		var p = spawned.pop_back()
		if is_instance_valid(p):
			p.queue_free()
	_last_count = target_count

func _spawn_one() -> void:
	if not police_scene:
		return
	var angle := randf_range(0, TAU)
	var offset := Vector3(cos(angle), 0, sin(angle)) * spawn_radius
	var police = police_scene.instantiate()
	police.position = global_position + offset
	get_tree().current_scene.add_child(police)
	spawned.append(police)
