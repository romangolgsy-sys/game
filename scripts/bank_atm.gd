extends Area3D

@export var prompt: String = "Взломать банкомат"

func interact(player: Node) -> void:
	_hack()

func _hack() -> void:
	var success := randf() > 0.3
	if success:
		var reward := randi_range(50, 200)
		GameManager.add_money(reward)
		print("Взлом успешен: +$%d" % reward)
	else:
		print("Взлом провален. Полиция в пути.")
		GameManager.set_flag("wanted_level", 2)
