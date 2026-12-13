extends Node

func _ready() -> void:
	OutfitManager.outfit_changed.connect(_on_outfit_changed)

func _on_outfit_changed(outfit_id: String) -> void:
	if outfit_id == "cop":
		WantedManager.clear_wanted()
		WantedManager.set_witness(false)
