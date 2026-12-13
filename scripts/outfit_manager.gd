extends Node

signal outfit_changed(outfit_id: String)

var current_outfit: String = "default"
var outfits: Dictionary = {
	"default": {"name": "Обычная", "suspicion": 1.0},
	"hoodie": {"name": "Худи", "suspicion": 0.7},
	"mask": {"name": "Маска", "suspicion": 0.3},
	"cop": {"name": "Форма копа", "suspicion": 0.0}
}

func change_outfit(outfit_id: String) -> bool:
	if not outfits.has(outfit_id):
		return false
	current_outfit = outfit_id
	# смена одежды сбивает розыск
	if WantedManager.wanted > 0:
		WantedManager.clear_wanted()
	outfit_changed.emit(outfit_id)
	return true

func get_suspicion() -> float:
	return outfits.get(current_outfit, {}).get("suspicion", 1.0)
