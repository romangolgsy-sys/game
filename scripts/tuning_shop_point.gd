extends Area3D

@export var prompt: String = "Тюнинг"

func interact(player: Node) -> void:
	var vehicle := _find_nearest_vehicle(player)
	if vehicle == null:
		print("Рядом нет машины")
		return
	var ui := preload("res://ui/tuning_menu.tscn").instantiate()
	ui.set_vehicle(vehicle)
	get_tree().current_scene.add_child(ui)

func _find_nearest_vehicle(player: Node) -> Node:
	var best: Node = null
	var best_dist: float = 6.0
	for v in get_tree().get_nodes_in_group("vehicle"):
		var d := v.global_position.distance_to(player.global_position)
		if d < best_dist:
			best_dist = d
			best = v
	return best
